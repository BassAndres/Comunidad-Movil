import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Contenedor con efecto glassmorphism: desenfoca lo que hay detrás y
/// añade un relleno translúcido con un borde sutil.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? fill;
  final Color? stroke;

  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 18,
    this.radius = 24,
    this.padding = const EdgeInsets.all(16),
    this.fill,
    this.stroke,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: fill ?? AppColors.glassFill,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: stroke ?? AppColors.glassStroke, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}
