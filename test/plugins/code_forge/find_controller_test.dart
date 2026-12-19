import 'dart:io';

import 'package:code_forge/code_forge.dart'
    show CodeForgeController, FindController, RustLib;
// ignore: depend_on_referenced_packages
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated_io.dart'
    show ExternalLibrary;
import 'package:flutter_test/flutter_test.dart';

const _rustLibPath = String.fromEnvironment(
  'SCRIPT_DLL',
  defaultValue:
      'build/windows/x64/plugins/code_forge/cargokit_build/'
      'x86_64-pc-windows-msvc/release/code_forge.dll',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final rustLib = File(_rustLibPath);
  setUpAll(() async {
    if (rustLib.existsSync()) {
      await RustLib.init(
        externalLibrary: ExternalLibrary.open(rustLib.absolute.path),
      );
    }
  });

  test('next flushes a pending search before using its results', () {
    final editor = CodeForgeController()..text = 'needle';
    final finder = FindController(editor)..isActive = true;
    addTearDown(finder.dispose);
    addTearDown(editor.dispose);
    finder.findInputController.text = 'needle';

    expect(finder.matchCount, 0);

    finder.next();

    expect(finder.matchCount, 1);
    expect(finder.currentMatchIndex, 0);
    expect(editor.searchHighlights, hasLength(1));
  }, skip: !rustLib.existsSync());

  test('previous flushes a pending search before navigating', () {
    final editor = CodeForgeController()..text = 'needle needle';
    final finder = FindController(editor)..isActive = true;
    addTearDown(finder.dispose);
    addTearDown(editor.dispose);
    finder.findInputController.text = 'needle';

    finder.previous();

    expect(finder.matchCount, 2);
    expect(finder.currentMatchIndex, 1);
  }, skip: !rustLib.existsSync());

  test('replace flushes a pending search before replacing', () {
    final editor = CodeForgeController()..text = 'before';
    final finder = FindController(editor)..isActive = true;
    addTearDown(finder.dispose);
    addTearDown(editor.dispose);
    finder
      ..findInputController.text = 'before'
      ..replaceInputController.text = 'after';

    finder.replace();

    expect(editor.text, 'after');
  }, skip: !rustLib.existsSync());

  test('replace all flushes a pending search before replacing', () {
    final editor = CodeForgeController()..text = 'before before';
    final finder = FindController(editor)..isActive = true;
    addTearDown(finder.dispose);
    addTearDown(editor.dispose);
    finder
      ..findInputController.text = 'before'
      ..replaceInputController.text = 'after';

    finder.replaceAll();

    expect(editor.text, 'after after');
  }, skip: !rustLib.existsSync());

  test('the highlight limit does not truncate multiline replace all', () {
    final editor = CodeForgeController()..text = '🚀item\n' * 1000;
    final finder = FindController(editor)..isActive = true;
    addTearDown(finder.dispose);
    addTearDown(editor.dispose);
    finder
      ..isRegex = true
      ..find('^🚀item')
      ..flushPendingSearch();
    expect(finder.matchCount, 1000);
    expect(finder.hasMoreMatches, isFalse);
    expect(editor.searchHighlights.last.start, 999 * 6);
    editor.text = '🚀item\n' * 1001;
    finder.flushPendingSearch();
    expect(finder.matchCount, 1000);
    expect(finder.hasMoreMatches, isTrue);
    finder.replaceInputController.text = 'changed';
    finder.replaceAll();
    expect(editor.text, 'changed\n' * 1001);
  }, skip: !rustLib.existsSync());

  test('deactivating cancels a pending search', () async {
    final editor = CodeForgeController()..text = 'needle';
    final finder = FindController(editor)..isActive = true;
    addTearDown(finder.dispose);
    addTearDown(editor.dispose);
    finder.find('needle');

    finder.isActive = false;
    editor.text = 'another needle';
    await Future<void>.delayed(const Duration(milliseconds: 550));

    expect(finder.matchCount, 0);
    expect(editor.searchHighlights, isEmpty);
    finder.isActive = true;
    finder.flushPendingSearch();
    expect(finder.matchCount, 1);
  }, skip: !rustLib.existsSync());

  test('clear cancels a pending search', () async {
    final editor = CodeForgeController()..text = 'needle';
    final finder = FindController(editor)..isActive = true;
    addTearDown(finder.dispose);
    addTearDown(editor.dispose);
    finder.find('needle');

    finder.clear();
    await Future<void>.delayed(const Duration(milliseconds: 550));

    expect(finder.matchCount, 0);
    expect(editor.searchHighlights, isEmpty);
  }, skip: !rustLib.existsSync());
}
