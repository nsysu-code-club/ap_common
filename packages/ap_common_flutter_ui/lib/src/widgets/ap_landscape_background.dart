import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Theme-derived fill for a landscape layer.
enum ApLandscapeTone { far, near, shore, water, surface }

/// A silhouette inside a rectangle normalized to the illustration area.
///
/// Supply ridge points from left to right with coordinates between 0 and 1.
/// The painter closes the silhouette along the bottom edge of [bounds].
@immutable
class ApLandscapeLayer {
  const ApLandscapeLayer({
    required this.bounds,
    required this.ridge,
    required this.tone,
    this.smooth = false,
    this.tint,
  });

  final Rect bounds;
  final List<Offset> ridge;
  final ApLandscapeTone tone;
  final bool smooth;

  /// Optional fill blended over the page surface according to its alpha.
  final Color? tint;
}

/// Decorative themed scene. Layers are painted from back to front.
class ApLandscapeBackground extends StatelessWidget {
  const ApLandscapeBackground({
    super.key,
    required this.layers,
    this.showStars = false,
    this.darkSkyTint = Colors.transparent,
    this.landscapeHeightScale = 1,
  });

  final List<ApLandscapeLayer> layers;
  final bool showStars;

  /// Overlay applied to the sky gradient in dark mode.
  final Color darkSkyTint;

  /// Vertical scale for landscape viewports at least 500 logical pixels tall.
  final double landscapeHeightScale;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (MediaQuery.highContrastOf(context)) {
      return const SizedBox.shrink();
    }
    final bool compactHeight = MediaQuery.sizeOf(context).height < 500;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color surface = theme.scaffoldBackgroundColor;
    final Color sky = Color.lerp(surface, theme.colorScheme.primary, .14)!;
    return CustomPaint(
      painter: _LandscapePainter(
        layers: layers,
        scheme: theme.colorScheme,
        surface: surface,
        skyTop: isDark ? Color.alphaBlend(darkSkyTint, surface) : surface,
        sky: isDark ? Color.alphaBlend(darkSkyTint, sky) : sky,
        maxHeight: compactHeight ? 220 : 300,
        heightScale: !compactHeight &&
                MediaQuery.orientationOf(context) == Orientation.landscape
            ? landscapeHeightScale
            : 1,
        showStars: showStars && isDark,
      ),
    );
  }
}

class _LandscapePainter extends CustomPainter {
  const _LandscapePainter({
    required this.layers,
    required this.scheme,
    required this.surface,
    required this.skyTop,
    required this.sky,
    required this.maxHeight,
    required this.heightScale,
    required this.showStars,
  });

  final List<ApLandscapeLayer> layers;
  final ColorScheme scheme;
  final Color surface;
  final Color skyTop;
  final Color sky;
  final double maxHeight;
  final double heightScale;
  final bool showStars;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final double height =
        (size.width * .72).clamp(200.0, maxHeight) * heightScale;
    final Rect scene = Rect.fromLTWH(0, 0, size.width, height);
    const LinearGradient fade = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Colors.white, Colors.white, Colors.transparent],
      stops: <double>[0, .62, 1],
    );

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.saveLayer(scene, Paint());
    canvas.drawRect(
      scene,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            skyTop,
            sky,
            surface,
          ],
          stops: const <double>[0, .37, 1],
        ).createShader(scene),
    );
    if (showStars) {
      const List<Offset> stars = <Offset>[
        Offset(.12, .08),
        Offset(.28, .17),
        Offset(.39, .06),
        Offset(.54, .10),
        Offset(.65, .03),
      ];
      final Paint starPaint = Paint()
        ..color = scheme.onSurface.withValues(alpha: .42);
      for (final Offset star in stars) {
        canvas.drawCircle(
          Offset(star.dx * scene.width, star.dy * scene.height),
          1.1,
          starPaint,
        );
      }
    }
    for (final ApLandscapeLayer layer in layers) {
      if (layer.ridge.isEmpty) continue;
      final Rect bounds = Rect.fromLTWH(
        layer.bounds.left * scene.width,
        layer.bounds.top * scene.height,
        layer.bounds.width * scene.width,
        layer.bounds.height * scene.height,
      );
      final Path silhouette = Path()..moveTo(bounds.left, bounds.bottom);
      final List<Offset> points = <Offset>[
        for (final Offset point in layer.ridge)
          Offset(
            bounds.left + point.dx * bounds.width,
            bounds.top + point.dy * bounds.height,
          ),
      ];
      silhouette.lineTo(points.first.dx, points.first.dy);
      if (layer.smooth) {
        for (int i = 1; i < points.length - 1; i++) {
          final Offset control = points[i];
          final Offset end = (control + points[i + 1]) / 2;
          silhouette.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
        }
        silhouette.lineTo(points.last.dx, points.last.dy);
      } else {
        for (final Offset point in points.skip(1)) {
          silhouette.lineTo(point.dx, point.dy);
        }
      }
      silhouette
        ..lineTo(bounds.right, bounds.bottom)
        ..close();
      final Color fill = switch (layer.tint) {
        final Color tint => Color.alphaBlend(tint, surface),
        null => switch (layer.tone) {
            ApLandscapeTone.far => Color.lerp(surface, scheme.primary, .20)!,
            ApLandscapeTone.near => Color.lerp(surface, scheme.primary, .32)!,
            ApLandscapeTone.shore =>
              Color.lerp(surface, scheme.tertiaryContainer, .38)!,
            ApLandscapeTone.surface => surface,
            ApLandscapeTone.water =>
              Color.lerp(surface, scheme.secondaryContainer, .68)!,
          },
      };
      canvas.drawPath(silhouette, Paint()..color = fill);
    }
    canvas.drawRect(
      scene,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = fade.createShader(scene),
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LandscapePainter oldDelegate) =>
      !listEquals(layers, oldDelegate.layers) ||
      scheme != oldDelegate.scheme ||
      surface != oldDelegate.surface ||
      skyTop != oldDelegate.skyTop ||
      sky != oldDelegate.sky ||
      maxHeight != oldDelegate.maxHeight ||
      heightScale != oldDelegate.heightScale ||
      showStars != oldDelegate.showStars;
}
