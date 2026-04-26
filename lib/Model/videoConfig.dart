
import 'dart:ui';
import 'package:flutter/material.dart';

class VideoConfig with ChangeNotifier {
  // الخصائص الحالية

  Size _resolution = const Size(1080, 1080);
  bool _fadeEnabled;
  bool _fadeEnabledVideo = false;
  bool _fadeEnabledText = false;
  Duration _fadeDuration;
  String _outputFileName;
  final String _backgroundImagePath;
  double _zoomFactor;
  double _textPadding;
  double _biteVideo;
  bool _zoomEnabledImage = false;
  bool _zoomEnabledVideo = false;
  bool _slideAnimationEnabled = false;
  bool _blurEffectEnabled = false;
  double _blurEffectValue = 7;
  Color   _videoColor      = Colors.black.withOpacity(0.5);
  bool   _enableColorVideo = true;
  double _valueColorVideo    = 0.5;
  bool _gradientbottom=false;
  bool _gradienttop=false;
  bool _gradientbottomCenter=false;
  bool _gradienttopCenter=false;
  bool _gradientbottomwhite=false;
  bool _gradienttopwhite=false;

  VideoConfig({
    bool gradientbottom=false,
    bool gradienttop=false,
    bool gradientbottomCenter=false,
    bool gradienttopCenter=false,
    bool gradientbottomwhite=false,
    bool gradienttopwhite=false,
    bool enableColorVideo          = true,
    Color videoColor            = Colors.black,
  double  valueColorVideo        =0.5,
  double blurEffectValue = 7,
    Size resolution = const Size(1920, 1080),
    Duration fadeDuration = const Duration(seconds: 1),
    bool fadeEnabled = true,
    bool fadeEnabledVideo = true,
    bool fadeEnabledText = true,
    String outputFileName = 'quran_video',
    String backgroundImagePath = '',
    double zoomFactor = 1.1,
    double textPadding = 20.0,
    double biteVideo = 1,
    // القيم الافتراضية للخصائص الجديدة
    bool zoomEnabledImage = false,
    bool rotateEnabledImage = false,
    bool panEnabledImage = false,
    bool zoomEnabledVideo = false,
    bool colorEffectEnabled = false,
    bool slideAnimationEnabled = false,
    bool blurEffectEnabled = false,
  })  :
        _gradientbottom=gradientbottom,
        _gradienttop=gradienttop,
        _gradientbottomCenter=gradientbottomCenter,
        _gradienttopCenter=gradienttopCenter,
        _gradientbottomwhite=gradientbottomwhite,
        _gradienttopwhite=gradienttopwhite,
        _videoColor=videoColor ,
        _enableColorVideo= enableColorVideo  ,
  _valueColorVideo= valueColorVideo ,
  _blurEffectValue=blurEffectValue ,
        _resolution = resolution,
        _fadeEnabledVideo = fadeEnabledVideo,
        _fadeEnabledText = fadeEnabledText,
        _fadeEnabled = fadeEnabled,
        _fadeDuration = fadeDuration,
        _outputFileName = outputFileName,
        _backgroundImagePath = backgroundImagePath,
        _zoomFactor = zoomFactor,
        _textPadding = textPadding,
        _biteVideo = biteVideo,
        _zoomEnabledImage = zoomEnabledImage,
        _zoomEnabledVideo = zoomEnabledVideo,
        _slideAnimationEnabled = slideAnimationEnabled,
        _blurEffectEnabled = blurEffectEnabled;


  bool get gradientbottom=>_gradientbottom;
  bool get gradienttop=>_gradienttop;
  bool get gradientbottomCenter=>_gradientbottomCenter;
  bool get gradienttopCenter=>_gradienttopCenter;
  bool get gradientbottomwhite=>_gradientbottomwhite;
  bool get gradienttopwhite=>_gradienttopwhite;

  Color get videoColor => _videoColor;
  bool get enableColorVideo => _enableColorVideo;
  double get valueColorVideo => _valueColorVideo;
  bool get zoomEnabledImage => _zoomEnabledImage;

  bool get zoomEnabledVideo => _zoomEnabledVideo;

  bool get slideAnimationEnabled => _slideAnimationEnabled;
  bool get blurEffectEnabled => _blurEffectEnabled;
  double get blurEffectValue=>_blurEffectValue;

  // Setters الجديدة
  set gradientbottom(bool value) {
    _gradientbottom = value;
    notifyListeners();
  }
  set gradienttop(bool value) {
    _gradienttop = value;
    notifyListeners();
  }
  set gradientbottomCenter(bool value) {
    _gradientbottomCenter = value;
    notifyListeners();
  }
  set gradienttopCenter(bool value) {
    _gradienttopCenter = value;
    notifyListeners();
  }
  set gradientbottomwhite(bool value) {
    _gradientbottomwhite = value;
    notifyListeners();
  }
  set gradienttopwhite(bool value) {
    _gradienttopwhite = value;
    notifyListeners();
  }

  set videoColor(Color value) {
    _videoColor = value;
    notifyListeners();
  }
  set enableColorVideo(bool value) {
    _enableColorVideo = value;
    notifyListeners();
  }
  set valueColorVideo(double value) {
    _valueColorVideo = value;
    notifyListeners();
  }
  set blurEffectValue(double value) {
    _blurEffectValue = value;
    notifyListeners();
  }
  set zoomEnabledImage(bool value) {
    _zoomEnabledImage = value;
    notifyListeners();
  }

  set zoomEnabledVideo(bool value) {
    _zoomEnabledVideo = value;
    notifyListeners();
  }

  set slideAnimationEnabled(bool value) {
    _slideAnimationEnabled = value;
    notifyListeners();
  }

  set blurEffectEnabled(bool value) {
    _blurEffectEnabled = value;
    notifyListeners();
  }

  Size get resolution => _resolution;

  set resolution(Size value) {
    _resolution = value;
  } // تحديث دالة copyWith

  VideoConfig copyWith({
    Size? resolution,
    Duration? fadeDuration,
    String? outputFileName,
    String? backgroundImagePath,
    double? zoomFactor,
    double? textPadding,
    double? biteVideo,
    bool? zoomEnabledImage,
    bool? rotateEnabledImage,
    bool? panEnabledImage,
    bool? zoomEnabledVideo,
    bool? colorEffectEnabled,
    bool? slideAnimationEnabled,
    bool? blurEffectEnabled,
    double? blurEffectValue,
  }) {
    return VideoConfig(
      resolution: resolution ?? _resolution,
      fadeDuration: fadeDuration ?? _fadeDuration,
      outputFileName: outputFileName ?? _outputFileName,
      backgroundImagePath: backgroundImagePath ?? _backgroundImagePath,
      zoomFactor: zoomFactor ?? _zoomFactor,
      textPadding: textPadding ?? _textPadding,
      biteVideo: biteVideo ?? _biteVideo,
      zoomEnabledImage: zoomEnabledImage ?? _zoomEnabledImage,
      zoomEnabledVideo: zoomEnabledVideo ?? _zoomEnabledVideo,
      slideAnimationEnabled: slideAnimationEnabled ?? _slideAnimationEnabled,
      blurEffectEnabled: blurEffectEnabled ?? _blurEffectEnabled,
      blurEffectValue: blurEffectValue??_blurEffectValue
    );
  }

  bool get fadeEnabled => _fadeEnabled;

  set fadeEnabled(bool value) {
    _fadeEnabled = value;
    notifyListeners();
  }



  double get biteVideo => _biteVideo;

  set biteVideo(double value) {
    _biteVideo = value;
    notifyListeners();
  }

  double get textPadding => _textPadding;

  set textPadding(double value) {
    _textPadding = value;
    notifyListeners();
  }

  double get zoomFactor => _zoomFactor;

  set zoomFactor(double value) {
    _zoomFactor = value;
    notifyListeners();
  }

  String get outputFileName => _outputFileName;

  set outputFileName(String value) {
    _outputFileName = value;
    notifyListeners();
  }

  Duration get fadeDuration => _fadeDuration;

  set fadeDuration(Duration value) {
    _fadeDuration = value;
    notifyListeners();
  }

  bool get fadeEnabledText => _fadeEnabledText;

  set fadeEnabledText(bool value) {
    _fadeEnabledText = value;
    notifyListeners();
  }

  bool get fadeEnabledVideo => _fadeEnabledVideo;

  set fadeEnabledVideo(bool value) {
    _fadeEnabledVideo = value;
    notifyListeners();
  }
}
