import 'dart:io';
import 'dart:ui' as ui;
import 'package:fluxora/common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_svg/svg.dart';
import 'package:xml/xml.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:path/path.dart' as path;

class CommonTargetIcon extends StatefulWidget {
  final String src;
  final double size;

  const CommonTargetIcon({super.key, required this.src, required this.size});

  /// item 6 (Bettbox 1.19.3) — bumped by [clearCache] so that icons already on
  /// screen re-resolve instead of keeping the bitmap they were built with.
  ///
  /// Clearing the caches alone is not enough: the widgets holding a resolved
  /// `File` have no reason to rebuild, so the user would still be looking at the
  /// stale icon and conclude the reset did nothing.
  static final ValueNotifier<int> _cacheVersion = ValueNotifier(0);

  /// Drop every layer of the icon cache: the resized PNGs on disk, the three
  /// in-memory maps, Flutter's image cache, and the SVG cache.
  ///
  /// Everything here is re-fetchable, so this is safe by construction — the next
  /// paint simply goes back to the network. Failure is not swallowed: the caller
  /// reports it.
  static Future<void> clearCache() async {
    final tempDir = await appPath.tempPath;
    for (final name in ['icon_raw_cache', 'resized_icons']) {
      final dir = Directory(path.join(tempDir, name));
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
    _CommonTargetIconState._moduleFileCache.clear();
    _CommonTargetIconState._moduleSvgValidCache.clear();
    _CommonTargetIconState._moduleFailureCache.clear();
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clear();
    imageCache.clearLiveImages();
    svg.cache.clear();
    _cacheVersion.value++;
  }

  @override
  State<CommonTargetIcon> createState() => _CommonTargetIconState();
}

class _CommonTargetIconState extends State<CommonTargetIcon> {
  File? _file;
  String? _cachedSrc; // Cached src
  int? _cachedSize; // Cached size
  bool _didSyncCheck = false; // Guard for didChangeDependencies

  static final Map<String, File?> _moduleFileCache = {};
  static final Map<String, bool> _moduleSvgValidCache = {};
  static final Map<String, DateTime> _moduleFailureCache = {};
  static const _maxCacheEntries = 256;
  static const _failureCooldownSeconds = 10;

  String _moduleCacheKey(int cacheSize) {
    if (widget.src.isSvg) return 'svg|${widget.src}';
    return 'bmp|${widget.src}|$cacheSize';
  }

  static void _ensureCacheLimit() {
    while (_moduleFileCache.length > _maxCacheEntries) {
      _moduleFileCache.remove(_moduleFileCache.keys.first);
    }
    while (_moduleSvgValidCache.length > _maxCacheEntries) {
      _moduleSvgValidCache.remove(_moduleSvgValidCache.keys.first);
    }
    while (_moduleFailureCache.length > _maxCacheEntries) {
      _moduleFailureCache.remove(_moduleFailureCache.keys.first);
    }
  }

  static void _rememberFailure(String key) {
    _moduleFailureCache
      ..remove(key)
      ..[key] = DateTime.now();
    _ensureCacheLimit();
  }

  bool _shouldRetry(String mKey) {
    final failedAt = _moduleFailureCache[mKey];
    if (failedAt == null) return true;
    if (DateTime.now().difference(failedAt).inSeconds <
        _failureCooldownSeconds) {
      return false;
    }
    _moduleFailureCache.remove(mKey);
    return true;
  }

  void _syncCheckAndInit() {
    if (widget.src.isEmpty ||
        widget.src.getBase64 != null ||
        widget.src.startsWith('asset://')) {
      return;
    }

    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
    final cacheSize = (widget.size * devicePixelRatio).ceil();
    final key = _moduleCacheKey(cacheSize);

    final exactFile = _moduleFileCache[key];
    if (exactFile != null) {
      _cachedSrc = widget.src;
      _cachedSize = cacheSize;
      _file = exactFile;
      return;
    }

    final fallbackFile = _findCachedFileForSrc(widget.src);
    if (fallbackFile != null) {
      _cachedSrc = widget.src;
      _cachedSize = null;
      _file = fallbackFile;
    }
    _init(cacheSize);
  }

  @override
  void didUpdateWidget(covariant CommonTargetIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.src != widget.src || oldWidget.size != widget.size) {
      _file = null;
      _cachedSrc = null;
      _cachedSize = null;
      _didSyncCheck = true;
      _syncCheckAndInit();
    }
  }

  static File? _findCachedFileForSrc(String src) {
    if (src.isSvg) {
      return _moduleFileCache['svg|$src'];
    }
    for (final entry in _moduleFileCache.entries) {
      if (entry.key.startsWith('bmp|$src|') && entry.value != null) {
        return entry.value;
      }
    }
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didSyncCheck) return;
    _didSyncCheck = true;
    _syncCheckAndInit();
  }

  /// Generate resized cache path
  Future<String> _getResizedCachePath(String originalPath, int size) async {
    final hash = md5.convert(utf8.encode('${originalPath}_$size')).toString();
    final tempDir = await appPath.tempPath;
    return path.join(tempDir, 'resized_icons', '$hash.png');
  }

  /// Decode, resize and cache image to disk, preserving aspect ratio
  Future<File?> _resizeAndCacheImage(File originalFile, int targetSize) async {
    try {
      final cachePath = await _getResizedCachePath(
        originalFile.path,
        targetSize,
      );
      final cacheFile = File(cachePath);

      // Return cached file if exists
      if (await cacheFile.exists()) {
        return cacheFile;
      }

      // Read original image
      final bytes = await originalFile.readAsBytes();

      // Probe original image dimensions
      final probeCodec = await ui.instantiateImageCodec(bytes);
      ui.Image? probeImage;
      try {
        probeImage = (await probeCodec.getNextFrame()).image;
        final origWidth = probeImage.width;
        final origHeight = probeImage.height;

        // If already small enough, no need to resize and re-encode.
        if (origWidth <= targetSize && origHeight <= targetSize) {
          return originalFile;
        }

        // Calculate aspect-ratio-preserving dimensions bounded by targetSize.
        final int targetWidth;
        final int targetHeight;
        if (origWidth >= origHeight) {
          targetWidth = targetSize;
          targetHeight = (origHeight * targetSize / origWidth).round().clamp(
            1,
            targetSize,
          );
        } else {
          targetHeight = targetSize;
          targetWidth = (origWidth * targetSize / origHeight).round().clamp(
            1,
            targetSize,
          );
        }

        final codec = await ui.instantiateImageCodec(
          bytes,
          targetWidth: targetWidth,
          targetHeight: targetHeight,
        );
        try {
          final image = (await codec.getNextFrame()).image;
          try {
            // Convert to PNG bytes.
            final byteData = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (byteData == null) {
              return originalFile;
            }

            // Save to disk.
            await cacheFile.parent.create(recursive: true);
            await cacheFile.writeAsBytes(byteData.buffer.asUint8List());
            return cacheFile;
          } finally {
            image.dispose();
          }
        } finally {
          codec.dispose();
        }
      } finally {
        probeImage?.dispose();
        probeCodec.dispose();
      }
    } catch (e) {
      // Resize failed, verify original file is decodable before falling back
      try {
        final bytes = await originalFile.readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        try {
          final frame = await codec.getNextFrame();
          frame.image.dispose();
        } finally {
          codec.dispose();
        }
        return originalFile;
      } catch (_) {
        return null;
      }
    }
  }

  /// Validate and sanitize SVG file
  Future<bool> _validateSvg(File file) async {
    try {
      final content = await file.readAsString();
      final trimmed = content.trim();

      // Check if content starts with valid SVG/XML tags
      if (!trimmed.startsWith('<svg') &&
          !trimmed.startsWith('<?xml') &&
          !trimmed.startsWith('<!DOCTYPE svg')) {
        commonPrint.log('Invalid SVG: not starting with svg tag');
        return false;
      }

      // Check for HTML error pages
      if (trimmed.contains('<!DOCTYPE html>') ||
          trimmed.contains('<html>') ||
          trimmed.contains('<head>') ||
          trimmed.contains('<body>')) {
        commonPrint.log('Invalid SVG: HTML content detected');
        return false;
      }

      // Validate XML structure
      try {
        XmlDocument.parse(content);
      } catch (e) {
        commonPrint.log('Invalid SVG: XML parse error - $e');
        return false;
      }

      // Fix invalid font-weight values
      if (content.contains('font-weight:none') ||
          content.contains('font-weight: none')) {
        final fixed = content
            .replaceAll('font-weight:none', 'font-weight:normal')
            .replaceAll('font-weight: none', 'font-weight: normal');
        await file.writeAsString(fixed);
      }
      return true;
    } catch (e) {
      commonPrint.log('SVG validation failed: $e');
      return false;
    }
  }

  Future<void> _init(int cacheSize) async {
    if (widget.src.isEmpty || widget.src.startsWith('asset://')) {
      return;
    }
    if (widget.src.getBase64 != null) {
      return;
    }

    // If cached with same src and size, return directly
    if (_cachedSrc == widget.src && _cachedSize == cacheSize && _file != null) {
      return;
    }

    final mKey = _moduleCacheKey(cacheSize);

    // Check module-level cache: another instance (or a previous
    // expand/collapse) may have already loaded this URL at the same size.
    // The cached File is already display-ready — no async resize needed.
    if (_moduleFileCache.containsKey(mKey)) {
      final cachedFile = _moduleFileCache[mKey];
      if (cachedFile == null) return; // permanently invalid

      if (mounted) {
        setState(() {
          _file = cachedFile;
          _cachedSrc = widget.src;
          _cachedSize = cacheSize;
        });
      }
      return;
    }

    if (!_shouldRetry(mKey)) return;

    // Get from cache first, no network check
    final fileInfo = await DefaultCacheManager().getFileFromCache(widget.src);
    if (fileInfo != null && mounted && widget.src.isNotEmpty) {
      await _processFile(fileInfo.file, cacheSize, mKey);
      return;
    }

    // Download if cache not exists
    try {
      final file = await DefaultCacheManager().getSingleFile(widget.src);
      if (mounted && widget.src.isNotEmpty) {
        await _processFile(file, cacheSize, mKey);
      }
    } catch (e) {
      // Transient network failure: record cooldown, do not mark permanent.
      _rememberFailure(mKey);
    }
  }

  Future<void> _processFile(File file, int cacheSize, String mKey) async {
    if (widget.src.isSvg) {
      final isValid = await _validateSvg(file);
      if (!isValid) {
        await DefaultCacheManager().removeFile(widget.src);
        _moduleFileCache[mKey] = null;
        _moduleFailureCache.remove(mKey);
        _ensureCacheLimit();
        if (mounted) {
          setState(() {
            _file = null;
            _cachedSrc = null;
            _cachedSize = null;
          });
        }
        return;
      }
      _moduleFileCache[mKey] = file;
      _moduleSvgValidCache[widget.src] = true;
      _moduleFailureCache.remove(mKey);
      _ensureCacheLimit();
      if (mounted) {
        setState(() {
          _file = file;
          _cachedSrc = widget.src;
          _cachedSize = cacheSize;
        });
      }
      return;
    }

    final displayFile = (await _resizeAndCacheImage(file, cacheSize)) ?? file;
    _moduleFileCache[mKey] = displayFile;
    _moduleFailureCache.remove(mKey);
    _ensureCacheLimit();
    if (mounted) {
      setState(() {
        _file = displayFile;
        _cachedSrc = widget.src;
        _cachedSize = cacheSize;
      });
    }
  }

  Widget _defaultIcon() {
    return Icon(IconsExt.target, size: widget.size);
  }

  Widget _buildIcon() {
    if (widget.src.isEmpty) {
      return _defaultIcon();
    }
    if (widget.src.startsWith('asset://')) {
      final asset = widget.src.substring('asset://'.length);
      final isSvg = asset.toLowerCase().endsWith('.svg');
      return isSvg
          ? SvgPicture.asset(
              asset,
              width: widget.size,
              height: widget.size,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _defaultIcon(),
            )
          : Image.asset(
              asset,
              width: widget.size,
              height: widget.size,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _defaultIcon(),
            );
    }
    final base64 = widget.src.getBase64;
    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
    final cacheSize = (widget.size * devicePixelRatio).ceil();

    if (base64 != null) {
      if (widget.src.isSvg) {
        return SvgPicture.memory(
          base64,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _defaultIcon(),
        );
      }
      return Image.memory(
        base64,
        gaplessPlayback: true,
        fit: BoxFit.contain,
        errorBuilder: (_, error, _) {
          return _defaultIcon();
        },
      );
    }
    if (_file != null) {
      if (widget.src.isSvg) {
        final mKey = _moduleCacheKey(cacheSize);
        if (_moduleSvgValidCache[widget.src] == true) {
          try {
            return SvgPicture.file(
              _file!,
              width: widget.size,
              height: widget.size,
              fit: BoxFit.contain,
              placeholderBuilder: (_) => _defaultIcon(),
            );
          } catch (e) {
            commonPrint.log('Failed to load SVG: $e');
            _moduleFileCache.remove(mKey);
            _moduleSvgValidCache.remove(widget.src);
            _moduleFailureCache.remove(mKey);
            return _defaultIcon();
          }
        }
        return FutureBuilder<bool>(
          future: _validateSvg(_file!),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _defaultIcon();
            }
            if (snapshot.hasError || snapshot.data == false) {
              commonPrint.log(
                'SVG validation failed in build: ${snapshot.error}',
              );
              DefaultCacheManager().removeFile(widget.src);
              _moduleFileCache.remove(_moduleCacheKey(cacheSize));
              _moduleSvgValidCache.remove(widget.src);
              _file = null;
              _cachedSrc = null;
              _cachedSize = null;
              return _defaultIcon();
            }
            _moduleSvgValidCache[widget.src] = true;
            try {
              return SvgPicture.file(
                _file!,
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
                placeholderBuilder: (_) => _defaultIcon(),
              );
            } catch (e) {
              commonPrint.log('Failed to load SVG: $e');
              DefaultCacheManager().removeFile(widget.src);
              _moduleFileCache.remove(_moduleCacheKey(cacheSize));
              _moduleSvgValidCache.remove(widget.src);
              _file = null;
              _cachedSrc = null;
              _cachedSize = null;
              return _defaultIcon();
            }
          },
        );
      }
      final mKey = _moduleCacheKey(cacheSize);
      return Image.file(
        _file!,
        gaplessPlayback: true,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) {
          _moduleFileCache.remove(mKey);
          _moduleFailureCache.remove(mKey);
          return _defaultIcon();
        },
      );
    }
    return _defaultIcon();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: ValueListenableBuilder<int>(
        valueListenable: CommonTargetIcon._cacheVersion,
        builder: (_, cacheVersion, child) {
          return AnimatedSwitcher(
            duration: FluxoraMotion.ofContext(context).base,
            child: KeyedSubtree(
              // The cache version is part of the key so that clearing the cache
              // rebuilds the subtree and re-resolves the icon, rather than
              // leaving the previous bitmap in place.
              key: ValueKey<String>(
                '${widget.src}_${_file?.path}_$cacheVersion',
              ),
              child: child!,
            ),
          );
        },
        child: _buildIcon(),
      ),
    );
  }
}
