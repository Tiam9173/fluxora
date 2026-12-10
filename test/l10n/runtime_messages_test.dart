import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:intl_utils/src/parser/icu_parser.dart';
import 'package:intl_utils/src/parser/message_format.dart';
import 'package:fluxora/l10n/intl/messages_en.dart' as en;
import 'package:fluxora/l10n/intl/messages_fa.dart' as fa;
import 'package:fluxora/l10n/intl/messages_ja.dart' as ja;
import 'package:fluxora/l10n/intl/messages_ko.dart' as ko;
import 'package:fluxora/l10n/intl/messages_ru.dart' as ru;
import 'package:fluxora/l10n/intl/messages_zh_CN.dart' as zh_cn;
import 'package:fluxora/l10n/intl/messages_zh_TC.dart' as zh_tc;
// Already locked by intl_utils, matching the localization audit parser.
// ignore: depend_on_referenced_packages
import 'package:petitparser/petitparser.dart';

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('arb/intl_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

Map<String, List<String>> _arguments(String locale) {
  final source = File('lib/l10n/intl/messages_$locale.dart').readAsStringSync();
  final functions = <String, List<String>>{
    for (final match in RegExp(
      r'static String (m\d+)\(([^)]*)\)',
    ).allMatches(source))
      match[1]!: match[2]!
          .split(',')
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(),
  };
  return {
    for (final match in RegExp(r'"([^"]+)": (m\d+),').allMatches(source))
      match[1]!: functions[match[2]]!,
  };
}

List<BaseElement> _parseMessage(String value) {
  // Keep this parser aligned with tool/l10n_audit.dart. A regex cannot tell
  // an ICU argument from a plural branch such as `one{year}`.
  final parser = IcuParser();
  final lessThan = char('<').map((_) => LiteralElement('<'));
  parser.interiorText.set((parser.contents | lessThan).star());
  final result = (parser.contents | lessThan).star().end().parse(value);
  if (result is Failure) {
    throw FormatException(result.message, value, result.position);
  }
  return List<BaseElement>.from((result as Success).value);
}

({Set<String> arguments, Set<String> selectors}) _messageNames(String value) {
  final arguments = <String>{};
  final selectors = <String>{};
  void visit(List<BaseElement> elements) {
    for (final element in elements) {
      if (element is ArgumentElement) {
        arguments.add(element.value);
      }
      final options = switch (element) {
        PluralElement(:final options) => options,
        GenderElement(:final options) => options,
        SelectElement(:final options) => options,
        _ => const <Option>[],
      };
      if (options.isNotEmpty) {
        selectors.add(element.value);
        for (final option in options) {
          visit(option.value);
        }
      }
    }
  }

  visit(_parseMessage(value));
  return (arguments: arguments, selectors: selectors);
}

Set<String> _placeholders(String value) {
  final names = _messageNames(value);
  return {...names.arguments, ...names.selectors};
}

Set<String> _selectors(String value) => _messageNames(value).selectors;

void _expectUnicode(String value, String description) {
  expect(value, isNot(contains('\uFFFD')), reason: description);
  expect(
    RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]').hasMatch(value),
    isFalse,
    reason: '$description has a control character',
  );
  for (var i = 0; i < value.length; i++) {
    final unit = value.codeUnitAt(i);
    if (unit >= 0xd800 && unit <= 0xdbff) {
      expect(i + 1, lessThan(value.length), reason: description);
      final next = value.codeUnitAt(++i);
      expect(next >= 0xdc00 && next <= 0xdfff, isTrue, reason: description);
    } else {
      expect(unit >= 0xdc00 && unit <= 0xdfff, isFalse, reason: description);
    }
  }
}

void main() {
  final english = _arb('en');
  final keys = english.keys.where((key) => !key.startsWith('@')).toSet();
  final tables = {
    'en': en.messages.messages,
    'zh_CN': zh_cn.messages.messages,
    'zh_TC': zh_tc.messages.messages,
    'ja': ja.messages.messages,
    'ko': ko.messages.messages,
    'ru': ru.messages.messages,
    'fa': fa.messages.messages,
  };

  for (final entry in tables.entries) {
    final locale = entry.key;
    final messages = entry.value;
    final arb = _arb(locale);
    final arguments = _arguments(locale);

    test(
      '$locale generated runtime invokes every message without Unicode errors',
      () {
        expect(messages.keys.toSet(), keys);
        expect(arb.keys.where((key) => !key.startsWith('@')).toSet(), keys);
        Intl.withLocale(locale, () {
          for (final key in keys) {
            final names = arguments[key] ?? const <String>[];
            final selectors = _selectors(arb[key] as String);
            for (final sample in selectors.isEmpty ? [7] : [0, 1, 2, 5, 21]) {
              final values = [
                for (final name in names)
                  selectors.contains(name) ? sample : 'L10N_${name}_42',
              ];
              final result = Function.apply(messages[key]! as Function, values);
              expect(result, isA<String>(), reason: '$locale.$key');
              expect(
                (result as String).trim(),
                isNotEmpty,
                reason: '$locale.$key',
              );
              _expectUnicode(result, '$locale.$key');
              for (final name in names.where(
                (name) => !selectors.contains(name),
              )) {
                expect(
                  result,
                  contains('L10N_${name}_42'),
                  reason: '$locale.$key',
                );
              }
              expect(
                RegExp(r'\{[A-Za-z_][A-Za-z0-9_]*\}').hasMatch(result),
                isFalse,
                reason: '$locale.$key has an unsubstituted placeholder',
              );
            }
          }
        });
      },
    );

    test(
      '$locale generated positional arguments preserve all ARB placeholders',
      () {
        for (final key in keys) {
          final expected = _placeholders(english[key] as String);
          expect(
            _placeholders(arb[key] as String),
            expected,
            reason: '$locale.$key',
          );
          expect(
            (arguments[key] ?? const <String>[]).toSet(),
            expected,
            reason: '$locale.$key generated argument list',
          );
        }
      },
    );
  }
}
