import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fluxora/common/atomic_file.dart';
import 'package:fluxora/common/backup_transaction.dart';
import 'package:fluxora/common/path.dart';
import 'package:fluxora/models/config.dart';

/// One static, bounded image. User photos never become bundled app assets.
class BackgroundImageStore {
  static const maxInputBytes = 20 * 1024 * 1024;
  static const maxDimension = 2048;

  Future<File> file(String name) async {
    if (ThemeProps.readBackgroundImage(name) == null) {
      throw const FormatException('Invalid background filename');
    }
    return File(
      await backupTargetPath(await appPath.homeDirPath, 'backgrounds/$name'),
    );
  }

  Future<String> importFile(File source) async {
    if (await source.length() > maxInputBytes) {
      throw const FormatException('Background image exceeds 20 MiB');
    }
    return importBytes(await source.readAsBytes());
  }

  Future<String> importBytes(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxInputBytes) {
      throw const FormatException('Invalid background image size');
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    ui.Image? image;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      if (descriptor.width * descriptor.height > 80000000) {
        throw const FormatException(
          'Background image dimensions are too large',
        );
      }
      final ratio = math.min(
        1.0,
        maxDimension / math.max(descriptor.width, descriptor.height),
      );
      codec = await descriptor.instantiateCodec(
        targetWidth: math.max(1, (descriptor.width * ratio).round()),
        targetHeight: math.max(1, (descriptor.height * ratio).round()),
      );
      image = (await codec.getNextFrame()).image;
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) throw const FormatException('Cannot decode image');
      final name = 'background-${DateTime.now().microsecondsSinceEpoch}.png';
      await writeBytesAtomically(await file(name), png.buffer.asUint8List());
      return name;
    } finally {
      image?.dispose();
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  }

  Future<void> remove(String? name) async {
    if (name == null) return;
    final target = await file(name);
    if (await target.exists()) await target.delete();
  }
}
