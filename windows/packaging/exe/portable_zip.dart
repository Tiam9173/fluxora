import 'dart:io';

import 'package:path/path.dart' as path;

/// Uses standard ZIP/Deflate so Explorer can extract the portable edition.
/// 7-Zip's longer match search reduces download size without changing payloads.
Future<void> createPortableZip(Directory source, File destination) async {
  final sevenZipCommands = <String>{
    '7z',
    for (final key in ['ProgramFiles', 'ProgramFiles(x86)'])
      if (Platform.environment[key] case final String directory)
        path.join(directory, '7-Zip', '7z.exe'),
  };
  final target = destination.absolute.path;
  String psLiteral(String value) => "'${value.replaceAll("'", "''")}'";
  final commands = <List<String>>[
    for (final sevenZip in sevenZipCommands)
      [
        sevenZip,
        'a',
        '-tzip',
        '-mm=Deflate',
        '-mx=9',
        '-mfb=258',
        '-mpass=15',
        '-mcu=on',
        '-bd',
        '-y',
        target,
        '*',
      ],
    [
      'tar',
      '-a',
      '-c',
      '-f',
      target,
      '--options',
      'zip:compression-level=9,zip:hdrcharset=UTF-8',
      '*',
    ],
    if (Platform.isWindows)
      [
        'powershell',
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        'Compress-Archive -Path ${psLiteral(path.join(source.absolute.path, '*'))} '
            '-DestinationPath ${psLiteral(target)} -Force',
      ],
  ];
  await destination.parent.create(recursive: true);
  final failures = <String>[];
  for (final command in commands) {
    // A failed compressor may leave an incomplete archive. Never append the
    // next attempt to it or treat the previous attempt's file as success.
    if (await destination.exists()) await destination.delete();
    try {
      final result = await Process.run(
        command.first,
        command.skip(1).toList(),
        workingDirectory: source.absolute.path,
      );
      if (result.exitCode == 0 &&
          await destination.exists() &&
          await destination.length() > 0) {
        return;
      }
      failures.add('${command.first}: ${result.exitCode} ${result.stderr}');
    } on ProcessException catch (error) {
      failures.add('${command.first}: ${error.message}');
    }
  }
  if (await destination.exists()) await destination.delete();
  throw ProcessException('ZIP packaging', [], failures.join('\n'));
}
