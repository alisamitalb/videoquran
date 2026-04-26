import 'dart:ui'; // Required for ImageFilter
import 'package:flutter/material.dart';

class Glassmorphism extends StatelessWidget {
  final double blur;
  final double opacity;
  final double radius;
  final Widget child;
  final Color? color; // Optional: Override the default glass color tint
  final BoxBorder? border; // Optional: Override the default border
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;

  const Glassmorphism({
    Key? key,
    required this.blur,
    required this.opacity,
    required this.radius,
    required this.child,
    this.color,
    this.border,
    this.padding,
    this.constraints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Default glass color - light semi-transparent white/grey often works well
    // You might want to adjust this based on your app's theme (light/dark)
    final glassColor = color ?? Colors.white.withOpacity(opacity);

    // Default border - subtle white or theme-based outline
    final glassBorder = border ?? Border.all(
      color: Colors.white.withOpacity(0.2), // Subtle border enhances the effect
      width: 1,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding, // Apply padding inside the glass effect
          constraints: constraints, // Apply constraints inside the glass effect
          decoration: BoxDecoration(
            color: glassColor,
            borderRadius: BorderRadius.circular(radius), // Needed for the border shape
            border: glassBorder,
          ),
          child: child, // Your original content goes here
        ),
      ),
    );
  }
}