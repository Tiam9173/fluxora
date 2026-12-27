import 'dart:ffi';
import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;

final _windowsKernel32 = DynamicLibrary.open('kernel32.dll');
final _moveFileEx = _windowsKernel32
    .lookupFunction<
      Int32 Function(Pointer<Utf16>, Pointer<Utf16>, Uint32),
      int Function(Pointer<Utf16>, Pointer<Utf16>, int)
    >('MoveFileExW');
final _getLastError = _windowsKernel32
    .lookupFunction<Uint32 Function(), int Function()>('GetLastError');

final _chmod = DynamicLibrary.process()
    .lookupFunction<
      Int32 Function(Pointer<Utf8>, Uint32),
      int Function(Pointer<Utf8>, int)
    >('chmod');

/// Windows inherits the user's app-data ACL; POSIX stores must not inherit a
/// world-readable umask for credentials. Call only after validating the path.
void restrictOwnerAccess(String path, {bool directory = false}) {
  if (Platform.isWindows) return;
  final native = path.toNativeUtf8();
  try {
    if (_chmod(native, directory ? 0x1c0 : 0x180) != 0) {
      throw FileSystemException('Unable to protect private file', path);
    }
  } finally {
    calloc.free(native);
  }
}

/// Publish the complete file, leaving the last good copy intact on failure.
Future<void> writeTextAtomically(
  File file,
  String content, {
  bool ownerOnly = false,
  FutureOr<void> Function()? beforeReplace,
}) async {
  await writeBytesAtomically(
    file,
    utf8.encode(content),
    ownerOnly: ownerOnly,
    beforeReplace: beforeReplace,
  );
}

/// Binary counterpart used by backup restore for provider caches.
Future<void> writeBytesAtomically(
  File file,
  List<int> content, {
  bool ownerOnly = false,
  FutureOr<void> Function()? beforeReplace,
}) async {
  await file.parent.create(recursive: true);
  final staging = await file.parent.createTemp('.fluxora-write-');
  try {
    final temp = File(p.join(staging.path, 'data'));
    await temp.writeAsBytes(content, flush: true);
    if (ownerOnly) restrictOwnerAccess(temp.path);
    if (beforeReplace != null) {
      final check = beforeReplace();
      if (check is Future<void>) await check;
    }
    if (Platform.isWindows) {
      final source = temp.path.toNativeUtf16();
      final destination = file.path.toNativeUtf16();
      try {
        if (_moveFileEx(source, destination, 0x1 | 0x8) == 0) {
          final errorCode = _getLastError();
          throw FileSystemException(
            'Unable to atomically replace file',
            file.path,
            OSError('MoveFileExW failed', errorCode),
          );
        }
      } finally {
        calloc.free(source);
        calloc.free(destination);
      }
    } else {
      await temp.rename(file.path);
    }
  } finally {
    try {
      final temp = File(p.join(staging.path, 'data'));
      if (await temp.exists()) await temp.delete();
      await staging.delete();
    } on FileSystemException {
      // Cleanup cannot mask a write failure or undo a successful replacement.
    }
  }
}
