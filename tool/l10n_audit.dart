// Run with `dart run tool/l10n_audit.dart --report build/l10n-audit.json`.
// analyzer and petitparser are already locked dependencies of intl_utils. The
// ICU grammar below reuses that generator's parser with full-input validation;
// its permissive simpleText fallback is deliberately not used for an audit.
// ignore_for_file: depend_on_referenced_packages, implementation_imports

import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:collection/collection.dart';
import 'package:intl_utils/src/generator/label.dart' show Placeholder;
import 'package:intl_utils/src/parser/icu_parser.dart';
import 'package:intl_utils/src/parser/message_format.dart';
import 'package:path/path.dart' as p;
import 'package:petitparser/petitparser.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:xml/xml.dart';
import 'package:yaml/yaml.dart';

import '../windows/packaging/exe/installer_localizations.dart';

const supportedLocales = ['en', 'zh_CN', 'zh_TC', 'ja', 'ko', 'ru', 'fa'];
typedef Finding = Map<String, Object?>;

Finding _issue(String code, String file, String message, [String? key]) => {
  'code': code,
  'file': file,
  'key': ?key,
  'message': message,
};

bool _sameSet(Iterable<Object?> a, Iterable<Object?> b) =>
    a.toSet().length == b.toSet().length && a.toSet().containsAll(b);

// jsonDecode validates syntax but silently keeps the last duplicate key. Walk
// its already-valid token stream to reject duplicate keys at every nesting level.
Map<String, dynamic> _jsonObject(String source) {
  final value = jsonDecode(source);
  if (value is! Map<String, dynamic>) {
    throw const FormatException('Expected a JSON object');
  }
  final tokens = RegExp(
    r'"(?:\\.|[^"\\])*"|[{}\[\]:,]',
  ).allMatches(source).toList();
  final objects = <Set<String>?>[];
  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i].group(0)!;
    if (token == '{' || token == '[') {
      objects.add(token == '{' ? <String>{} : null);
    } else if (token == '}' || token == ']') {
      objects.removeLast();
    } else if (token.startsWith('"') &&
        i + 1 < tokens.length &&
        tokens[i + 1].group(0) == ':' &&
        objects.isNotEmpty) {
      final key = jsonDecode(token) as String;
      if (objects.last?.add(key) == false) {
        throw FormatException(
          'Duplicate JSON key: $key',
          source,
          tokens[i].start,
        );
      }
    }
  }
  return value;
}

bool _validIdentifier(String key) =>
    RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(key) &&
    !Keyword.values.any((word) => word.lexeme == key && word.isReservedWord);

String? _placeholderFormatProblem(String key, String name, Map info) {
  try {
    // Reuse the same format-name and attribute schema as intl_utils generation.
    final placeholder = Placeholder(key, name, Map<String, Object?>.from(info));
    if (placeholder.format != null &&
        (!placeholder.requiresFormatting ||
            (placeholder.isNumber && !placeholder.hasValidNumberFormat) ||
            (placeholder.isDate &&
                placeholder.isCustomDateFormat != true &&
                !placeholder.hasValidDateFormat))) {
      return '$name has an invalid format for ${placeholder.type}';
    }
    if (placeholder.isCustomDateFormat != null && !placeholder.isDate) {
      return '$name.isCustomDateFormat requires DateTime';
    }
    if (placeholder.optionalParameters.isNotEmpty) {
      if (!placeholder.isNumber || !placeholder.hasNumberFormatWithParameters) {
        return '$name format does not accept optional parameters';
      }
      final allowed = switch (placeholder.format) {
        'compact' || 'compactLong' => {'explicitSign'},
        'decimalPercentPattern' => {'decimalDigits'},
        'simpleCurrency' ||
        'compactSimpleCurrency' => {'name', 'decimalDigits'},
        'compactCurrency' => {'name', 'symbol', 'decimalDigits'},
        'currency' => {'name', 'symbol', 'decimalDigits', 'customPattern'},
        _ => <String>{},
      };
      for (final parameter in placeholder.optionalParameters) {
        final validType = switch (parameter.name) {
          'decimalDigits' =>
            parameter.value is int && (parameter.value as int) >= 0,
          'explicitSign' => parameter.value is bool,
          _ => parameter.value is String,
        };
        if (!allowed.contains(parameter.name) || !validType) {
          return '$name.${parameter.name} is invalid for ${placeholder.format}';
        }
      }
    }
  } catch (error) {
    return '$name: $error';
  }
  return null;
}

String? _unicodeProblem(String value) {
  var isolates = 0;
  for (final rune in value.runes) {
    if (rune == 0xfffd ||
        (rune >= 0xd800 && rune <= 0xdfff) ||
        (rune >= 0xfdd0 && rune <= 0xfdef) ||
        (rune & 0xffff) >= 0xfffe ||
        (rune < 0x20 && rune != 9 && rune != 10 && rune != 13) ||
        (rune >= 0x7f && rune <= 0x9f) ||
        rune == 0xfeff ||
        rune == 0x200b ||
        (rune >= 0x202a && rune <= 0x202e)) {
      return 'Unexpected Unicode U+${rune.toRadixString(16).toUpperCase().padLeft(4, '0')}';
    }
    if (rune >= 0x2066 && rune <= 0x2068) isolates++;
    if (rune == 0x2069 && --isolates < 0) {
      return 'Unmatched bidi isolate terminator';
    }
  }
  // Persian ZWNJ, direction marks and balanced isolates are valid typography.
  return isolates == 0 ? null : 'Unclosed bidi isolate';
}

class _Message {
  final names = <String>{};
  final counts = <String, int>{};
  final contracts = <String, String>{};
  final pluralNames = <String>{};
  final branchNames = <String, Set<String>>{};
}

_Message _parseMessage(String text) {
  final parser = IcuParser();
  final lessThan = char('<').map((_) => LiteralElement('<'));
  parser.interiorText.set((parser.contents | lessThan).star());
  final result = (parser.contents | lessThan).star().end().parse(text);
  if (result is Failure) {
    throw FormatException(result.message, text, result.position);
  }
  final message = _Message();
  Set<String> walk(List<BaseElement> elements, [String path = '']) {
    final branch = <String>{};
    for (final element in elements) {
      if (element is LiteralElement) continue;
      branch.add(element.value);
      message.names.add(element.value);
      message.counts.update(element.value, (n) => n + 1, ifAbsent: () => 1);
      final options = switch (element) {
        PluralElement() => element.options,
        GenderElement() => element.options,
        SelectElement() => element.options,
        _ => <Option>[],
      };
      if (options.isEmpty) continue;
      final names = options.map((option) => option.name).toList();
      if (!names.contains('other') || names.toSet().length != names.length) {
        throw const FormatException(
          'ICU requires one other branch and unique selectors',
        );
      }
      final plural = element is PluralElement;
      if (plural) message.pluralNames.add(element.value);
      // Plural categories legitimately differ by language. Explicit numeric
      // cases and select values are application contracts and must agree.
      final contractNames =
          names.where((name) => !plural || name.startsWith('=')).toList()
            ..sort();
      final contract =
          '${plural ? 'plural' : 'select'}:${contractNames.join(',')}';
      final previous = message.contracts[element.value];
      if (previous != null && previous != contract) {
        throw FormatException('Inconsistent ICU use of ${element.value}');
      }
      message.contracts[element.value] = contract;
      for (final option in options) {
        final branchPath = '$path/${element.value}:${option.name}';
        final nested = walk(option.value, branchPath);
        // A plural's count may be written as a word or an argument. Other
        // arguments (names, limits, etc.) must remain in corresponding branches.
        message.branchNames[branchPath] = {...nested}..remove(element.value);
        branch.addAll(nested);
      }
    }
    return branch;
  }

  walk(List<BaseElement>.from(result.value));
  return message;
}

Map<String, dynamic> _placeholders(Map<String, dynamic> data, String key) {
  final metadata = data['@$key'];
  if (metadata is! Map || metadata['placeholders'] is! Map) return {};
  return Map<String, dynamic>.from(metadata['placeholders'] as Map);
}

List<Finding> auditArbs(Map<String, Map<String, dynamic>> arbs) {
  final issues = <Finding>[];
  final base = arbs['en'];
  for (final locale in supportedLocales) {
    if (!arbs.containsKey(locale)) {
      issues.add(
        _issue(
          'missing-locale',
          'arb/intl_$locale.arb',
          'Required locale is missing',
        ),
      );
    }
  }
  if (base == null) return issues;
  final baseKeys = base.keys.where((key) => !key.startsWith('@')).toSet();
  final parsed = <String, Map<String, _Message>>{};
  for (final entry in arbs.entries) {
    final locale = entry.key;
    final data = entry.value;
    final file = 'arb/intl_$locale.arb';
    if (data.containsKey('@@locale') && data['@@locale'] != locale) {
      issues.add(_issue('locale-tag', file, '@@locale must match $locale'));
    }
    final keys = data.keys.where((key) => !key.startsWith('@')).toSet();
    for (final key in baseKeys.difference(keys)) {
      issues.add(
        _issue('missing-key', file, 'Missing English source key', key),
      );
    }
    for (final key in keys.difference(baseKeys)) {
      issues.add(
        _issue('extra-key', file, 'Key does not exist in English source', key),
      );
    }
    for (final key in data.keys.where(
      (key) => key.startsWith('@') && !key.startsWith('@@'),
    )) {
      if (!keys.contains(key.substring(1))) {
        issues.add(
          _issue('orphan-metadata', file, 'Metadata has no message', key),
        );
      }
      final metadata = data[key];
      if (metadata is! Map ||
          (metadata['placeholders'] != null &&
              metadata['placeholders'] is! Map)) {
        issues.add(
          _issue(
            'metadata-type',
            file,
            'Metadata and placeholders must be JSON objects',
            key,
          ),
        );
      }
    }
    final localeMessages = parsed[locale] = {};
    for (final key in keys) {
      if (!_validIdentifier(key)) {
        issues.add(
          _issue('key-name', file, 'Key must be a Dart identifier', key),
        );
      }
      final value = data[key];
      if (value is! String) {
        issues.add(_issue('value-type', file, 'Message must be a string', key));
        continue;
      }
      if (value.trim().isEmpty) {
        issues.add(_issue('empty-value', file, 'Message is empty', key));
      }
      final unicode = _unicodeProblem(value);
      if (unicode != null) issues.add(_issue('unicode', file, unicode, key));
      try {
        localeMessages[key] = _parseMessage(value);
      } on FormatException catch (error) {
        issues.add(_issue('icu-syntax', file, error.message, key));
      }
    }
  }
  for (final key in baseKeys) {
    final source = parsed['en']?[key];
    if (source == null) continue;
    final declarations = _placeholders(base, key);
    for (final name in source.names.difference(declarations.keys.toSet())) {
      issues.add(
        _issue(
          'undeclared-placeholder',
          'arb/intl_en.arb',
          'Declare placeholder $name in @$key',
          key,
        ),
      );
    }
    for (final name in declarations.keys.toSet().difference(source.names)) {
      issues.add(
        _issue(
          'unused-placeholder',
          'arb/intl_en.arb',
          'Declared placeholder $name is unused',
          key,
        ),
      );
    }
    for (final entry in arbs.entries) {
      final locale = entry.key;
      final file = 'arb/intl_$locale.arb';
      final translated = parsed[locale]?[key];
      if (translated == null) continue;
      if (!_sameSet(source.names, translated.names) ||
          (source.contracts.isEmpty &&
              translated.contracts.isEmpty &&
              source.counts.entries.any(
                (e) => translated.counts[e.key] != e.value,
              ))) {
        issues.add(
          _issue(
            'placeholder-mismatch',
            file,
            'Expected ${source.counts}, found ${translated.counts}; ordering may differ',
            key,
          ),
        );
      }
      if (source.contracts.length != translated.contracts.length ||
          source.contracts.entries.any(
            (e) => translated.contracts[e.key] != e.value,
          )) {
        issues.add(
          _issue(
            'icu-contract',
            file,
            'Plural/select contract differs from English source',
            key,
          ),
        );
      }
      for (final branch in source.branchNames.entries) {
        final translatedNames = translated.branchNames[branch.key];
        if (translatedNames != null &&
            !_sameSet(branch.value, translatedNames)) {
          issues.add(
            _issue(
              'placeholder-branch',
              file,
              '${branch.key} must preserve ${branch.value}; found $translatedNames',
              key,
            ),
          );
        }
      }
      final explicit = _placeholders(entry.value, key);
      final metadata = entry.value['@$key'];
      if (metadata is Map &&
          metadata.containsKey('placeholders') &&
          !_sameSet(declarations.keys, explicit.keys)) {
        issues.add(
          _issue(
            'placeholder-metadata',
            file,
            'Explicit placeholder declarations differ from source',
            key,
          ),
        );
      }
      for (final name in (locale == 'en' ? declarations : explicit).keys) {
        final info = (locale == 'en' ? declarations : explicit)[name];
        if (info is! Map) {
          issues.add(
            _issue(
              'placeholder-type',
              file,
              '$name metadata must be an object',
              key,
            ),
          );
          continue;
        }
        final type = info['type'] ?? 'Object';
        if (!_validIdentifier(name)) {
          issues.add(
            _issue(
              'placeholder-type',
              file,
              '$name must be a Dart identifier',
              key,
            ),
          );
        }
        if (!const {
          'String',
          'Object',
          'num',
          'int',
          'double',
          'DateTime',
          'bool',
        }.contains(type)) {
          issues.add(
            _issue(
              'placeholder-type',
              file,
              '$name has unsupported type $type',
              key,
            ),
          );
        }
        if (source.pluralNames.contains(name) &&
            !const {'num', 'int', 'double'}.contains(type)) {
          issues.add(
            _issue(
              'placeholder-type',
              file,
              'Plural argument $name must be numeric',
              key,
            ),
          );
        }
        final formatProblem = _placeholderFormatProblem(key, name, info);
        if (formatProblem != null) {
          issues.add(_issue('placeholder-format', file, formatProblem, key));
        }
        final sourceInfo = declarations[name];
        if (locale != 'en' && sourceInfo is Map) {
          for (final field in [
            'type',
            'format',
            'isCustomDateFormat',
            'optionalParameters',
          ]) {
            final expected = field == 'type'
                ? (sourceInfo[field] ?? 'Object')
                : sourceInfo[field];
            final actual = field == 'type'
                ? (info[field] ?? 'Object')
                : info[field];
            if (!const DeepCollectionEquality().equals(expected, actual)) {
              issues.add(
                _issue(
                  field == 'type' ? 'placeholder-type' : 'placeholder-format',
                  file,
                  '$name.$field differs from English source',
                  key,
                ),
              );
            }
          }
        }
      }
    }
  }
  return issues;
}

bool _hasLetters(String text) => RegExp(r'\p{L}', unicode: true).hasMatch(text);
bool _humanSentence(String text) =>
    RegExp(r'[\u3400-\u9fff\u3040-\u30ff\uac00-\ud7af]').hasMatch(text) ||
    RegExp(
      r'[A-Za-z\u0400-\u06ff]{2,}[\s,:;!?]+[A-Za-z\u0400-\u06ff]{2,}',
    ).hasMatch(text) ||
    RegExp(r'^[A-Za-z\u0400-\u06ff]{2,}$').hasMatch(text);

const _uiNames = {
  'text',
  'title',
  'subtitle',
  'label',
  'tooltip',
  'message',
  'content',
  'hintText',
  'labelText',
  'helperText',
  'errorText',
  'semanticLabel',
  'semanticsLabel',
  'description',
  'emptyText',
  'loadingText',
  'actionLabel',
  'titleText',
  'cancelText',
  'confirmText',
  'buttonText',
  'placeholder',
  'validator',
  'contentDescription',
};
const _uiCalls = {
  'Text',
  'TextSpan',
  'SelectableText',
  'EmojiText',
  'Tooltip',
  'Semantics',
  'showToast',
  'showSnackBar',
  'showMessage',
  'showNotifier',
  'showError',
  'showWarning',
  'showNotification',
  'showTip',
  'tip',
  'tipLocalized',
  'showNotice',
  'showConfirm',
};
const _logCalls = {
  'print',
  'debugPrint',
  'log',
  'info',
  'warning',
  'severe',
  'fine',
  'finest',
  'debug',
  'verbose',
};

String? _callName(AstNode node) => switch (node) {
  MethodInvocation() => node.methodName.name,
  InstanceCreationExpression() => node.constructorName.type.name.lexeme,
  _ => null,
};

String? _uiContext(AstNode node) {
  AstNode child = node;
  var current = node.parent;
  while (current != null) {
    if (current is ConstantPattern) return null;
    if (current is IndexExpression && identical(current.index, child)) {
      return null;
    }
    if (current is BinaryExpression &&
        const {
          '==',
          '!=',
          '<',
          '>',
          '<=',
          '>=',
          '&&',
          '||',
        }.contains(current.operator.lexeme)) {
      return null;
    }
    if (current is MapLiteralEntry && identical(current.key, child)) {
      return null;
    }
    if (current is ConditionalExpression &&
        identical(current.condition, child)) {
      return null;
    }
    if (current is NamedArgument && _uiNames.contains(current.name.lexeme)) {
      return 'argument:${current.name.lexeme}';
    }
    if (current is NamedArgument) return null;
    final call = _callName(current);
    if (call != null) {
      if (_logCalls.contains(call)) return null;
      if (_uiCalls.contains(call)) return 'call:$call';
      if (current is MethodInvocation &&
          call == 'message' &&
          current.target?.toSource() == 'Intl') {
        return null;
      }
      // Do not attribute arguments of an unrelated inner function to its outer
      // Text/Widget, e.g. Text(formatDate('yyyy-MM-dd', value)).
      return null;
    }
    if (current is FunctionDeclaration || current is MethodDeclaration) break;
    child = current;
    current = current.parent;
  }
  return null;
}

String _dartLiteral(StringLiteral node) {
  if (node is SimpleStringLiteral) return node.value;
  if (node is AdjacentStrings) return node.strings.map(_dartLiteral).join();
  if (node is StringInterpolation) {
    return node.elements
        .map(
          (element) => element is InterpolationString ? element.value : '{…}',
        )
        .join();
  }
  return '';
}

AstNode _scope(AstNode node) {
  var current = node;
  while (current.parent != null) {
    if (current is MethodDeclaration ||
        current is FunctionDeclaration ||
        current is ConstructorDeclaration) {
      return current;
    }
    current = current.parent!;
  }
  return current;
}

class _UiReferences extends RecursiveAstVisitor<void> {
  final names = <AstNode, Set<String>>{};
  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_uiContext(node) != null) {
      names.putIfAbsent(_scope(node), () => {}).add(node.name);
    }
    super.visitSimpleIdentifier(node);
  }
}

class _DartStrings extends RecursiveAstVisitor<void> {
  final String source;
  final String path;
  final Map<AstNode, Set<String>> uiReferences;
  final findings = <Finding>[];
  _DartStrings(this.source, this.path, this.uiReferences);

  void add(StringLiteral node) {
    if (node.parent is AdjacentStrings || node.parent is StringInterpolation) {
      return;
    }
    final text = _dartLiteral(node);
    if (!_hasLetters(text.replaceAll('{…}', ''))) return;
    var context = _uiContext(node);
    var ancestor = node.parent;
    AstNode child = node;
    String? excluded;
    while (ancestor != null) {
      if (ancestor is Directive || ancestor is Annotation) {
        excluded = 'Import/export URI or code annotation';
        break;
      }
      if (ancestor is ConstantPattern ||
          (ancestor is IndexExpression && identical(ancestor.index, child)) ||
          (ancestor is MapLiteralEntry && identical(ancestor.key, child)) ||
          (ancestor is BinaryExpression &&
              const {
                '==',
                '!=',
                '<',
                '>',
                '<=',
                '>=',
                '&&',
                '||',
              }.contains(ancestor.operator.lexeme)) ||
          (ancestor is ConditionalExpression &&
              identical(ancestor.condition, child))) {
        excluded = 'Lookup key or comparison operand; not displayed text';
        break;
      }
      if (ancestor is NamedArgument &&
          !_uiNames.contains(ancestor.name.lexeme)) {
        break;
      }
      final call = _callName(ancestor);
      if (call != null && _logCalls.contains(call)) {
        excluded = 'Diagnostic logging, not a UI label';
        break;
      }
      if (ancestor is MethodInvocation &&
          call == 'message' &&
          ancestor.target?.toSource() == 'Intl') {
        excluded = 'Intl.message translation lookup';
        break;
      }
      if (ancestor is VariableDeclaration &&
          (uiReferences[_scope(ancestor)]?.contains(ancestor.name.lexeme) ??
              false)) {
        context ??= 'UI reference:${ancestor.name.lexeme}';
      }
      if (ancestor is FunctionDeclaration || ancestor is MethodDeclaration) {
        break;
      }
      child = ancestor;
      ancestor = ancestor.parent;
    }
    if (excluded != null) return;
    if (context == null && !_humanSentence(text)) return;
    findings.add({
      'file': path,
      'line': '\n'.allMatches(source.substring(0, node.offset)).length + 1,
      'text': text,
      'kind': context ?? 'review:human-language literal',
      'blocking': context != null,
      'status': context != null ? 'unresolved' : 'review',
    });
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    add(node);
    super.visitSimpleStringLiteral(node);
  }

  @override
  void visitStringInterpolation(StringInterpolation node) {
    add(node);
    super.visitStringInterpolation(node);
  }

  @override
  void visitAdjacentStrings(AdjacentStrings node) {
    add(node);
    super.visitAdjacentStrings(node);
  }
}

List<Finding> scanDartSource(String source, String path) {
  final parsed = parseString(
    content: source,
    path: path,
    throwIfDiagnostics: false,
    featureSet: FeatureSet.fromEnableFlags2(
      sdkLanguageVersion: Version(3, 9, 0),
      flags: [],
    ),
  );
  final references = _UiReferences();
  parsed.unit.accept(references);
  final visitor = _DartStrings(source, path, references.names);
  parsed.unit.accept(visitor);
  return [
    for (final error in parsed.errors)
      {
        'file': path,
        'line': parsed.lineInfo.getLocation(error.offset).lineNumber,
        'text': error.message,
        'kind': 'dart-parse',
        'blocking': true,
        'status': 'unresolved',
      },
    ...visitor.findings,
  ];
}

// Native code is lexed so comments and strings cannot impersonate API calls.
// A conservative review tier retains phrases outside known UI sinks rather
// than declaring them translated. It is not a whole-program dataflow proof.
final _nativeTokens = RegExp(
  r'''//[^\n]*|/\*[\s\S]*?\*/|"""[\s\S]*?"""|(?:@|L|u8|u|U)?"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*' ''',
  multiLine: true,
);

List<Finding> scanNativeSource(String source, String path) {
  final findings = <Finding>[];
  final sanitized = source.split('');
  final literals = <({int start, int end, String text})>[];
  for (final match in _nativeTokens.allMatches(source)) {
    final token = match.group(0)!;
    final comment = token.startsWith('//') || token.startsWith('/*');
    if (!comment && token.contains('"')) {
      final triple = token.startsWith('"""');
      final start = triple ? 3 : token.indexOf('"') + 1;
      final end = token.length - (triple ? 3 : 1);
      literals.add((
        start: match.start,
        end: match.end,
        text: token.substring(start, end),
      ));
    }
    for (var i = match.start; i < match.end; i++) {
      if (sanitized[i] != '\n') sanitized[i] = ' ';
    }
  }
  final code = sanitized.join();
  const ui = {
    'makeText',
    'setContentTitle',
    'setContentText',
    'setSubText',
    'setTicker',
    'setText',
    'setTitle',
    'setMessage',
    'setPositiveButton',
    'setNegativeButton',
    'setNeutralButton',
    'setContentDescription',
    'setDescription',
    'NSMenuItem',
    'UIAlertAction',
    'MessageBox',
    'MessageBoxW',
    'MessageBoxA',
    'SetWindowText',
    'SetWindowTextW',
    'AppendMenu',
    'AppendMenuW',
    'gtk_window_set_title',
    'gtk_label_new',
    'gtk_button_new_with_label',
    'gtk_menu_item_new_with_label',
    'NotificationChannel',
  };
  for (final literal in literals) {
    if (!_hasLetters(
      literal.text.replaceAll(RegExp(r'\$\{[^}]*\}|\$[A-Za-z_]\w*'), ''),
    )) {
      continue;
    }
    final prefix = code.substring(0, literal.start);
    final stack = <String>[];
    for (final token in RegExp(
      r'[A-Za-z_][\w.:]*\s*\(|[()]',
    ).allMatches(prefix)) {
      final part = token.group(0)!;
      if (part.endsWith('(')) {
        stack.add(
          part.substring(0, part.length - 1).trim().split(RegExp(r'[.:]')).last,
        );
      } else if (part == ')' && stack.isNotEmpty) {
        stack.removeLast();
      }
    }
    final linePrefix = prefix.substring(prefix.lastIndexOf('\n') + 1);
    final property = RegExp(
      r'(?:\.|\b)(text|title|subtitle|label|contentDescription|toolTip|message)\s*[:=]\s*$',
    ).firstMatch(linePrefix);
    final sink = stack.where(ui.contains).lastOrNull;
    if (RegExp(
      r'\b(?:Log|logger|NSLog|printf|fprintf)\b',
    ).hasMatch(linePrefix)) {
      continue;
    }
    if (sink == null && property == null && !_humanSentence(literal.text)) {
      continue;
    }
    final blocking = sink != null || property != null;
    findings.add({
      'file': path,
      'line': '\n'.allMatches(source.substring(0, literal.start)).length + 1,
      'text': literal.text,
      'kind': sink != null
          ? 'native-call:$sink'
          : property != null
          ? 'native-property:${property[1]}'
          : 'review:native literal',
      'blocking': blocking,
      'status': blocking ? 'unresolved' : 'review',
    });
  }
  return findings;
}

List<Finding> _scanMarkup(
  String source,
  String path, {
  Map<String, String> nativeMenus = const {},
}) {
  final findings = <Finding>[];
  final document = XmlDocument.parse(source);
  const attributes = {
    'text',
    'hint',
    'label',
    'contentDescription',
    'title',
    'toolTip',
    'placeholderString',
  };
  var cursor = 0;
  for (final element in document.descendants.whereType<XmlElement>()) {
    final elementOffset = source.indexOf('<${element.name}', cursor);
    if (elementOffset >= 0) {
      cursor = elementOffset + element.name.toString().length + 1;
    }
    for (final attribute in element.attributes) {
      final text = attribute.value;
      if (!attributes.contains(attribute.name.local) ||
          !_hasLetters(text) ||
          text.startsWith('@') ||
          text.startsWith('?') ||
          text.startsWith(r'${')) {
        continue;
      }
      String? reason;
      if (path == 'macos/Runner/Base.lproj/MainMenu.xib' &&
          attribute.name.local == 'title') {
        final parent = element.parent;
        final identifier = element.name.local == 'menuItem'
            ? element.getAttribute('identifier')
            : element.name.local == 'menu' &&
                  parent is XmlElement &&
                  parent.name.local == 'menuItem'
            ? parent.getAttribute('identifier')
            : null;
        if (nativeMenus.containsKey(identifier)) {
          reason =
              'Interface Builder startup fallback; $identifier is replaced by ${nativeMenus[identifier]} through nativeMenuLabels and the updateMenu channel.';
        } else if (element.name.local == 'menu' &&
            element.getAttribute('systemMenu') == 'main') {
          reason =
              'NSApplication main-menu container title is not a visible menu item.';
        } else if (element.name.local == 'window' && text == 'APP_NAME') {
          reason =
              'Build-time product-name token for the native window, not natural-language text.';
        }
      }
      final offset = source.indexOf(
        '${attribute.name}="',
        elementOffset < 0 ? 0 : elementOffset,
      );
      findings.add({
        'file': path,
        'line': offset < 0
            ? 1
            : '\n'.allMatches(source.substring(0, offset)).length + 1,
        'text': text,
        'kind': 'markup:${element.name.local}.${attribute.name.local}',
        'blocking': reason == null,
        'status': reason == null ? 'unresolved' : 'allowed',
        'reason': ?reason,
      });
    }
  }
  return findings;
}

Map<String, String> _nativeMenuMappings(
  Directory root,
  Map<String, dynamic> base,
  List<Finding> issues,
) {
  const mappingPath = 'lib/common/native_localizations.dart';
  final xib = File(p.join(root.path, 'macos/Runner/Base.lproj/MainMenu.xib'));
  if (!xib.existsSync()) return {};
  final mappingFile = File(p.join(root.path, mappingPath));
  if (!mappingFile.existsSync()) {
    issues.add(
      _issue(
        'native-menu-mapping',
        mappingPath,
        'Native menu localization map is missing',
      ),
    );
    return {};
  }
  final result = <String, String>{};
  try {
    final parsed = parseString(
      content: mappingFile.readAsStringSync(),
      path: mappingPath,
      throwIfDiagnostics: false,
    );
    final function = parsed.unit.declarations
        .whereType<FunctionDeclaration>()
        .where((entry) => entry.name.lexeme == 'nativeMenuLabels')
        .firstOrNull;
    final body = function?.functionExpression.body;
    if (body is! ExpressionFunctionBody ||
        body.expression is! SetOrMapLiteral) {
      throw const FormatException(
        'nativeMenuLabels must expose a literal identifier-to-ARB map',
      );
    }
    for (final entry in (body.expression as SetOrMapLiteral).elements) {
      if (entry is! MapLiteralEntry || entry.key is! SimpleStringLiteral) {
        throw const FormatException(
          'Native menu mapping entries must have literal identifiers',
        );
      }
      final id = (entry.key as SimpleStringLiteral).value;
      final source = entry.value.toSource();
      final arb = RegExp(
        r'^l10n\.([a-zA-Z_][a-zA-Z0-9_]*)$',
      ).firstMatch(source)?[1];
      final trademark =
          entry.value is SimpleStringLiteral &&
          (entry.value as SimpleStringLiteral).value == 'Fluxora';
      if ((!trademark && (arb == null || base[arb] is! String)) ||
          result.containsKey(id)) {
        issues.add(
          _issue(
            'native-menu-mapping',
            mappingPath,
            '$id must map once to an existing ARB getter or the product trademark',
          ),
        );
      } else {
        result[id] = trademark ? 'product trademark Fluxora' : 'ARB $arb';
      }
    }
    final document = XmlDocument.parse(xib.readAsStringSync());
    final ids = <String>{};
    for (final item
        in document
            .findAllElements('menuItem')
            .where((item) => item.getAttribute('title') != null)) {
      final id = item.getAttribute('identifier');
      if (id == null || !ids.add(id) || !result.containsKey(id)) {
        issues.add(
          _issue(
            'native-menu-mapping',
            'macos/Runner/Base.lproj/MainMenu.xib',
            'Menu item ${item.getAttribute('id') ?? item.getAttribute('title')} requires a unique mapped identifier',
          ),
        );
      }
    }
    for (final stale in result.keys.toSet().difference(ids)) {
      issues.add(
        _issue(
          'native-menu-mapping',
          mappingPath,
          '$stale has no Interface Builder menu item',
        ),
      );
    }
  } catch (error) {
    issues.add(_issue('native-menu-mapping', mappingPath, '$error'));
  }
  return result;
}

const _androidQualifiers = {
  'en': 'values',
  'zh_CN': 'values-zh-rCN',
  'zh_TC': 'values-zh-rTW',
  'ja': 'values-ja',
  'ko': 'values-ko',
  'ru': 'values-ru',
  'fa': 'values-fa',
};

Map<String, int> _androidArguments(String value) {
  final arguments = <String, int>{};
  final format = RegExp(
    r'%(?:(\d+)\$)?([-#+ 0,(<]*)(\d+)?(?:\.\d+)?([tT][a-zA-Z]|[bBhHsScCdoxXeEfgGaA%n])',
  );
  var implicit = 0;
  String? previous;
  for (var i = 0; i < value.length; i++) {
    if (value[i] != '%') continue;
    final match = format.matchAsPrefix(value, i);
    if (match == null) {
      throw const FormatException('Invalid Android format specifier');
    }
    i = match.end - 1;
    final conversion = match[4]!;
    if (conversion == '%' || conversion == 'n') continue;
    final index = match[2]!.contains('<')
        ? previous
        : match[1] ?? '${++implicit}';
    if (index == null || int.parse(index) < 1) {
      throw const FormatException('Invalid Android argument index');
    }
    previous = index;
    final signature = '$index:${conversion.toLowerCase()}';
    arguments.update(signature, (count) => count + 1, ifAbsent: () => 1);
  }
  return arguments;
}

List<Finding> _auditAndroidResources(Directory root) {
  final res = Directory(
    p.join(root.path, 'android', 'app', 'src', 'main', 'res'),
  );
  if (!res.existsSync()) return [];
  final issues = <Finding>[];
  final resources = <String, Map<String, XmlElement>>{};
  for (final locale in _androidQualifiers.entries) {
    final path = 'android/app/src/main/res/${locale.value}/strings.xml';
    final file = File(p.join(root.path, path));
    if (!file.existsSync()) {
      issues.add(
        _issue(
          'android-missing-locale',
          path,
          'Required native locale is missing',
        ),
      );
      continue;
    }
    try {
      final document = XmlDocument.parse(file.readAsStringSync());
      if (document.rootElement.name.local != 'resources') {
        throw const FormatException('Expected resources root');
      }
      final entries = resources[locale.key] = {};
      for (final element in document.rootElement.childElements) {
        if (!const {
          'string',
          'plurals',
          'string-array',
        }.contains(element.name.local)) {
          continue;
        }
        final name = element.getAttribute('name');
        if (name == null ||
            !RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(name)) {
          issues.add(
            _issue('android-key', path, 'Invalid native resource name', name),
          );
          continue;
        }
        if (entries.containsKey(name)) {
          issues.add(
            _issue(
              'android-duplicate',
              path,
              'Duplicate native resource',
              name,
            ),
          );
        }
        entries[name] = element;
        final values = element.name.local == 'string'
            ? [element]
            : element.findElements('item').toList();
        if (values.isEmpty) {
          issues.add(
            _issue('android-empty', path, 'Native resource is empty', name),
          );
        }
        if (element.name.local == 'plurals') {
          final quantities = values
              .map((item) => item.getAttribute('quantity'))
              .toList();
          if (!quantities.contains('other') ||
              quantities.toSet().length != quantities.length ||
              quantities.any(
                (quantity) => !const {
                  'zero',
                  'one',
                  'two',
                  'few',
                  'many',
                  'other',
                }.contains(quantity),
              )) {
            issues.add(
              _issue(
                'android-plural',
                path,
                'Plural requires unique valid quantities and other',
                name,
              ),
            );
          }
        }
        for (final item in values) {
          if (item.innerText.trim().isEmpty) {
            issues.add(
              _issue('android-empty', path, 'Native message is empty', name),
            );
          }
          final unicode = _unicodeProblem(item.innerText);
          if (unicode != null) {
            issues.add(_issue('android-unicode', path, unicode, name));
          }
          if (element.getAttribute('formatted') != 'false') {
            try {
              _androidArguments(item.innerText);
            } on FormatException catch (error) {
              issues.add(_issue('android-format', path, error.message, name));
            }
          }
        }
      }
    } catch (error) {
      issues.add(_issue('android-load', path, '$error'));
    }
  }
  final base = resources['en'];
  if (base == null) return issues;
  for (final locale in resources.entries.where((entry) => entry.key != 'en')) {
    final path =
        'android/app/src/main/res/${_androidQualifiers[locale.key]}/strings.xml';
    for (final name in locale.value.keys.toSet().difference(
      base.keys.toSet(),
    )) {
      issues.add(
        _issue(
          'android-extra-key',
          path,
          'Native key has no English source',
          name,
        ),
      );
    }
    for (final source in base.entries) {
      if (source.value.getAttribute('translatable') == 'false') continue;
      final translated = locale.value[source.key];
      if (translated == null) {
        issues.add(
          _issue(
            'android-missing-key',
            path,
            'Missing native translation',
            source.key,
          ),
        );
        continue;
      }
      if (source.value.name.local != translated.name.local ||
          (source.value.getAttribute('formatted') ?? 'true') !=
              (translated.getAttribute('formatted') ?? 'true') ||
          translated.getAttribute('translatable') == 'false') {
        issues.add(
          _issue(
            'android-type',
            path,
            'Native resource type or formatting contract differs',
            source.key,
          ),
        );
        continue;
      }
      final sourceItems = source.value.name.local == 'string'
          ? [source.value]
          : source.value.findElements('item').toList();
      final translatedItems = translated.name.local == 'string'
          ? [translated]
          : translated.findElements('item').toList();
      if (source.value.name.local == 'string-array' &&
          sourceItems.length != translatedItems.length) {
        issues.add(
          _issue(
            'android-array',
            path,
            'Native array length differs',
            source.key,
          ),
        );
      }
      for (var i = 0; i < translatedItems.length; i++) {
        final item = translatedItems[i];
        final expected = source.value.name.local == 'plurals'
            ? sourceItems
                      .where(
                        (value) =>
                            value.getAttribute('quantity') ==
                            item.getAttribute('quantity'),
                      )
                      .firstOrNull ??
                  sourceItems
                      .where(
                        (value) => value.getAttribute('quantity') == 'other',
                      )
                      .firstOrNull
            : (i < sourceItems.length ? sourceItems[i] : null);
        if (expected == null ||
            source.value.getAttribute('formatted') == 'false') {
          continue;
        }
        try {
          if (!const DeepCollectionEquality().equals(
            _androidArguments(expected.innerText),
            _androidArguments(item.innerText),
          )) {
            issues.add(
              _issue(
                'android-arguments',
                path,
                'Native format argument types or counts differ',
                source.key,
              ),
            );
          }
        } on FormatException {
          // Syntax is reported when the original resource is read above.
        }
      }
    }
  }
  return issues;
}

List<Finding> auditWindowsInstaller(Directory root) {
  const prefix = 'windows/packaging/exe';
  final configFile = File(p.join(root.path, prefix, 'make_config.yaml'));
  if (!configFile.existsSync()) return [];
  try {
    final config = loadYaml(configFile.readAsStringSync()) as Map;
    installerLocaleVariables(
      root,
      config,
      helperServiceName: 'FluxoraHelperService',
    );
    final template = File(
      p.join(root.path, prefix, 'inno_setup.iss'),
    ).readAsStringSync();
    if (!template.contains('{{INSTALLER_LANGUAGES}}') ||
        !template.contains('{{INSTALLER_CUSTOM_MESSAGES}}')) {
      throw const FormatException(
        'Installer must consume the shared ARB messages and all locales',
      );
    }
    final customMessages = template
        .split('[CustomMessages]')
        .last
        .split('[Tasks]')
        .first
        .trim();
    if (customMessages != '{{INSTALLER_CUSTOM_MESSAGES}}') {
      throw const FormatException(
        'Installer custom messages must come from ARB',
      );
    }
    for (final match in RegExp(
      r"CustomMessage\('([^']+)'\)",
    ).allMatches(template)) {
      if (!installerMessageKeys.containsKey(match[1])) {
        throw FormatException('Unmapped installer message: ${match[1]}');
      }
    }
  } catch (error) {
    return [_issue('windows-installer', prefix, '$error')];
  }
  return [];
}

Map<String, Object?> auditRepository(Directory root) {
  final issues = <Finding>[];
  final arbs = <String, Map<String, dynamic>>{};
  for (final locale in supportedLocales) {
    final file = File(p.join(root.path, 'arb', 'intl_$locale.arb'));
    if (!file.existsSync()) continue;
    try {
      arbs[locale] = _jsonObject(file.readAsStringSync());
    } catch (error) {
      issues.add(_issue('arb-load', 'arb/intl_$locale.arb', '$error'));
    }
  }
  issues.addAll(auditArbs(arbs));
  issues.addAll(_auditAndroidResources(root));
  issues.addAll(auditWindowsInstaller(root));
  final nativeMenus = _nativeMenuMappings(root, arbs['en'] ?? {}, issues);
  final candidates = <Finding>[];
  final excluded = <Finding>[];
  final files = <File>[];
  for (final directory in [
    'lib',
    'android/app/src/main',
    'windows/runner',
    'windows/packaging/exe',
    'macos/Runner',
    'linux',
  ]) {
    final dir = Directory(p.join(root.path, directory));
    if (!dir.existsSync()) continue;
    files.addAll(
      dir.listSync(recursive: true, followLinks: false).whereType<File>(),
    );
  }
  files.sort((a, b) => a.path.compareTo(b.path));
  for (final file in files) {
    final path = p.relative(file.path, from: root.path).replaceAll('\\', '/');
    final ext = p.extension(path).toLowerCase();
    if (!const {
      '.dart',
      '.kt',
      '.java',
      '.swift',
      '.cpp',
      '.cc',
      '.c',
      '.h',
      '.m',
      '.mm',
      '.xml',
      '.xib',
      '.storyboard',
      '.rc',
      '.iss',
    }.contains(ext)) {
      continue;
    }
    if (path.startsWith('lib/l10n/') ||
        path.contains('/generated/') ||
        path.endsWith('.g.dart') ||
        path.endsWith('.freezed.dart') ||
        path.contains('generated_plugin_registrant')) {
      excluded.add({
        'file': path,
        'reason':
            'Generated source; its editable ARB or generator input is audited separately',
      });
      continue;
    }
    if (RegExp(r'/res/values[^/]*/strings\.xml$').hasMatch(path)) continue;
    try {
      final source = file.readAsStringSync();
      if (ext == '.dart') {
        candidates.addAll(scanDartSource(source, path));
      } else if (const {'.xml', '.xib', '.storyboard'}.contains(ext)) {
        candidates.addAll(_scanMarkup(source, path, nativeMenus: nativeMenus));
      } else {
        candidates.addAll(scanNativeSource(source, path));
      }
    } catch (error) {
      issues.add(_issue('source-load', path, '$error'));
    }
  }
  final allowFile = File(p.join(root.path, 'tool', 'l10n_allowlist.json'));
  final used = <String>{};
  var allow = <String, dynamic>{};
  try {
    allow = _jsonObject(allowFile.readAsStringSync());
    if (allow['version'] != 1) {
      throw const FormatException('Expected allowlist version 1');
    }
    for (final category in ['terms', 'literals']) {
      for (final entry in (allow[category] as List? ?? [])) {
        if (entry is! Map ||
            entry['text'] is! String ||
            entry['reason'] is! String ||
            (entry['reason'] as String).trim().length < 10 ||
            (entry['text'] as String).isEmpty ||
            (category == 'literals' &&
                (entry['file'] is! String ||
                    (entry['file'] as String).contains(RegExp(r'[*?\\]')) ||
                    p.posix.isAbsolute(entry['file'] as String) ||
                    (entry['file'] as String).split('/').contains('..')))) {
          issues.add(
            _issue(
              'allowlist',
              'tool/l10n_allowlist.json',
              'Entries require exact text, a reason and an exact file for literals',
            ),
          );
          continue;
        }
        for (final finding in candidates) {
          if (finding['kind'] == 'dart-parse') continue;
          if (finding['text'] == entry['text'] &&
              (category == 'terms' || finding['file'] == entry['file'])) {
            finding['blocking'] = false;
            finding['status'] = 'allowed';
            finding['reason'] = entry['reason'];
            used.add('$category:${entry['file'] ?? ''}:${entry['text']}');
          }
        }
      }
    }
  } catch (error) {
    issues.add(_issue('allowlist-load', 'tool/l10n_allowlist.json', '$error'));
  }
  final unresolved = candidates
      .where((entry) => entry['blocking'] == true)
      .length;
  return {
    'version': 1,
    'passed': issues.isEmpty && unresolved == 0,
    'locales': {
      for (final entry in arbs.entries)
        entry.key: entry.value.keys.where((key) => !key.startsWith('@')).length,
    },
    'summary': {
      'resourceErrors': issues.length,
      'unresolvedUiLiterals': unresolved,
      'reviewCandidates': candidates
          .where((entry) => entry['status'] == 'review')
          .length,
      'allowedLiterals': candidates
          .where((entry) => entry['status'] == 'allowed')
          .length,
    },
    'issues': issues,
    'candidates': candidates,
    'excludedSources': excluded,
    'scope': {
      'sourceRoots': [
        'lib',
        'android/app/src/main',
        'windows/runner',
        'windows/packaging/exe',
        'windows/packaging/exe (installer locale and message contracts)',
        'macos/Runner',
        'linux',
      ],
      'outsideScope': [
        'Tests and fixtures',
        'Third-party plugins',
        'Core protocol implementation',
      ],
      'reviewTier':
          'Human-language literals outside known UI sinks need manual attribution. Static scanning does not prove all runtime dataflows.',
      'placeholderOrder':
          'Translations may reorder named arguments; sets, simple-message counts, types and ICU contracts are checked.',
    },
  };
}

void main(List<String> args) {
  var root = Directory.current;
  String? reportPath;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--help') {
      stdout.writeln(
        'Usage: dart run tool/l10n_audit.dart [--root PATH] [--report PATH]',
      );
      return;
    }
    if ((args[i] == '--root' || args[i] == '--report') && i + 1 < args.length) {
      final option = args[i++];
      if (option == '--root') root = Directory(args[i]);
      if (option == '--report') reportPath = args[i];
    } else {
      stderr.writeln('Unknown or incomplete argument: ${args[i]}');
      exitCode = 64;
      return;
    }
  }
  final report = auditRepository(root);
  if (reportPath != null) {
    final output = File(reportPath)..parent.createSync(recursive: true);
    output.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(report)}\n',
    );
  }
  stdout.writeln(
    'L10N ${report['passed'] == true ? 'PASS' : 'FAIL'}: ${jsonEncode(report['summary'])}',
  );
  for (final issue in (report['issues'] as List).take(25)) {
    stdout.writeln(
      '${issue['file']}:${issue['key'] ?? ''} [${issue['code']}] ${issue['message']}',
    );
  }
  for (final finding
      in (report['candidates'] as List)
          .where((entry) => entry['blocking'] == true)
          .take(25)) {
    stdout.writeln(
      '${finding['file']}:${finding['line']} [${finding['kind']}] ${finding['text']}',
    );
  }
  if (reportPath != null) stdout.writeln('Full report: $reportPath');
  exitCode = report['passed'] == true ? 0 : 1;
}
