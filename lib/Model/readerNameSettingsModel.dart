
import 'package:flutter/material.dart';

class ReaderNameSettingsModel with ChangeNotifier {
  String _fontFamily = 'uth';
  double _fontSize = 40;
  bool _centerReader = true;
  Color _textColor = Colors.white;
  Color _backColor = Colors.black;
  Color _shadowColor = Colors.grey;
  Offset _position = Offset.zero;
  bool _addReaderShadow=true;
  Offset _shadowOffset = const Offset(2, 2);
  double _shadowBlur = 1.0;
  double _shadowOpacity = 0.5;
  String _interpretation = '';
  String _readerName = '';
  bool _nameSurah = false;
  bool _nameReader = false;
  bool _numAyahts = false;



// Getters
  bool get numAyahts => _numAyahts;

  bool get nameSurah => _nameSurah;
  bool get nameReader => _nameReader;

  bool get centerReader => _centerReader;
  bool get addReaderShadow => _addReaderShadow;
  String get fontFamily => _fontFamily;
  double get fontSize => _fontSize;
  Color get textColor => _textColor;
  Color get backColor => _backColor;
  Color get shadowColor => _shadowColor;
  Offset get position => _position;
  Offset get shadowOffset => _shadowOffset;
  double get shadowBlur => _shadowBlur;
  double get shadowOpacity => _shadowOpacity;
  String get interpretation => _interpretation;
  String get readerName => _readerName;

  // Setters
  set numAyahts(bool value) {
    _numAyahts = value;
    notifyListeners();
  }
  set nameSurah(bool value) {
    _nameSurah = value;
    notifyListeners();
  }
  set nameReader(bool value) {
    _nameReader = value;
    notifyListeners();
  }
  set centerReader(bool value) {
    _centerReader = value;
    notifyListeners();
  }
  set addReaderShadow(bool value) {
    _addReaderShadow = value;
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

  set readerName(String value) {
    _readerName = value;
    notifyListeners();
  }
}
