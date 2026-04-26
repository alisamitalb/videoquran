import 'dart:ui';

import 'package:flutter/material.dart';


const double _kBorderRadius = 28.0;

class GlassyContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double borderRadiusValue;
  final double blur;
  final Color? tintColor;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;


  const GlassyContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadiusValue = _kBorderRadius,
    required this.blur ,
    this.tintColor,
    this.padding = const EdgeInsets.all(0),
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final baseColor =
      blur!=0?  tintColor:isDark?
          blur==0?Colors.black.withOpacity(1.0): Colors.white.withOpacity(0.1)
            : blur==0? Colors.white.withOpacity(0.1):Colors.white.withOpacity(0.45);
    final borderRadius = BorderRadius.circular(borderRadiusValue);

    return Padding(
      padding: margin,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            width: width,
            height: height,
            padding: padding,
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: borderRadiusValue==0?null:borderRadius,
              border:borderRadiusValue==0?null:Border.all(
                color: Colors.white.withOpacity(0.15),
                width: 1.0,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
