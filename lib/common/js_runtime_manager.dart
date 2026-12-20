import 'dart:async';
import 'dart:convert';

import 'package:code_forge/code_forge.dart' as rust_script;
import 'package:fluxora/common/common.dart';
import 'package:fluxora/common/config_diff.dart';
import 'package:fluxora/common/provider_script.dart'
    show missingProviderNodesSignal;
import 'package:flutter/foundation.dart';

class _ScriptOptionsCache {
  static final _entries = <String, Map<String, dynamic>>{};
  static const _maxEntries = 16;

  static Map<String, dynamic>? get(String content) {
    final key = content;
    final v = _entries[key];
    if (v != null) {
      // Move to end (most recently used)
      _entries.remove(key);
      _entries[key] = v;
    }
    return v;
  }

  static void put(String content, Map<String, dynamic> value) {
    final key = content;
    _entries[key] = value;
    while (_entries.length > _maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }

  static void remove(String content) {
    _entries.remove(content);
  }
}

/// 用 code_forge 里的 rquickjs 执行订阅脚本。
///
/// 之前是 `flutter_qjs`（QuickJS 的 Dart 绑定）。换引擎的直接原因不是性能，
/// 而是**原来的实现不等 Promise**：`evaluate('main(cfg)')` 拿到的是 Promise
/// 对象本身，回到 Dart 之后 `is Map` 为假，脚本等于没跑——同一个脚本在
/// 上游能用、在这里不能用，就是这个原因。
///
/// rquickjs 这套实现还会等 Promise settle，并且带超时/内存/栈限制，
/// 脚本写坏不会把整个 App 拖死。
class JavaScriptRuntimeManager {
  static int _nextToken = 1;

  /// 跑一次脚本，返回脚本产出的配置。
  ///
  /// 失败时抛 `JS Script Error: ...`，与旧实现的调用方约定保持一致。
  static Future<Map<String, dynamic>> evaluateScript(
    String scriptContent,
    Map<String, dynamic> config, {
    Map<String, bool>? customOptions,
  }) async {
    final token = _nextToken++;
    try {
      final timer = Stopwatch()..start();
      final configJson = await compute(jsonEncode, config);
      final encodeMs = timer.elapsedMilliseconds;
      final run = await rust_script.evaluateScript(
        script: scriptContent,
        configJson: configJson,
        customOptions: customOptions == null || customOptions.isEmpty
            ? null
            : json.encode(customOptions),
        token: token,
      );
      _logConsoleSummary(run.logs);
      final output = run.config;
      timer.reset();
      final decoded = output.length >= 512 * 1024
          ? await compute(jsonDecode, output)
          : jsonDecode(output);
      commonPrint.log(
        '[Script] encode=${encodeMs}ms runtime=${run.elapsedMs}ms '
        'decode=${timer.elapsedMilliseconds}ms',
      );
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      // 脚本返回了非对象：保持旧行为，原样交回输入配置。
      return config;
    } on rust_script.ScriptError catch (error) {
      _logConsoleSummary(error.logs);
      throw StateError('JS Script Error: ${_diagnostic(error, config)}');
    } catch (error) {
      // Encoder/decoder exceptions may include the original profile.
      final message = error is StateError
          ? error.message.toString()
          : error.toString();
      final retrySignal = missingProviderNodesSignal(message);
      throw StateError('JS Script Error: ${retrySignal ?? error.runtimeType}');
    }
  }

  /// 读出脚本声明的选项（`ruleOptionsEnable` / `serviceConfigs`），用于设置页。
  static Future<Map<String, dynamic>> extractScriptOptions(
    String scriptContent,
  ) async {
    final cached = _ScriptOptionsCache.get(scriptContent);
    if (cached != null) return cached;

    try {
      final raw = await rust_script.extractScriptOptions(script: scriptContent);
      final decoded = json.decode(raw);
      final result = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};
      _ScriptOptionsCache.put(scriptContent, result);
      return result;
    } on rust_script.ScriptError catch (error) {
      final diagnostic = _diagnostic(error);
      commonPrint.log('extractScriptOptions error: $diagnostic');
      throw StateError(diagnostic);
    } catch (error) {
      throw StateError('extractScriptOptions: ${error.runtimeType}');
    }
  }

  static void invalidateCachedOptions(String scriptContent) {
    _ScriptOptionsCache.remove(scriptContent);
  }

  /// 下载回来的内容到底是不是一段脚本。
  ///
  /// 最常见的错误来源是把 GitHub 的**页面**地址当成 raw 地址：服务器照样返回
  /// 200，正文是一整页 HTML。存下来只会在执行时报 `unexpected token '<'`，
  /// 用户完全看不出是链接贴错了。
  static bool looksLikeScript(String content) {
    final trimmed = content.trimLeft();
    if (trimmed.isEmpty) return false;
    // HTML / XML 页面
    if (trimmed.startsWith('<') ||
        trimmed.startsWith('MRS\x01') ||
        trimmed.contains('\x00')) {
      return false;
    }
    // An HTTP 200 error envelope must not replace a working script. A JS
    // block starting with a brace is valid, so reject only complete JSON.
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        jsonDecode(trimmed);
        return false;
      } on FormatException {
        // JavaScript, not a JSON document.
      }
    }
    return true;
  }

  static String _diagnostic(
    rust_script.ScriptError error, [
    Map<String, dynamic>? config,
  ]) {
    // Parser errors, option extraction and raw stack frames can contain source.
    final location = RegExp(
      r':(\d{1,7}(?::\d{1,6})?)\)?$',
      multiLine: true,
    ).firstMatch(error.stack ?? '')?.group(1);
    final kind = error.kind.name;
    final label = location == null ? kind : '$kind @$location';
    if (config == null || error.kind != rust_script.ScriptErrorKind.runtime) {
      return label;
    }
    // Preserve evaluateProviderScript's retry signal, never the attached data.
    final missing = missingProviderNodesSignal(error.message);
    if (missing != null) return '$label: $missing';
    if (error.message.contains(RegExp(r'[{}]|=>|\bfunction\s'))) return label;
    return '$label: ${redactConfigDiagnostic(error.message, config)}';
  }

  /// JS can log even a fragment of a credential. Only levels come from the engine.
  static void _logConsoleSummary(List<rust_script.ScriptLog> lines) {
    if (lines.isEmpty) return;
    final counts = <String, int>{};
    for (final line in lines) {
      counts[line.level] = (counts[line.level] ?? 0) + 1;
    }
    commonPrint.log('[script] console: $counts');
  }
}
