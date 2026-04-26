import 'dart:ui';

import 'package:flutter/material.dart';

class BlurEffects {
  double blurRadius = 0;
  double spread = 10;

  BlurEffects({this.blurRadius = 0, this.spread = 10});
}

class Glow {
  double thickness = 0;
  Color color = Colors.orange ;

  Glow({this.thickness = 0, this.color = Colors.orange});
}

class Effects {
  BlurEffects blurEffects;
  Glow glow;

  Effects({BlurEffects? blur, Glow? glow})
      : blurEffects = blur ?? BlurEffects(),
        glow = glow ?? Glow();
}
