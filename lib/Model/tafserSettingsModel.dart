
import 'package:flutter/material.dart';

class TafserSettingsModel with ChangeNotifier {
  String _fontFamily = 'uth';
  double _fontSize = 40;
  bool _centerTafser = true;
  Color _textColor = Colors.white;
  Color _backColor = Colors.black;
  Color _shadowColor = Colors.grey;
  Offset _position = Offset.zero;
  bool _addTafserShadow = false;
  Offset _shadowOffset = const Offset(2, 2);
  double _shadowBlur = 1.0;
  double _shadowOpacity = 0.5;
  String _interpretation = '';
  bool _nameTafser=false;



 // Getters
  bool get nameTafser => _nameTafser;
  String get fontFamily => _fontFamily;
  bool get centerTafser => _centerTafser;
  double get fontSize => _fontSize;
  Color get textColor => _textColor;
  Color get backColor => _backColor;
  Color get shadowColor => _shadowColor;
  Offset get position => _position;
  bool get addTafserShadow => _addTafserShadow;
  Offset get shadowOffset => _shadowOffset;
  double get shadowBlur => _shadowBlur;
  double get shadowOpacity => _shadowOpacity;
  String get interpretation => _interpretation;

  // Setters
  set nameTafser(bool value) {
    _nameTafser = value;
  }
  set centerTafser(bool value) {
    _centerTafser = value;
    notifyListeners();
  }

  set addTafserShadow(bool value) {
    _addTafserShadow = value;
    notifyListeners();
  }

  set fontFamily(String value) {
    _fontFamily = value;
    notifyListeners();
  }

  set fontSize(double value) {
    _fontSize = value;
    notifyListeners();
  }

  set textColor(Color value) {
    _textColor = value;
    notifyListeners();
  }
  set backColor(Color value) {
    _backColor = value;
    notifyListeners();
  }

  set shadowColor(Color value) {
    _shadowColor = value;
    notifyListeners();
  }

  set position(Offset value) {
    _position = value;
    notifyListeners();
  }

  set shadowOffset(Offset value) {
    _shadowOffset = value;
    notifyListeners();
  }

  set shadowBlur(double value) {
    _shadowBlur = value;
    notifyListeners();
  }

  set shadowOpacity(double value) {
    _shadowOpacity = value;
    notifyListeners();
  }

  set interpretation(String value) {
    _interpretation = value;
    notifyListeners();
  }


}
