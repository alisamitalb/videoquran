import 'dart:ui';
import '/Model/proEdit/effects.dart';
import '/Model/proEdit/properties.dart';

enum TypeLayer { video, text, image, audio, shape, group ,ayah}

// New enum for blending modes, inspired by professional software.
enum LayerBlendMode {
  normal,
  multiply,
  screen,
  overlay,
  darken,
  lighten,
  colorDodge,
  colorBurn,
  hardLight,
  softLight,
}

// A class to represent a keyframe for animation
class Keyframe {
  final Duration time;
  final dynamic value; // The value of the property at this time
  Keyframe({required this.time, required this.value});

  Keyframe copy() => Keyframe(
    time: Duration(milliseconds: time.inMilliseconds),
    value: value, // ⚠️ لو كان object معقد سو نسخة عميقة له أيضاً
  );
}

// A class representing a layer in a professional editing application.
class Layer {
  final String id;
  int orderIndex; // جديد: يحدد ترتيب اللير في القائمة

  String name;
  Duration start;
  Duration end;
  Duration duration;
  TypeLayer type;
  List<Layer> layers = []; // لو كان Group يحتوي ليرات
  Properties properties;
  Effects effects;

  var content;
  Color colortimeline;

  // Transform properties
  double positionX;
  double positionY;
  double positionZ; // New: Z-axis position for 3D
  double rotation;
  double rotationX; // New: X-axis rotation for 3D
  double rotationY; // New: Y-axis rotation for 3D
  double scaleX;
  double scaleY;
  double skewX;
  double skewY;
  Offset anchorPoint;
  bool is3D; // New: Flag to enable 3D transforms

  // Animation keyframes
  Map<String, List<Keyframe>> keyframes = {};

  // Visual properties
 double height;
 double width;
  double volume = 1.0;
  double opacity;
  bool isFlippedHorizontally;
  bool isFlippedVertically;
  bool isLocked;
  bool isVisible;
  LayerBlendMode blendMode;
  String? parentLayerId;
  List<Offset> mask; // New: List of points for a polygon mask
  bool hasMotionBlur; // New: Flag for motion blur


  Layer({
    required this.id,
    required this.name,
    required this.duration,
    required this.start,
    required this.colortimeline,
    required this.content,
    required this.type,
    required this.end,
    this.orderIndex = 0,

    // Optional properties with default values

    this.positionX = 0.0,
    this.positionY = 0.0,
    this.positionZ = 0.0,
    this.rotation = 0.0,
    this.rotationX = 0.0,
    this.rotationY = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.skewX = 0.0,
    this.skewY = 0.0,
    this.anchorPoint = Offset.zero,
    this.is3D = false,
    this.isVisible = true,


    this.height=200,
    this.width=200,
    this.layers = const [],
    this.volume = 1.0,
    this.opacity = 1.0,
    this.isFlippedHorizontally = false,
    this.isFlippedVertically = false,
    this.isLocked = false,
    this.blendMode = LayerBlendMode.normal,
    this.parentLayerId,
    this.mask = const [],
    this.hasMotionBlur = false,
    Properties? properties,
    Effects? effects,
  })  : properties = properties ?? Properties(),
        effects = effects ?? Effects();

  /// دالة لعمل نسخة جديدة من Layer (نسخ عميق)
  Layer copy() {
    return Layer(
      id: id,
      name: name,
      duration: Duration(milliseconds: duration.inMilliseconds),
      start: Duration(milliseconds: start.inMilliseconds),
      end: Duration(milliseconds: end.inMilliseconds),
      colortimeline: colortimeline,
      content: content, // ⚠️ لو object معقد سو نسخة يدوية
      type: type,
      orderIndex: orderIndex,
      positionX: positionX,
      positionY: positionY,
      positionZ: positionZ,
      rotation: rotation,
      rotationX: rotationX,
      rotationY: rotationY,
      scaleX: scaleX,
      scaleY: scaleY,
      skewX: skewX,
      skewY: skewY,
      anchorPoint: anchorPoint,
      is3D: is3D,
      isVisible: isVisible,
      opacity: opacity,
      height:height,
      width:width,
      volume: volume,
      isFlippedHorizontally: isFlippedHorizontally,
      isFlippedVertically: isFlippedVertically,
      isLocked: isLocked,
      blendMode: blendMode,
      parentLayerId: parentLayerId,
      mask: List<Offset>.from(mask),
      hasMotionBlur: hasMotionBlur,
      properties: properties,
      effects: effects
    )
      ..layers = layers.map((l) => l.copy()).toList() // نسخ عميق لليرات داخل الـ group
      ..keyframes =
      keyframes.map((k, v) => MapEntry(k, v.map((kf) => kf.copy()).toList()));

  }
}
