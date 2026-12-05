import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:fluxora/common/tokens/tokens.dart';
import 'package:fluxora/services/background_image_store.dart';

/// The filter only samples this static image, never text or scrolling content.
class PageBackgroundImage extends StatefulWidget {
  const PageBackgroundImage({super.key, required this.material});
  final FluxoraMaterial material;

  static ImageProvider provider(File file) => ResizeImage(
    FileImage(file),
    width: BackgroundImageStore.maxDimension,
    height: BackgroundImageStore.maxDimension,
    policy: ResizeImagePolicy.fit,
  );

  @override
  State<PageBackgroundImage> createState() => _PageBackgroundImageState();
}

class _PageBackgroundImageState extends State<PageBackgroundImage> {
  late Future<File> _file;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      _file = BackgroundImageStore().file(widget.material.backgroundImage);

  @override
  void didUpdateWidget(PageBackgroundImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.material.backgroundImage != widget.material.backgroundImage) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final material = widget.material;
    final sigma = material.style == FluxoraSurfaceStyle.reduced
        ? 0.0
        : material.imageBlur * 24;
    return FutureBuilder<File>(
      future: _file,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            !snapshot.hasData) {
          return const SizedBox.expand();
        }
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ImageFiltered(
                enabled: sigma > 0,
                imageFilter: ui.ImageFilter.blur(
                  sigmaX: sigma,
                  sigmaY: sigma,
                  tileMode: TileMode.clamp,
                ),
                child: Image(
                  image: PageBackgroundImage.provider(snapshot.data!),
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.low,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => ColoredBox(color: scheme.surface),
                ),
              ),
              ColoredBox(
                color: scheme.surface.withValues(alpha: material.imageShade),
              ),
              // Protect bare toolbar labels while keeping the centre visible.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      scheme.surface.withValues(alpha: .62),
                      scheme.surface.withValues(alpha: .08),
                      scheme.surface.withValues(alpha: .22),
                    ],
                    stops: const [0, .25, 1],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
