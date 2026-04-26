import 'package:flutter/material.dart';

class TextSettingsModel with ChangeNotifier {
  bool _addTafser = false;
  bool _addTitle = false;
  String _fontFamily = 'madaniquran';
  bool _centerText = true;
  double _fontSize = 90;
  Color _textColor = Colors.white;
  Color _backColor = Colors.black;
  Color _shadowColor = Colors.grey;
  Offset _position = Offset.zero;
  Offset _shadowOffset = const Offset(2, 2);
  double _shadowBlur = 1.0;
  double _shadowOpacity = 0.5;
  bool _addTextShadow = false;
  bool _addTextStroke = false;
  Color _colorStroke = Colors.white;
  double _strokeBlur = 0.0;
  double _strokeOpacity = 1.0;

  String _backgroundImagePath = '';
  String _backgroundVideoPath = '';
  String _backgroundAudioPath = '';
  bool _addNumAyah = false;
  bool _addQus = false;
  double _sizeNumAyah = 85;
  String _fontNumAyah = 'elgreep';
  Color _colorNumAyah = Colors.white;
  String _fontQus = "elgreep";
  String _qusEnd = ")";
  String _qusStart = "(";

  bool _enableColorFilter = true;
  bool _enableBlur = false;
  bool _enableBlendMode = false;
  BlendMode _imageBlendMode = BlendMode.darken;
  bool _enableGlow = false;
  bool _enableAntiAlias = false;

  Color _imageColor = Colors.black.withOpacity(0.5);
  BlendMode _imageBlendModeColor = BlendMode.darken;
  double _blurSigmaX = 5.0;
  double _blurSigmaY = 5.0;
  FilterQuality _imageFilterQuality = FilterQuality.high;
  BlurStyle _glowStyle = BlurStyle.normal;
  double _glowIntensity = 10.0;

  // **Getters
  bool get addTextStroke => _addTextStroke;
  Color get colorStroke => _colorStroke;
  double get strokeBlur => _strokeBlur;
  double get strokeOpacity => _strokeOpacity;
  String get fontQus => _fontQus;
  String get qusEnd => _qusEnd;
  String get qusStart => _qusStart;
  bool get addNumAyah => _addNumAyah;
  bool get addQus => _addQus;
  double get sizeNumAyah => _sizeNumAyah;
  String get fontNumAyah => _fontNumAyah;
  Color get colorNumAyah => _colorNumAyah;

  bool get addTafser => _addTafser;
  bool get addTitle => _addTitle;
  String get fontFamily => _fontFamily;
  bool get centerText => _centerText;
  bool get addTextShadow => _addTextShadow;
  double get fontSize => _fontSize;
  Color get textColor => _textColor;
  Color get backColor => _backColor;
  Color get shadowColor => _shadowColor;
  Offset get position => _position;
  Offset get shadowOffset => _shadowOffset;
  double get shadowBlur => _shadowBlur;
  double get shadowOpacity => _shadowOpacity;
  String get backgroundImagePath => _backgroundImagePath;
  String get backgroundVideoPath => _backgroundVideoPath;

  // **Getters للتأثيرات**

  bool get enableColorFilter => _enableColorFilter;
  bool get enableBlur => _enableBlur;
  bool get enableBlendMode => _enableBlendMode;
  bool get enableGlow => _enableGlow;
  bool get enableAntiAlias => _enableAntiAlias;
  Color get imageColor => _imageColor;
  BlendMode get imageBlendMode => _imageBlendMode;
  BlendMode get imageBlendModeColor => _imageBlendModeColor;
  double get blurSigmaX => _blurSigmaX;
  double get blurSigmaY => _blurSigmaY;
  FilterQuality get imageFilterQuality => _imageFilterQuality;
  BlurStyle get glowStyle => _glowStyle;
  double get glowIntensity => _glowIntensity;
  String get backgroundAudioPath => _backgroundAudioPath;

  // **Copy Method**
  TextSettingsModel copy() {
    return TextSettingsModel()
      ..addTitle = addTitle
      .._addTafser = _addTafser
      .._qusStart = _qusStart
      .._qusEnd = _qusEnd
      .._addNumAyah = _addNumAyah
      .._addQus = _addQus
      .._sizeNumAyah = _sizeNumAyah
      .._fontNumAyah = _fontNumAyah
      .._colorNumAyah = _colorNumAyah
      .._fontFamily = _fontFamily
      .._centerText = _centerText
      .._addTextShadow = _addTextShadow
      .._fontSize = _fontSize
      .._textColor = _textColor
      .._backColor = _backColor
      .._shadowColor = _shadowColor
      .._position = _position
      .._shadowOffset = _shadowOffset
      .._shadowBlur = _shadowBlur
      .._shadowOpacity = _shadowOpacity
      .._addTextStroke = _addTextStroke
      .._colorStroke = _colorStroke
      .._strokeOpacity = _strokeOpacity
      .._strokeBlur = _strokeBlur
      .._backgroundImagePath = _backgroundImagePath
      .._backgroundVideoPath = _backgroundVideoPath
      .._enableColorFilter = _enableColorFilter
      .._enableBlur = _enableBlur
      .._enableBlendMode = _enableBlendMode
      .._imageBlendMode = _imageBlendMode
      .._imageBlendModeColor = _imageBlendModeColor
      .._enableGlow = _enableGlow
      .._enableAntiAlias = _enableAntiAlias
      .._imageColor = _imageColor
      .._imageBlendMode = _imageBlendMode
      .._blurSigmaX = _blurSigmaX
      .._blurSigmaY = _blurSigmaY
      .._imageFilterQuality = _imageFilterQuality
      .._glowStyle = _glowStyle
      .._glowIntensity = _glowIntensity;
  }

  // **Setters**
  set addTextStroke(bool value) {
    _addTextStroke = value;
    notifyListeners();
  }

  set colorStroke(Color value) {
    _colorStroke = value;
    notifyListeners();
  }

  set strokeBlur(double value) {
    _strokeBlur = value;
    notifyListeners();
  }

  set strokeOpacity(double value) {
    _strokeOpacity = value;
    notifyListeners();
  }

  set fontQus(String value) {
    _fontQus = value;
    notifyListeners();
  }

  set qusEnd(String value) {
    _qusEnd = value;
    notifyListeners();
  }

  set qusStart(String value) {
    _qusStart = value;
    notifyListeners();
  }

  set addNumAyah(bool value) {
    _addNumAyah = value;
    notifyListeners();
  }

  set addQus(bool value) {
    _addQus = value;
    notifyListeners();
  }

  set sizeNumAyah(double value) {
    _sizeNumAyah = value;
    notifyListeners();
  }

  set fontNumAyah(String value) {
    _fontNumAyah = value;
    notifyListeners();
  }

  set colorNumAyah(Color value) {
    _colorNumAyah = value;
    notifyListeners();
  }

  set backgroundAudioPath(String value) {
    _backgroundAudioPath = value;
    notifyListeners();
  }

  set imageBlendModeColor(BlendMode value) {
    _imageBlendModeColor = value;
    notifyListeners();
  }

  set addTafser(bool value) {
    _addTafser = value;
    notifyListeners();
  }

  set addTitle(bool value) {
    _addTitle = value;
    notifyListeners();
  }

  set fontFamily(String value) {
    _fontFamily = value;
    notifyListeners();
  }

  set centerText(bool value) {
    _centerText = value;
    notifyListeners();
  }

  set addTextShadow(bool value) {
    _addTextShadow = value;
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

  set backgroundImagePath(String value) {
    _backgroundImagePath = value;
    notifyListeners();
  }

  set backgroundVideoPath(String value) {
    _backgroundVideoPath = value;
    notifyListeners();
  }

  // **Setters للتأثيرات**
  set enableColorFilter(bool value) {
    _enableColorFilter = value;
    notifyListeners();
  }

  set enableBlur(bool value) {
    _enableBlur = value;
    notifyListeners();
  }

  set enableBlendMode(bool value) {
    _enableBlendMode = value;
    notifyListeners();
  }

  set enableGlow(bool value) {
    _enableGlow = value;
    notifyListeners();
  }

  set enableAntiAlias(bool value) {
    _enableAntiAlias = value;
    notifyListeners();
  }

  set imageColor(Color value) {
    _imageColor = value;
    notifyListeners();
  }

  set imageBlendMode(BlendMode value) {
    _imageBlendMode = value;
    notifyListeners();
  }

  set blurSigmaX(double value) {
    _blurSigmaX = value;
    notifyListeners();
  }

  set blurSigmaY(double value) {
    _blurSigmaY = value;
    notifyListeners();
  }

  set imageFilterQuality(FilterQuality value) {
    _imageFilterQuality = value;
    notifyListeners();
  }

  set glowStyle(BlurStyle value) {
    _glowStyle = value;
    notifyListeners();
  }

  set glowIntensity(double value) {
    _glowIntensity = value;
    notifyListeners();
  }
}
