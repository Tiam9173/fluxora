import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fluxora/views/about/update_install_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'desktop updates hand verified packages to the native system opener',
    () {
      final source = File(
        'lib/views/about/update_install_dialog.dart',
      ).readAsStringSync();

      expect(source, contains('system.isMacOS || system.isLinux'));
      expect(source, contains("system.isMacOS ? 'open' : 'xdg-open'"));
      expect(source, contains("Process.run('chmod', ['u+x', installer.path])"));
      expect(source, contains('windows?.runas(installer.path'));
      expect(source, contains('app.installApk(installer.path)'));
    },
  );

  test('update failure summary identifies safe stage and HTTP status only', () {
    final requestOptions = RequestOptions(
      path: 'https://user:secret@example.invalid/releases?token=private',
    );
    final error = DioException(
      requestOptions: requestOptions,
      response: Response(requestOptions: requestOptions, statusCode: 503),
      message: 'private response body',
    );

    final summary = safeUpdateFailureSummary('release metadata', error);

    expect(summary, contains('release metadata'));
    expect(summary, contains('dio=unknown'));
    expect(summary, contains('http=503'));
    expect(summary, isNot(contains('secret')));
    expect(summary, isNot(contains('private')));
    expect(summary, isNot(contains('example.invalid')));
  });

  test('file and process failure summaries omit paths and exception text', () {
    final fileError = FileSystemException(
      'private file detail',
      r'C:\Users\private\Fluxora.exe',
      OSError('private OS detail', 5),
    );
    final processError = ProcessException(
      r'C:\Users\private\Fluxora.exe',
      const ['private argument'],
      'private process detail',
      2,
    );

    final fileSummary = safeUpdateFailureSummary(
      'package transfer and verification',
      fileError,
    );
    final processSummary = safeUpdateFailureSummary(
      'platform installer handoff',
      processError,
    );

    expect(fileSummary, contains('os=5'));
    expect(fileSummary, isNot(contains('C:\\')));
    expect(fileSummary, isNot(contains('private')));
    expect(processSummary, contains('process=2'));
    expect(processSummary, isNot(contains('C:\\')));
    expect(processSummary, isNot(contains('private')));
  });
}
