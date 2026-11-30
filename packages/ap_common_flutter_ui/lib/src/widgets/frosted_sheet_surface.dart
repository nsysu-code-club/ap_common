import 'package:ap_common_flutter_ui/src/scaffold/ap_app_shell.dart';
import 'package:ap_common_flutter_ui/src/widgets/liquid_glass_surface.dart';
import 'package:flutter/material.dart';

class FrostedSheetSurface extends StatelessWidget {
  const FrostedSheetSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const BorderRadius radius = BorderRadius.vertical(
      top: Radius.circular(24),
    );
    if (ApAppShell.usesLiquidGlass(context)) {
      return LiquidGlassSurface(
        borderRadius: radius,
        showShadow: false,
        child: Material(type: MaterialType.transparency, child: child),
      );
    }

    return Material(
      color: Theme.of(context).colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: radius),
      child: child,
    );
  }
}
