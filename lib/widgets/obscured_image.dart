// lib/widgets/obscured_image.dart

import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Image réseau avec flou (sigma) et noir et blanc optionnels.
class ObscuredImage extends StatelessWidget {
  final String url;
  final double sigma;
  final bool grayscale;

  const ObscuredImage({
    super.key,
    required this.url,
    required this.sigma,
    required this.grayscale,
  });

  // Luminance : R, V, B pondérés identiquement sur les 3 canaux de sortie.
  static const List<double> _grayMatrix = [
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  @override
  Widget build(BuildContext context) {
    final image = Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) =>
          const Center(child: Icon(Icons.broken_image, size: 48)),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 1,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: sigma),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          child: image,
          builder: (context, s, child) {
            Widget w = child!;
            if (s > 0.1) {
              w = ImageFiltered(
                imageFilter: ui.ImageFilter.blur(
                  sigmaX: s,
                  sigmaY: s,
                  tileMode: TileMode.decal,
                ),
                child: w,
              );
            }
            if (grayscale) {
              w = ColorFiltered(
                colorFilter: const ColorFilter.matrix(_grayMatrix),
                child: w,
              );
            }
            return w;
          },
        ),
      ),
    );
  }
}
