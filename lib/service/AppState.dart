
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:videoquran/Model/SurahModel.dart';
import 'package:videoquran/Model/proEdit/layer.dart';
import 'package:videoquran/Model/proEdit/properties.dart';
import 'package:videoquran/Model/readerNameSettingsModel.dart';
import 'package:videoquran/Model/tafserSettingsModel.dart';
import 'package:videoquran/Model/textSettingsModel.dart';
import 'package:videoquran/Model/videoConfig.dart';
import 'package:videoquran/service/services.dart';
import 'package:video_player/video_player.dart';
import '../Model/proEdit/effects.dart';
import '../Model/proEdit/marker.dart';
import 'apis.dart';
import 'package:uuid/uuid.dart';

enum ModeTools  {play,add,select,selected, menu
  ,effects,transform,properties,blendMode, transmation,keyframes,timelineIn }


class AppState extends ChangeNotifier {
// اللون الافتراضي
  Color _pryme = Colors.blue;

  Color get pryme => _pryme;

  AppState() {
    _loadColorFromPrefs(); // تحميل اللون عند تشغيل التطبيق
  }

  // دالة تغيير اللون وتخزينه
  void changeColorThemePr(Color color) async {
    _pryme = color;
    notifyListeners();
  }
  void saveColorThemePr() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_color', _pryme.value);
  }

  void _loadColorFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    int? colorValue = prefs.getInt('theme_color');
    if (colorValue != null) {
      _pryme = Color(colorValue);
      notifyListeners();
    }
  }

  double blurUIS =5;
  void blurUISGM(double SGM){
    blurUIS =SGM;
    notifyListeners();
  }


  final List<List<Layer>> history = [];
  int pointer = -1;
  final int maxHistory = 100; // اختياري: حد للسجل حتى ما يكبر الذاكرة

  void saveSnapshot() {
    // لو عملت undo ثم عملت تغيير جديد، نمسح القادم (line branch)
    if (pointer < history.length - 1) {
      history.removeRange(pointer + 1, history.length);
    }

    // خزن نسخة عميقة من القوائم والـ layers
    final snapshot = layers.map((l) => l.copy()).toList();
    history.add(snapshot);

    // حافظ على حجم التاريخ
    if (history.length > maxHistory) {
      history.removeAt(0);
      // نقل المؤشر ليتماشى مع الحذف من البداية
      pointer = history.length - 1;
    } else {
      pointer = history.length - 1;
    }

    notifyListeners();
  }
  void undoHistory() {
    if (pointer > 0) {
      pointer--;
      // مهم: نعيد نسخة جديدة حتى لا نشارك المراجع
      layers = history[pointer].map((l) => l.copy()).toList();
      // ضبط selectLayer إن لزم
      if (selectLayer >= layers.length) selectLayer = layers.length - 1;
      notifyListeners();
    }
  }
  void redoHistory() {
    if (pointer < history.length - 1) {
      pointer++;
      layers = history[pointer].map((l) => l.copy()).toList();
      if (selectLayer >= layers.length) selectLayer = layers.length - 1;
      notifyListeners();
    }
  }




  List<Layer> selectedLayers=[];
  void addLayerSelected(Layer layer){

    selectedLayers.add(layer);
    notifyListeners();
  }
  void removeLayerSelected(Layer layer){
    selectedLayers.remove(layer);
    notifyListeners();
  }
  void deleteSelectedLayers(){

    layers.removeWhere((test)=>selectedLayers.contains(test));
    selectedLayers = [];
    selectLayer=0;
   modeToolSelectSwich(ModeTools.play);
    notifyListeners();
  }
  void selectAllLayers(){
    if(layers.length>selectedLayers.length){
      selectedLayers=layers;

      print("h>se");
    }else if (layers.length==selectedLayers.length){
      selectedLayers=[];
      print("th==se");
    }else{
    }
    notifyListeners();
  }
  void lockSelectedLayers(bool value){

    for (Layer action in layers){
      if( selectedLayers.contains(action)){
        updateLayer(action.id,isLocked: value);

      }
    }
    notifyListeners();
  }
  void hideSelectedLayers(bool value){


    for (Layer action in layers){
      if( selectedLayers.contains(action)){
        updateLayer(action.id,isVisible: value);
      }
    }
    notifyListeners();
  }




  int selectLayer= -1;
  double currentTimeInSeconds = 0.0;
  void currentTime(double time){
    currentTimeInSeconds =time;
    notifyListeners();
}
  final Map<String, VideoPlayerController> videoControllers = {};
  final Map<String, AudioPlayer> audioControllers = {};
  List<Layer> layers=[];
  void selectLayers(Layer layer) {
    selectLayer = layers.indexWhere((l) => l.id == layer.id);
    modeToolSelect=ModeTools.select;
    notifyListeners();
  }
  final List<Marker> markers = [];


  // A function to add a marker to the timeline
  void addMarker(double currentTimeInSeconds) {
    final newMarker = Marker(
      id: const Uuid().v4(),
      name: 'New Marker',
      positionInSeconds: currentTimeInSeconds,
    );
    markers.add(newMarker);
    notifyListeners();
  }

  // Function to delete a marker
  void deleteMarker(String id) {
    markers.removeWhere((marker) => marker.id == id);
    notifyListeners();
  }

  // Function to edit a marker's name
  void editMarkerName(String id, String newName) {
    final markerIndex = markers.indexWhere((marker) => marker.id == id);
    if (markerIndex != -1) {
      markers[markerIndex].name = newName;
      notifyListeners();
    }
  }


  ModeTools modeToolSelect =ModeTools.play;

  void modeToolSelectSwich(ModeTools value){

    modeToolSelect = value;

    notifyListeners();

  }

  // Functions to add different types of layers
  Future<void> piker(FileType type,AppState appState )async{
    final  result = await FilePicker.pickFiles(type:type);

   if(result!.files.isNotEmpty){
    for (var file in result.files.toList()){
      switch (type){
        case FileType.video:
          addVideo(file.path!);
          break;
        case FileType.audio:
          AudioPlayer audioPlayer=AudioPlayer();
         await audioPlayer.setFilePath(file.path!);
         Duration duration = audioPlayer.duration!;
          addAudio( file.path!.split("/").last, file.path!.split("/").last, file.path!, duration,Duration(milliseconds: (currentTimeInSeconds * 1000).toInt()),);
          break;
        case FileType.image:
          addPhoto( file.path!,  Duration(milliseconds: (currentTimeInSeconds * 1000).toInt()), Uuid().v4(), "Photo", Duration(seconds: 10));
          break;
        default :
          null;
      }

    }
   }
  }
  void updateLayer(
      String layerId, {
        String? name,
        Duration? start,
        Duration? end,
        Duration? duration,
        TypeLayer? type,
        Effects? effects,
        dynamic content,
        Color? colortimeline,
        double? positionX,
        double? positionY,
        double? positionZ,
        double? rotation,
        double? rotationX,
        double? rotationY,
        double? height,
        double? width,
        double? scaleX,
        double? scaleY,
        double? skewX,
        double? skewY,
        Offset? anchorPoint,
        bool? is3D,
        bool? isVisible,
        double? opacity,
        bool? isFlippedHorizontally,
        bool? isFlippedVertically,
        bool? isLocked,
        LayerBlendMode? blendMode,
        String? parentLayerId,
        List<Offset>? mask,
        bool? hasMotionBlur,
        int? orderIndex,
        double? volume,
        Map<String, List<Keyframe>>? keyframes,
        Properties? properties,
        double? fontSize,
        Color? fontColor,
        String? fontName,

        bool ? shadow,
        Color  ?shadowColor,
        double ?shadowBlur ,
        double ?shadowSpread ,
        Offset ?shadowDisplacement,

        bool ? stroke,
        Color  ?strokeColor,
        double ?strokeWidth ,

        bool saveHistory = true,
      }) {
    final layerIndex = layers.indexWhere((layer) => layer.id == layerId);
    if (layerIndex == -1) return;

    final layer = layers[layerIndex];
    final font = layer.properties.font;
    final strokePath =font.stroke;
    final shadowPath = font.shadow;
    // تحديث خصائص اللير
    if (name != null) layer.name = name;
    if (start != null) layer.start = start;
    if (end != null) layer.end = end;
    if (duration != null) layer.duration = duration;
    if (type != null) layer.type = type;
    if (effects != null) layer.effects = effects;
    if (content != null) layer.content = content;
    if (colortimeline != null) layer.colortimeline = colortimeline;
    if (positionX != null) layer.positionX = positionX;
    if (positionY != null) layer.positionY = positionY;
    if (positionZ != null) layer.positionZ = positionZ;
    if (width != null) layer.width = width;
    if (height != null) layer.height = height;
    if (rotation != null) layer.rotation = rotation;
    if (rotationX != null) layer.rotationX = rotationX;
    if (rotationY != null) layer.rotationY = rotationY;
    if (scaleX != null) layer.scaleX = scaleX;
    if (scaleY != null) layer.scaleY = scaleY;
    if (skewX != null) layer.skewX = skewX;
    if (skewY != null) layer.skewY = skewY;
    if (anchorPoint != null) layer.anchorPoint = anchorPoint;
    if (is3D != null) layer.is3D = is3D;
    if (isVisible != null) layer.isVisible = isVisible;
    if (opacity != null) layer.opacity = opacity;
    if (isFlippedHorizontally != null) layer.isFlippedHorizontally = isFlippedHorizontally;
    if (isFlippedVertically != null) layer.isFlippedVertically = isFlippedVertically;
    if (isLocked != null) layer.isLocked = isLocked;
    if (blendMode != null) layer.blendMode = blendMode;
    if (parentLayerId != null) layer.parentLayerId = parentLayerId;
    if (mask != null) layer.mask = mask;
    if (hasMotionBlur != null) layer.hasMotionBlur = hasMotionBlur;
    if (orderIndex != null) layer.orderIndex = orderIndex;
    if (volume != null) layer.volume = volume;
    if (keyframes != null) layer.keyframes = keyframes;
    if (properties != null) layer.properties = properties;
    if (fontSize != null) layer.properties.font.size = fontSize;
    if (fontColor != null) layer.properties.font.color = fontColor;
    if (fontName != null) layer.properties.font.name = fontName;

    if (shadow != null) layer.properties.font.shadowS = shadow;
    if (stroke != null) layer.properties.font.strokeS = stroke;

    if (shadowColor != null) layer.properties.font.shadow.color = shadowColor;
    if (shadowBlur != null) layer.properties.font.shadow.blur = shadowBlur;
    if (shadowDisplacement != null) layer.properties.font.shadow.displacement = shadowDisplacement;
    if (shadowSpread != null) layer.properties.font.shadow.spread = shadowSpread;

    if (strokeColor != null) layer.properties.font.stroke.color = strokeColor;
    if (strokeWidth != null) layer.properties.font.stroke.width = strokeWidth;


    // إذا كان جروب، مرّر بعض التغييرات لليرات الداخلية
    if (layer.layers.isNotEmpty) {
      for (var subLayer in layer.layers) {
        subLayer.scaleX = scaleX ?? subLayer.scaleX;
        subLayer.scaleY = scaleY ?? subLayer.scaleY;
        subLayer.rotation = rotation ?? subLayer.rotation;
        subLayer.effects = effects ?? subLayer.effects;
        subLayer.opacity = opacity ?? subLayer.opacity;
      }
    }

    if (saveHistory) saveSnapshot();
    notifyListeners();
  }


  void addAyahLayer(String name,List<Layer> layersT,Duration duration) {
    if (layersT.isEmpty) return;

    double minX = layersT.map((l) => l.positionX).reduce((a, b) => a < b ? a : b);
    double maxX = layersT.map((l) => l.positionX).reduce((a, b) => a > b ? a : b);
    double minY = layersT.map((l) => l.positionY).reduce((a, b) => a < b ? a : b);
    double maxY = layersT.map((l) => l.positionY).reduce((a, b) => a > b ? a : b);
    double width = layersT.map((l) => l.width).reduce((a, b) => a > b ? a : b);
    double height = layersT.map((l) => l.height).reduce((a, b) => a > b ? a : b);
    double groupPosX = ( maxX) ;
    double groupPosY = (maxY) ;

    addLayer(Layer(
      id: const Uuid().v4(),
      name: name,
      duration: duration,
      start: Duration.zero,
      end: duration,
      colortimeline: Colors.deepOrange,
      layers: layersT.map((l) => l.copy()).toList(), // نسخ عميق لليرات
      content: "$name",
      positionX: groupPosX,
      positionY: groupPosY,
      width: width,
      height: height,
      scaleX: 1.0,
      scaleY: 1.0,
      rotation: 0,
      type: TypeLayer.ayah,
    ));
    modeToolSelectSwich(ModeTools.play);

  }


  void addGroup(String name) {
    if (selectedLayers.isEmpty) return;

    // احسب أقل بداية وأقصى نهاية للوقت
    Duration minStart = selectedLayers.map((l) => l.start).reduce((a, b) => a < b ? a : b);
    Duration maxEnd = selectedLayers.map((l) => l.end).reduce((a, b) => a > b ? a : b);
    Duration duration = maxEnd - minStart;

    // احسب أقل وأقصى موضع X وY
    double minX = selectedLayers.map((l) => l.positionX).reduce((a, b) => a < b ? a : b);
    double maxX = selectedLayers.map((l) => l.positionX).reduce((a, b) => a > b ? a : b);
    double minY = selectedLayers.map((l) => l.positionY).reduce((a, b) => a < b ? a : b);
    double maxY = selectedLayers.map((l) => l.positionY).reduce((a, b) => a > b ? a : b);
    double width = selectedLayers.map((l) => l.width).reduce((a, b) => a > b ? a : b);
    double height = selectedLayers.map((l) => l.height).reduce((a, b) => a > b ? a : b);
    double groupPosX = ( maxX) ;
    double groupPosY = (maxY) ;

    addLayer(Layer(
      id: const Uuid().v4(),
      name: "$name",
      duration: duration,
      start: minStart,
      end: maxEnd,
      colortimeline: Colors.deepOrange,
      layers: selectedLayers.map((l) => l.copy()).toList(), // نسخ عميق لليرات
      content: "$name",
      positionX: groupPosX,
      positionY: groupPosY,
      width: width*selectedLayers.length,
      height: height*selectedLayers.length,
      scaleX: 1.0,
      scaleY: 1.0,
      rotation: 0,
      type: TypeLayer.group,
    ));




    modeToolSelectSwich(ModeTools.play);

    // إزالة العناصر المحددة من layers الأصلي
    layers.removeWhere((layer) => selectedLayers.contains(layer));

    // تفريغ selectedLayers
    selectedLayers = [];
    selectLayer = -1;
  }

  void addVideo(String content) async {



    addLayer(Layer(
      id: const Uuid().v4(),
      name: "Video",
      duration: const Duration(seconds: 10),
      start:  Duration(milliseconds: (currentTimeInSeconds * 1000).toInt()),
      colortimeline: Colors.blue,
      content: content,
      positionX: 0,
      positionY: 0,
      scaleX: 1.0,
      scaleY: 1.0,
      rotation: 0,
      type: TypeLayer.video,end: const Duration(seconds: 10),
    ));
    modeToolSelectSwich(ModeTools.play);
  }

  Layer addPhoto(String content,start,id,name,duration) {
    Layer layer = Layer(
      id: id,
      name:name,
      duration: duration,
      start: start,
      colortimeline: Colors.deepPurple,
      content: content,
      positionX: 0,
      positionY: 0,
      scaleX: 1.0,
      scaleY: 1.0,
      rotation: 0,
      type: TypeLayer.image,end: const Duration(seconds: 10),
    );
    addLayer(layer);
    modeToolSelectSwich(ModeTools.play);
    return layer;
  }

  Layer addAudio(
     String id ,
      String name,
      String content,
      Duration duration,
      Duration start

      ) {
    Layer layer =Layer(
      id:id,
      name: name,
      duration: duration,
      start: start,
      colortimeline: Colors.orange,
      content: content,
      volume: 100.0,
      positionX: 0,
      positionY: 0,
      scaleX: 1.0,
      scaleY: 1.0,
      rotation: 0,
      type: TypeLayer.audio,end:duration,
    );
    addLayer(layer);
    modeToolSelectSwich(ModeTools.play);
    return layer;
  }

  void addText() {
    addLayer(Layer(
      id: const Uuid().v4(),
      name: "Text",
      duration: const Duration(seconds: 10),
    start:  Duration(milliseconds: (currentTimeInSeconds * 1000).toInt()),
      colortimeline: Colors.green,
      content: "Text Now Wy Noy",
      positionX: 0,
      positionY: 0,
      scaleX: 1.0,
      scaleY: 1.0,
      rotation: 0,
      type: TypeLayer.text,end: const Duration(seconds: 10),
    ));
    modeToolSelectSwich(ModeTools.play);
  }

  void addShape() {
    addLayer(Layer(
      id: const Uuid().v4(),
      name: "Shape",
      duration: const Duration(seconds: 10),
    start:  Duration(milliseconds: (currentTimeInSeconds * 1000).toInt()),
      colortimeline: Colors.brown,
      content: "shape",
      positionX: 0,
      positionY: 0,
      scaleX: 1.0,
      scaleY: 1.0,
      rotation: 0,
      type: TypeLayer.shape, end: const Duration(seconds: 10),
    ));
    modeToolSelectSwich(ModeTools.play);
  }

  // Function to split the selected layer
  void splitSelectedLayer(double currentPosition) {
    if (selectLayer != -1 && selectLayer < layers.length) {
      final selectedLayer = layers[selectLayer];

      final currentMs = (currentPosition * 1000).toInt();
      final layerStartMs = selectedLayer.start.inMilliseconds;
      final layerEndMs = selectedLayer.end.inMilliseconds;

      // Check if the current position is within the layer's duration
      if (currentMs > layerStartMs && currentMs < layerEndMs) {
        // Create a new layer from the second part
        final newLayer = Layer(
          id: const Uuid().v4(),
          name: '${selectedLayer.name} (split)',
          duration: Duration(milliseconds: layerEndMs - currentMs),
          start: Duration(milliseconds: currentMs),
          end: selectedLayer.end,
          colortimeline: selectedLayer.colortimeline,
          content: selectedLayer.content,
          type: selectedLayer.type,
          positionX: selectedLayer.positionX,
          positionY: selectedLayer.positionY,
          scaleX: selectedLayer.scaleX,
          scaleY: selectedLayer.scaleY,
          rotation: selectedLayer.rotation,
        );

        // Update the end of the original layer
        selectedLayer.end = Duration(milliseconds: currentMs);
        selectedLayer.duration = selectedLayer.end - selectedLayer.start;

        // Add the new layer to the list
        layers.add(newLayer);

        // Sort layers to maintain timeline order
        layers.sort((a, b) => a.start.compareTo(b.start));
         layers.sort((a, b) => a.start.compareTo(b.start));
        saveSnapshot();
        notifyListeners();
      }
    }
  }

  // Function to duplicate the selected layer
  void duplicateSelectedLayer() {
    if (selectLayer != -1 && selectLayer < layers.length) {
      final selectedLayer = layers[selectLayer];
      final duplicatedLayer = Layer(
        id: const Uuid().v4(),
        name: '${selectedLayer.name} (Duplicate)',
        duration: selectedLayer.duration,
        start: selectedLayer.start + const Duration(seconds: 1), // Offset the new layer
        end: selectedLayer.end + const Duration(seconds: 1),
        colortimeline: selectedLayer.colortimeline,
        content: selectedLayer.content,
        type: selectedLayer.type,
        positionX: selectedLayer.positionX + 20, // Offset the position
        positionY: selectedLayer.positionY + 20,
        scaleX: selectedLayer.scaleX,
        scaleY: selectedLayer.scaleY,
        rotation: selectedLayer.rotation,
      );
      layers.add(duplicatedLayer);

       layers.sort((a, b) => a.start.compareTo(b.start));
        saveSnapshot();
      notifyListeners();
    }
  }

  // Function to toggle the lock state of the selected layer
  void toggleLayerLock() {
    if (selectLayer != -1 && selectLayer < layers.length) {
      layers[selectLayer].isLocked = !layers[selectLayer].isLocked;
       layers.sort((a, b) => a.start.compareTo(b.start));
        saveSnapshot();
      notifyListeners();
    }
  }

  void addLayer(Layer newLayer) {
    layers.add(newLayer);

     layers.sort((a, b) => a.start.compareTo(b.start));
        saveSnapshot();
    notifyListeners();
  }

  void deleteLayer(Layer deleteLayer) {
    if (layers.contains(deleteLayer)) {
      layers.removeAt(layers.indexOf(deleteLayer));
       layers.sort((a, b) => a.start.compareTo(b.start));
        saveSnapshot();
       selectLayers(layers.first);

      notifyListeners();
    }
  }
  // Zoom level for the timeline.


  // Base width for the timeline content.
  final Duration totalDuration = const Duration(seconds: 100);
  final double baseTimelineWidth = Duration(seconds: 100).inSeconds.toDouble()*100;

  final ScrollController horizontalScrollController = ScrollController();

  // Controller for the vertical scroll view of the entire timeline.
  final ScrollController verticalScrollController = ScrollController();

  late AnimationController playheadController;




  // Zoom in on the timeline.
  double zoomLevel = 1.0;
  double maxZoomLevel = 1.0; // الحد الأقصى لا يزال 1 (تكبير)
  double minZoomLevel = 0.1; // الحد الأدنى لتصغير الزووم أكثر
  double stepZoom = 0.1;

  double get timelineContentWidth => baseTimelineWidth * zoomLevel;

  void zoomIn() {
    if (zoomLevel + stepZoom <= maxZoomLevel) {
      final currentOffset = horizontalScrollController.offset;
      final currentPositionRatio = currentOffset / timelineContentWidth;
      zoomLevel += stepZoom;

      final newOffset = timelineContentWidth * currentPositionRatio;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        horizontalScrollController.jumpTo(newOffset.clamp(0.0, timelineContentWidth));
        notifyListeners();
      });
    }
  }

  void zoomOut() {
    if (zoomLevel - stepZoom >= minZoomLevel) {
      final currentOffset = horizontalScrollController.offset;
      final currentPositionRatio = currentOffset / timelineContentWidth;
      zoomLevel -= stepZoom;

      final newOffset = timelineContentWidth * currentPositionRatio;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        horizontalScrollController.jumpTo(newOffset.clamp(0.0, timelineContentWidth));
        notifyListeners();
      });
    }
  }
  Map<String, Duration> _lastAudioPositions = {};

  void playPause(AppState appState) {
    print("==> playPause called, isAnimating: ${playheadController.isAnimating}");

    if (playheadController.isAnimating) {
      // ⏸ إيقاف التشغيل
      playheadController.stop();
      print("Playhead stopped");

      // إيقاف كل المتحكمات
      for (var layer in appState.layers) {
        print("Layer ${layer.id}, type: ${layer.type}");
        if (layer.type == TypeLayer.video) {
          var vc = appState.videoControllers[layer.id];
          if (vc != null && vc.value.isPlaying) {
            print("Pausing video layer ${layer.id}");
            vc.pause();
          }
        } else if (layer.type == TypeLayer.audio) {
          var ac = appState.audioControllers[layer.id];
          if (ac != null && ac.playing) {
            print("Pausing audio layer ${layer.id}");
            ac.pause();
          }
        } else if (layer.type == TypeLayer.ayah) {
          for (var sub in layer.layers) {
            print("  SubLayer ${sub.id}, type: ${sub.type}");
            if (sub.type == TypeLayer.video) {
              var vc = appState.videoControllers[sub.id];
              if (vc != null && vc.value.isPlaying) {
                print("Pausing video subLayer ${sub.id}");
                vc.pause();
              }
            } else if (sub.type == TypeLayer.audio) {
              var ac = appState.audioControllers[sub.id];
              if (ac != null && ac.playing) {
                print("Pausing audio subLayer ${sub.id}");
                ac.pause();
              }
            }
          }
        }
      }

      playheadController.removeListener(_playPauseHandler);
    } else {
      // ▶️ بدء التشغيل
      playheadController.forward(
        from: appState.currentTimeInSeconds / totalDuration.inSeconds,
      );
      print("Playhead started from ${appState.currentTimeInSeconds}s");
      playheadController.addListener(_playPauseHandler);
    }

    notifyListeners();
  }

  Future<void> _playPauseHandler() async {
    if (!playheadController.isAnimating) return;

    double currentTimeInSeconds =
        totalDuration.inSeconds * playheadController.value;
    final currentMs = (currentTimeInSeconds * 1000).round();
    print("Handler tick: currentMs = $currentMs");

    for (var layer in layers) {
      List<Layer> subLayers =
      layer.type == TypeLayer.ayah ? layer.layers : [layer];

      for (var sub in subLayers) {
        final startMs = sub.start.inMilliseconds;
        final endMs = sub.end.inMilliseconds;
        print("  Checking layer ${sub.id}, type: ${sub.type}, start: $startMs, end: $endMs");

        if (sub.type == TypeLayer.video) {
          var controller = videoControllers[sub.id];
          if (controller != null) {
            if (currentMs >= startMs && currentMs < endMs) {
              final newPos = Duration(milliseconds: currentMs - startMs);
              if ((controller.value.position - newPos).inMilliseconds.abs() > 50) {
                print("Seeking video ${sub.id} to $newPos");
                await controller.seekTo(newPos);
              }
              if (!controller.value.isPlaying) {
                print("Playing video ${sub.id}");
                controller.play();
              }
            } else {
              if (controller.value.isPlaying) {
                print("Pausing video ${sub.id}");
                controller.pause();
              }
            }
          }
        } else if (sub.type == TypeLayer.audio) {
          var controller = audioControllers[sub.id];
          if (controller != null) {
            if (currentMs >= startMs && currentMs < endMs) {
              final newPos = Duration(milliseconds: currentMs - startMs);

              // جلب موقع الصوت الحالي
              final currentAudioPos = await controller.position;
              if (currentAudioPos == null ||
                  (currentAudioPos - newPos).inMilliseconds.abs() > 500) {
                print("Seeking audio ${sub.id} to $newPos");
                await controller.seek(newPos);
              }

              // شغّل الصوت إذا متوقف
              if (!controller.playing) {
                await controller.play();
              }
            } else {
              // أوقف الصوت إذا خارج المدة
              if (controller.playing) {
                await controller.pause();
              }
            }



          }
        }
      }
    }

    notifyListeners();
  }

  // Jump to the start of the timeline.
  void goToStart() {
    horizontalScrollController.jumpTo(0);
    playheadController.stop();
    currentTime(0.0);
  }

  // Jump to the end of the timeline.
  void goToEnd() {
    horizontalScrollController.jumpTo(timelineContentWidth);
    playheadController.stop();
    currentTime(totalDuration.inSeconds.toDouble());
  }


  //old
  String version = "0.0.1";
  int mainSelect = 0;
  int menu_edit = 0;
  int selectSurah = 1;
  int fromAyah = 1;
  int toAyah = 1;
  int selectAyah = 1;
  String selectedReciter = "";
  String selectedNameReciter = "";
  String selectedIDtafser = "";
  String selectedNametafser = "";
  bool showNotifitoEnd = true;
  late AudioPlayer audioPlayer;
  bool applyAllTextSettings = true;
  int selectBT = 1;
  int selectNSRA = 0;
  int selectNSRT = 0;
  int selectNSRR = 0;
  int? selectRadio;
  int isPlaying = 0;
  int isShowInfo = 0;
  bool showMenuEdit = true;
  bool basmalla = false;
  TypeProject mySelectPRO = TypeProject.video;
  List<Map<String, dynamic>> versesEV = [];
  bool showTextEdit = true;
  bool showFirstMenu = true;
  bool playViewPort = false;
  void playViewPortChange(bool value) {
    playViewPort = value;
    if (videoController != null && videoController!.value.isPlaying && value) {
      pauseVideo();
    } else if (videoController != null &&
        !videoController!.value.isPlaying &&
        !value) {
      playVideo();
    }
    notifyListeners();
  }

  void resetProjectState() {
    // Reset selected surah and ayahs to default (e.g., Al-Fatiha)
    selectSurah = 1;
    fromAyah = 1;
    toAyah = 7;

    // Clear and re-initialize the lists of ayahs
    ayahs.clear();
    ayahsNum.clear();
    for (int i = 1; i <= 7; i++) {
      ayahs.add(Ayah(surah: 1, ayah: i, text: ''));
      ayahsNum.add(i);
    }

    // Clear and re-initialize the settings models for each ayah
    ayahsModel.clear();
    tafsersModel.clear();
    readerModel.clear();
    for (int i = 0; i < ayahs.length; i++) {
      ayahsModel.add(TextSettingsModel());
      tafsersModel.add(TafserSettingsModel());
      readerModel.add(ReaderNameSettingsModel());
    }

    // Reset selected media files
    videoEditFile = File('');
    if (videoController != null) {
      videoController?.dispose();
      videoController = null;
    }

    // Reset other relevant states
    showFirstMenu = true;
    menu_edit = 0;

    // Notify all listeners about the state reset
    notifyListeners();
  }

  void showFirstMenuChange(bool value) {
    showFirstMenu = value;
    notifyListeners();
  }

  void showTextEditChange(bool value) {
    showTextEdit = value;
    notifyListeners();
  }

  void addVersesEV(Map<String, dynamic> v) {
    versesEV.add(v);
    notifyListeners();
  }

  void clearVersesEV() {
    versesEV.clear();
    notifyListeners();
  }

  File videoEditFile = File("");
  void selectVideoEditFile(File v) {
    videoEditFile = v;

    notifyListeners();
  }

  VideoPlayerController? videoController;

  void initControllerVideo(File videoFile, bool isNotVolume) {
    videoController = VideoPlayerController.file(videoFile)
      ..initialize().then((_) {
        if (isNotVolume) {
          videoController!.setVolume(0);
        } else {
          final videoSize = videoController!.value.size;
          if (videoSize != Size.zero) {
            final config = videoConfig;
            config.resolution = videoSize;
            updateVideoConfigSettings(config);
          }
        }
        notifyListeners();

        // إضافة المستمع لتحديد الآية تلقائياً بناءً على وقت الفيديو
        videoController!.addListener(() {
          if (videoController!.value.isPlaying && versesEV.isNotEmpty) {
            for (var v in versesEV) {
              if (position.inMilliseconds >= v["time"] &&
                  position.inMilliseconds <= v["timeEnd"]) {
                // تجنب التحديد المتكرر لنفس الآية
                if (selectAyah != v["ayah"]) {
                  selectAyah_click(v["ayah"]);
                }
                break; // بمجرد العثور على الآية المطابقة، نخرج من الحلقة
              }
            }
          }
        });
      });
  }

  void playVideo() {
    videoController?.play();
    notifyListeners();
  }

  void pauseVideo() {
    videoController?.pause();
    notifyListeners();
  }

  void seekToVideo(Duration position) {
    videoController?.seekTo(position);

    notifyListeners();
  }

  Duration get position => videoController?.value.position ?? Duration.zero;

  Duration get duration => videoController?.value.duration ?? Duration.zero;

  bool get isPlayingVideo => videoController?.value.isPlaying ?? false;

  void disposeController() {
    videoController?.dispose();
    videoController = null;
  }

  void changeSelectType(TypeProject v) {
    mySelectPRO = v;
    notifyListeners();
  }

  void update() {
    notifyListeners();
  }


  List<String> media = [];

  void addMedia(String value) {
    media.add(value);
    notifyListeners();
  }

  void clearMedia() {
    media.clear();
    notifyListeners();
  }

  VideoConfig videoConfig = VideoConfig();
  List<Ayah> ayahs = [
    Ayah(surah: 1, ayah: 1, text: "بِسْمِ اللَّهِ الرَّحْمَـٰنِ الرَّحِيمِ"),
  ];
  List<int> ayahsNum = [1];
  List<TextSettingsModel> ayahsModel = List.generate(
    1,
    (_) => TextSettingsModel(),
  ); // Init-*/ialize list correctly
  List<TafserSettingsModel> tafsersModel = List.generate(
    1,
    (_) => TafserSettingsModel(),
  ); // Initialize list correctly
  List<ReaderNameSettingsModel> readerModel = List.generate(
    1,
    (_) => ReaderNameSettingsModel(),
  ); // Initialize list correctly

  bool _isDarkMode = true; // الحالة الافتراضية هي الوضع النهاري

  bool get isDarkMode => _isDarkMode;

  Future<void> basmallaChange(bool value) async {
    basmalla = value;

    var textbasmallaAyah = "";
    if (selectSurah != 1 && basmalla && !ayahsNum.contains(1000)) {
      textbasmallaAyah = await fetchAyah(1, 1).toString();
      Ayah? basmallaAyah = Ayah(surah: 1, ayah: 1, text: "$textbasmallaAyah");

      if (basmallaAyah != null) {
        if (ayahs.isEmpty) {
          ayahs.add(basmallaAyah);
          ayahsNum.add(1000);
        } else {
          ayahs.insert(0, basmallaAyah);
          ayahsNum.insert(0, 1000);
        }
      }
    } else if (!basmalla && ayahsNum.contains(1000)) {
      int index = ayahsNum.indexOf(1000);
      if (index != -1) {
        ayahs.removeAt(index);
        ayahsNum.removeAt(index);
        selectAyah = fromAyah;
        versesEV.remove({
          "text": "${textbasmallaAyah.toString()}",
          "ayah": 1000,
          "time": 0,
          "timeEnd": 0,
        });
      }
    }

    notifyListeners();
  }

  void changeBT(int i) {
    if (i == 1) {
      showTextEditChange(true);
    }
    selectBT = i;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void showMenuChange(bool value) {
    showMenuEdit = value;
    notifyListeners();
  }

  void notifyEndChange(bool value) {
    showNotifitoEnd = value;
    notifyListeners();
  }

  void changeShowInfo(int value) {
    isShowInfo = value;
    Future.delayed(Duration(seconds: 30), () {
      changeShowInfo(1);
    });
    notifyListeners();
  }


  void mainSelectChange(int value) {
    mainSelect = value;
    notifyListeners();
  }

  void selectNSRAChange(int value) {
    selectNSRA = value;
    notifyListeners();
  }

  void selectNSRTChange(int value) {
    selectNSRT = value;
    notifyListeners();
  }

  void selectNSRRChange(int value) {
    selectNSRR = value;
    notifyListeners();
  }

  void updateVideoConfigSettings(VideoConfig newSettings) {
    videoConfig = newSettings;
    notifyListeners();
  }

  void applySettingsAllText(bool b, TextSettingsModel textsettings) {
    applyAllTextSettings = b;
    if (b) {
      ayahsModel = List.generate(ayahsNum.length, (_) => textsettings);
    } else {
      if (ayahsModel.length != ayahsNum.length) {
        ayahsModel = List.generate(ayahsNum.length, (_) => TextSettingsModel());
      }
    }

    notifyListeners();
  }

  void selectAyah_click(int? index) {
    selectAyah = index!.toInt();
    var myindex = ayahsNum.indexOf(selectAyah);
    final settings = applyAllTextSettings ? textSettings : ayahsModel[myindex];
    if (mySelectPRO == TypeProject.edit) {
      //initControllerVideo( File(videoEditFile.path), false);
    } else if (mySelectPRO == TypeProject.video) {
      initControllerVideo(File(settings.backgroundVideoPath), true);
    }
    notifyListeners();
  }

  void selectedTafser_select(String id, String name) async {
    selectedIDtafser = id;
    selectedNametafser = name;
    notifyListeners();
    if (tafsersModel.length < ayahsNum.length) {
      tafsersModel = List.generate(
        ayahsNum.length,
        (_) => TafserSettingsModel(),
      );
    }
    for (int i = fromAyah; i <= toAyah; i++) {
      var getText = await getTafser(selectSurah, i, id);
      tafsersModel[ayahsNum.indexOf(i)].interpretation = getText;
    }
  }

  void selectedReciter_select(String id, String name) {
    selectedReciter = id;
    selectedNameReciter = name;
    notifyListeners();
  }

  void menu_edit_click(int index) {
    menu_edit = index;
    notifyListeners();
  }

  void selectSurah_click(int index) {
    selectSurah = index;
    fromAyah = 1;
    toAyah = 2;
    if (selectedIDtafser != "") {
      selectedTafser_select(selectedIDtafser, selectedNametafser);
    }
    notifyListeners();
  }

  Future<void> selectAyahs(int from, int to) async {
    ayahs.clear();
    ayahsNum.clear(); // إعادة تعيين القائمة

    selectAyah = from;
    fromAyah = from;
    toAyah = to;

    List<Future<Ayah?>> requests = [];

    // ✅ إضافة البسملة لمرة واحدة فقط
    if (selectSurah != 1 && !ayahsNum.contains(1000) && basmalla) {
      requests.add(fetchAyah(1, 1));
      ayahsNum.add(1000);
    }

    for (int i = fromAyah; i <= toAyah; i++) {
      requests.add(fetchAyah(selectSurah, i));
    }

    List<Ayah?> results = await Future.wait(requests);

    for (var ayah in results) {
      if (ayah != null) {
        ayahs.add(Ayah(surah: ayah.surah, ayah: ayah.ayah, text: ayah.text));
      }
    }

    ayahsModel = List.generate(ayahs.length, (_) => TextSettingsModel());
    ayahsNum.addAll(ayahs.map((e) => e.ayah));
    tafsersModel = List.generate(ayahs.length, (_) => TafserSettingsModel());
    readerModel = List.generate(ayahs.length, (_) => ReaderNameSettingsModel());

    if (selectedIDtafser.isNotEmpty) {
      selectedTafser_select(selectedIDtafser, selectedNametafser);
    }
    // ✅ إزالة أي تكرار من القائمة
    ayahsNum = ayahsNum.toSet().toList();

    notifyListeners();
  }

  String? get selectedReciterName =>
      reciters.isNotEmpty ? reciters.first["name"] : null;

  String? generatedVideoPath;
  double progress = 0.0;

  void updateProgress(double newProgress) {
    progress = newProgress;
    notifyListeners();
  }

  void setGeneratedVideo(String path) {
    generatedVideoPath = path;
    notifyListeners();
  }

  TextSettingsModel _textSettings = TextSettingsModel();

  TextSettingsModel get textSettings => _textSettings;

  void updateTextSettings(TextSettingsModel newSettings) {
    if (applyAllTextSettings) {
      _textSettings = newSettings;

      ayahsModel = List.generate(ayahsNum.length, (_) => newSettings.copy());
    } else {
      int index = ayahsNum.indexOf(selectAyah);
      if (index != -1 && index < ayahsModel.length) {
        ayahsModel[index] = newSettings.copy();
      }
    }
    notifyListeners();
  }

  void resetPositon(TextSettingsModel textSettingsModel1) {
    textSettingsModel1.position = Offset(
      videoConfig.resolution.width / 9,
      videoConfig.resolution.height / 2.5,
    );

    notifyListeners();
  }

  TafserSettingsModel _TafserSettings = TafserSettingsModel();

  TafserSettingsModel get tafserSettings => _TafserSettings;

  void updateTafserSettings(TafserSettingsModel newSettings) {
    int index = ayahsNum.indexOf(selectAyah);
    if (index != -1 && index < tafsersModel.length) {
      // Check index validity
      tafsersModel[index] = newSettings;
    }
    _TafserSettings =
        newSettings; // Also update the general tafser settings if needed for other parts of UI
    notifyListeners();
  }

  ReaderNameSettingsModel _ReaderNameSettings = ReaderNameSettingsModel();

  ReaderNameSettingsModel get readerNameSettings => _ReaderNameSettings;

  List<String> audioPathsRe = [];

  void addAudioPath(String path) {
    audioPathsRe.add(path);
    notifyListeners();
  }

  void removeAudioPath(String path) {
    audioPathsRe.remove(path);
    notifyListeners();
  }

  void clearAudioPath() {
    audioPathsRe = [];
    notifyListeners();
  }

  void updateReaderSettings(ReaderNameSettingsModel newSettings) {
    _ReaderNameSettings = newSettings;

    int index = ayahsNum.indexOf(selectAyah);
    if (index != -1 && index < readerModel.length) {
      // Check index validity
      readerModel[index] = newSettings;
    }
    notifyListeners();
  }

  void updateReaderNameSize(double size) {
    _ReaderNameSettings.fontSize = size;
    notifyListeners();
  }

  void updateReaderNameColor(Color color) {
    _ReaderNameSettings.textColor = color;
    notifyListeners();
  }
}
