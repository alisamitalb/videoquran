import 'dart:io';
import 'dart:math';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:just_audio/just_audio.dart';
import 'package:videoquran/UI/screens/videoPlayerScreen.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/AyahsEdit.dart';
import 'package:videoquran/UI/widgets/editPRo/Menu/Items/EffectsWidget.dart';
import 'package:videoquran/UI/widgets/editPRo/Menu/Items/KeysFrameWidget.dart';
import 'package:videoquran/UI/widgets/editPRo/Menu/Items/ProperrtiesWidget.dart';
import 'package:videoquran/UI/widgets/editPRo/Menu/Items/TransformWidget.dart';
import 'package:videoquran/UI/widgets/editPRo/Menu/MenuPro.dart';
import 'package:videoquran/UI/widgets/editPRo/PlayTool.dart';
import 'package:videoquran/UI/widgets/editPRo/TimeLine.dart';
import 'package:videoquran/UI/widgets/editPRo/ViewPort.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:videoquran/Model/proEdit/effects.dart';
import 'package:videoquran/Model/proEdit/layer.dart';
import 'package:videoquran/Model/proEdit/marker.dart';
import 'package:videoquran/Model/proEdit/properties.dart';
import '../../Model/SurahModel.dart';
import '../../UX/progressAyah.dart';
import '../../service/AppState.dart';
import '../../service/apis.dart';
import '../../service/services.dart';
class EditPRO extends StatefulWidget {
  EditPRO({super.key,required this.appState});
  AppState appState;

  @override
  State<EditPRO> createState() => _EditPROState();
}

class _EditPROState extends State<EditPRO>  with SingleTickerProviderStateMixin {




  @override
  void initState() {
    super.initState();
    var appState = widget.appState;
    // No more listener on the scroll controller! Performance is now optimized.
    appState.playheadController = AnimationController(
      vsync: this,
      duration:  appState.totalDuration,
    )..addListener(() {
      final newTime =  appState.playheadController.value *  appState.totalDuration.inSeconds;
      appState.currentTime(newTime); // Update the ValueNotifier
      final newOffset =  appState.currentTimeInSeconds /  appState.totalDuration.inSeconds *  appState.timelineContentWidth;
      appState.horizontalScrollController.jumpTo(newOffset);
    });
    appState. horizontalScrollController.addListener((){
      final offset =  appState.horizontalScrollController.hasClients
          ? appState. horizontalScrollController.offset
          : 0.0;
      final currentTime = (offset /  appState.timelineContentWidth) *
          appState.  totalDuration.inSeconds;
      appState.currentTime(currentTime);
    });
  }

  @override
  void dispose() {
    var appState = widget.appState;
    appState.horizontalScrollController.dispose();
    appState. verticalScrollController.dispose();
    appState. playheadController.dispose();


    super.dispose();
  }
  bool isHide= false;
  bool isLocked =false;
  bool  isCancelled=false;
  Future<void> importAyahs(AppState appState) async {
    try {
      final String reciter = appState.selectedReciter;
      Duration durations = Duration.zero;
      List <Layer> list = [];
      List<String> audioPaths = [];
      for (int ayah = 0; ayah < appState.ayahs.length; ayah++) {
        if (isCancelled) throw Exception("تم الإيقاف بواسطة المستخدم");
        final ayahKey = "audio_$ayah";
        if (ayah == 0) {

        } else {

        }

        String? audioUrl = await getUrlAudio(
          appState.ayahs[ayah].surah,
          appState.ayahs[ayah].ayah,
          reciter,
        );
        if (audioUrl != null) {

          String audioPath = await downloadFile(
            audioUrl,
            'audio_${appState.ayahs[ayah].surah}_${ayah}_$reciter.mp3',
          );

          AudioPlayer audioPlayer = AudioPlayer();
          await audioPlayer.setFilePath(audioPath);
          Duration duration = audioPlayer.duration!;
          audioPaths.add(audioPath);

          Layer layerAudio =

          Layer(
            id: 'audio_${appState.ayahs[ayah].surah}_${ayah}_$reciter.mp3',
            name: 'audio_${appState.ayahs[ayah].surah}_${ayah}_$reciter.mp3',
            duration: duration,
            start: durations,
            colortimeline: Colors.orange,
            content: audioPath,
            volume: 0.0,
            positionX: 0,
            positionY: 0,
            scaleX: 1.0,
            scaleY: 1.0,
            rotation: 0,
            type: TypeLayer.audio,
            end: duration,
          );
          // list.add(layerAudio);

          Ayah? ayahData = await fetchAyah(
            appState.ayahs[ayah].surah,
            appState.ayahs[ayah].ayah,
          );
          if (appState
              .tafsersModel[appState.ayahsNum.indexOf(
            appState.ayahs[ayah].ayah,
          )]
              .interpretation ==
              "") {
            var getText = await getTafser(
              appState.ayahs[ayah].surah,
              ayah,
              appState.selectedIDtafser,
            );
            var tafser =
            appState.tafsersModel[appState.ayahsNum.indexOf(
              appState.ayahs[ayah].ayah,
            )];
            tafser.interpretation = getText;
            appState.updateTafserSettings(tafser);
          }

          if (ayahData != null) {
            String generatedImagePath = await generateQuranImage(
              ayahData.text,
              appState.ayahs[ayah].surah,
              appState.ayahs[ayah].ayah,
              appState,
              0,
              Directory(""),
            );
            Layer layerPhoto = Layer(
              id: generatedImagePath
                  .split("/")
                  .last,
              name: generatedImagePath
                  .split("/")
                  .last,
              duration: duration,
              start: durations,
              colortimeline: Colors.deepPurple,
              content: generatedImagePath,
              positionX: 0,
              positionY: 0,
              scaleX: 1.0,
              scaleY: 1.0,
              rotation: 0,
              type: TypeLayer.image,
              end: const Duration(seconds: 10),
            );
            list.add(layerPhoto);
          }
          durations = Duration(
              milliseconds: duration.inMilliseconds + durations.inMilliseconds);
          // audioPaths.add(audioPath);

          if (ayah == 0) {
            // updateProgressItem(
            //   ayahKey,
            //   "تم تنزيل آية البسملة",
            //   isCompleted: true,
            // );
          } else {
            // updateProgressItem(
            //   ayahKey,
            //   "تم تنزيل الآية $ayah",
            //   isCompleted: true,
            // );
          }
        }
      }
      if (audioPaths.isEmpty) return;

      // احصل على مسار التخزين وانتظر قيمته
      final String appStorage = await getAppStoragePath();

      // دمج كل ملفات الصوت في ملف واحد

      final String mergedAudioPath = '$appStorage/data/audio/merged_${reciter}_${appState.selectSurah}_${appState.fromAyah}_${appState.toAyah}_${DateTime.now().millisecond}.mp3';

      // ffmpeg merge
      String fileList = audioPaths.map((p) => "file '$p'").join('\n');
      final String tempListPath = '$appStorage/file_list.txt';
      await File(tempListPath).writeAsString(fileList);

      await FFmpegKit.execute(
          "-f concat -safe 0 -i $tempListPath -c copy $mergedAudioPath"
      );

      // إنشاء AudioPlayer واحد للملف المدمج
      AudioPlayer audioPlayer = AudioPlayer();
      await audioPlayer.setFilePath(mergedAudioPath);

      // إضافة layer موحد للصوت
      Layer layer =
      Layer(
        id:  'merged_$reciter.mp3',
        name:  'merged_$reciter.mp3',
        duration: audioPlayer.duration!,
        start: Duration.zero,
        colortimeline: Colors.orange,
        content:   mergedAudioPath,

        type: TypeLayer.audio,
        end:  audioPlayer.duration!,
      );
      list.add(layer);
      appState.audioControllers[layer.id] = audioPlayer;
      appState.addAyahLayer(Uuid().v4(), list, durations);
    } catch(e){
      print(e);

    }
  }




  Future<void> exportVideo(AppState appState, BuildContext context) async {
    final layers = List<Layer>.from(appState.layers);
    if (layers.isEmpty) {
      print("لا توجد طبقات للتصدير.");
      return;
    }

    final appStorage = await getAppStoragePath();
    final dirPath = "$appStorage/final";
    final dir = Directory(dirPath);
    if (!dir.existsSync()) dir.createSync(recursive: true);

    final outputPath = "$dirPath/video${DateTime.now().microsecondsSinceEpoch}.mp4";

    layers.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final double totalDurationSec = layers.last.end.inMilliseconds / 1000.0;
    final int videoWidth = 1080;
    final int videoHeight = 1080;

    final List<String> inputArgs = [];
    final List<String> filterParts = [];
    final List<String> audioLabels = []; // e.g. ["[3:a]", "[5:a]"]
    final List<int> audioInputIndexes = []; // e.g. [3,5] numeric input indexes

    filterParts.add("color=c=black:s=${videoWidth}x${videoHeight}:d=$totalDurationSec[base_canvas]");

    String lastLabel = "[base_canvas]";
    int nextInputIndex = 0;
    int opCount = 0;

    String _escapeDrawText(String s) {
      return s.replaceAll("'", "\\'").replaceAll(":", "\\:");
    }

    void _applyOverlay(String overlayInputLabel, int posX, int posY) {
      final outLabel = "[out${opCount}]";
      filterParts.add("${lastLabel}${overlayInputLabel}overlay=x=${posX}:y=${posY}$outLabel");
      lastLabel = outLabel;
      opCount++;
    }
    for (var layer in layers) {
      double layerStart = layer.start.inMilliseconds / 1000.0;
      double layerEnd = (layer.start.inMilliseconds + layer.duration.inMilliseconds) / 1000.0;

      print("Layer ID: ${layer.id} | Type: ${layer.type} | Start: $layerStart s | End: $layerEnd s");

      // إذا كان مجموعة أو آية فيها أطفال
      if (layer.type == TypeLayer.group || layer.type == TypeLayer.ayah) {
        for (var child in layer.layers) {
          double childStart = child.start.inMilliseconds / 1000.0;
          double childEnd = (child.start.inMilliseconds + child.duration.inMilliseconds) / 1000.0;

          print("  Child ID: ${child.id} | Type: ${child.type} | Start: $childStart s | End: $childEnd s");

          // مثال: يمكن استخدام childStart و childEnd عند إضافة ffmpeg inputArgs و filterParts
          if (child.type == TypeLayer.video) {
            inputArgs.addAll([
              "-ss",
              "$childStart",
              "-to",
              "$childEnd",
              "-i",
              child.content
            ]);
            final vidIdx = nextInputIndex;
            filterParts.add(
                "[${vidIdx}:v]trim=start=$childStart:end=$childEnd,setpts=PTS-STARTPTS,scale=${child.width}:${child.height}[v${vidIdx}]");
            _applyOverlay("[v${vidIdx}]", child.positionX.toInt(), child.positionY.toInt());
            audioLabels.add("[${vidIdx}:a]");
            audioInputIndexes.add(vidIdx);
            nextInputIndex++;
          } else if (child.type == TypeLayer.image) {
            inputArgs.addAll([
              "-loop",
              "1",
              "-t",
              "${child.duration.inMilliseconds / 1000.0}",
              "-i",
              child.content
            ]);
            final imgIdx = nextInputIndex;
            filterParts.add(
                "[${imgIdx}:v]scale=${(child.width * child.scaleX).toInt()}:${(child.height * child.scaleY).toInt()}[i${imgIdx}]");
            _applyOverlay("[i${imgIdx}]", child.positionX.toInt(), child.positionY.toInt());
            nextInputIndex++;
          } else if (child.type == TypeLayer.text) {
            final text = _escapeDrawText(child.content ?? "");
            final fontPath = child.properties?.font?.name ?? "";
            final fontSize = child.properties?.font?.size ?? 24;
            final outLabel = "[out${opCount}]";
            final draw =
                "${lastLabel}drawtext=fontfile='${fontPath}':text='${text}':fontcolor=white:fontsize=${fontSize}:x=${child.positionX.toInt()}:y=${child.positionY.toInt()}$outLabel";
            filterParts.add(draw);
            lastLabel = outLabel;
            opCount++;
          } else if (child.type == TypeLayer.audio) {
            inputArgs.addAll(["-i", child.content]);
            audioLabels.add("[${nextInputIndex}:a]");
            audioInputIndexes.add(nextInputIndex);
            nextInputIndex++;
          }
        }
      } else if (layer.type == TypeLayer.video) {
        inputArgs.addAll([
          "-ss",
          "$layerStart",
          "-to",
          "$layerEnd",
          "-i",
          layer.content
        ]);
        final vidIdx = nextInputIndex;
        filterParts.add(
            "[${vidIdx}:v]trim=start=$layerStart:end=$layerEnd,setpts=PTS-STARTPTS,scale=${layer.width}:${layer.height}[v${vidIdx}]");
        _applyOverlay("[v${vidIdx}]", layer.positionX.toInt(), layer.positionY.toInt());
        audioLabels.add("[${vidIdx}:a]");
        audioInputIndexes.add(vidIdx);
        nextInputIndex++;
      } else if (layer.type == TypeLayer.image) {
        inputArgs.addAll([
          "-loop",
          "1",
          "-t",
          "${layer.duration.inMilliseconds / 1000.0}",
          "-i",
          layer.content
        ]);
        final imgIdx = nextInputIndex;
        filterParts.add(
            "[${imgIdx}:v]scale=${(layer.width * layer.scaleX).toInt()}:${(layer.height * layer.scaleY).toInt()}[i${imgIdx}]");
        _applyOverlay("[i${imgIdx}]", layer.positionX.toInt(), layer.positionY.toInt());
        nextInputIndex++;
      } else if (layer.type == TypeLayer.text) {
        final text = _escapeDrawText(layer.content ?? "");
        final fontPath = layer.properties?.font?.name ?? "";
        final fontSize = layer.properties?.font?.size ?? 24;
        final outLabel = "[out${opCount}]";
        final draw =
            "${lastLabel}drawtext=fontfile='${fontPath}':text='${text}':fontcolor=white:fontsize=${fontSize}:x=${layer.positionX.toInt()}:y=${layer.positionY.toInt()}$outLabel";
        filterParts.add(draw);
        lastLabel = outLabel;
        opCount++;
      } else if (layer.type == TypeLayer.audio) {
        inputArgs.addAll(["-i", layer.content]);
        audioLabels.add("[${nextInputIndex}:a]");
        audioInputIndexes.add(nextInputIndex);
        nextInputIndex++;
      }
    }

    String? audioMapSpecifier;
    if (audioInputIndexes.isNotEmpty) {
      if (audioInputIndexes.length == 1) {
        // صوت واحد: ربط مباشر من مدخل الـ i المناسب (مثلاً "3:a")
        audioMapSpecifier = "${audioInputIndexes.first}:a";
      } else {
        // أكثر من مدخل صوت: نمزجهم بـ amix داخل filter_complex
        final joined = audioLabels.join();
        filterParts.add("${joined}amix=inputs=${audioLabels.length}:dropout_transition=0[a_mixed]");
        audioMapSpecifier = "[a_mixed]";
      }
    }

    // ترميزات للتأكد من وجود كودك صوتي وفيديو في المخرَج
    final videoCodecArgs = ["-c:v", "libx264", "-preset", "veryfast", "-crf", "23", "-pix_fmt", "yuv420p", "-movflags", "+faststart"];
    final audioCodecArgs = ["-c:a", "aac", "-b:a", "192k"];

    final fullCommandParts = <String>[];
    fullCommandParts.addAll(inputArgs);
    fullCommandParts.addAll(["-filter_complex", filterParts.join(";")]);
    fullCommandParts.addAll(["-map", lastLabel]);

    if (audioMapSpecifier != null) {
      fullCommandParts.addAll(["-map", audioMapSpecifier]);
      fullCommandParts.addAll(audioCodecArgs);
    } else {
      fullCommandParts.addAll(["-an"]);
    }

    fullCommandParts.addAll(videoCodecArgs);
    fullCommandParts.addAll(["-y", outputPath]);

    final commandString = fullCommandParts.join(' ');
    print("تشغيل FFmpeg: $commandString");

    try {
      final session = await FFmpegKit.execute(commandString);
      final returnCode = await session.getReturnCode();
      if (ReturnCode.isSuccess(returnCode)) {
        print("تم التصدير بنجاح!");
        await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => VideoPlayerScreen(videoPath: outputPath,appState: appState),
        ));
      } else {
        final output = await session.getOutput();
        print("فشل التصدير (رمز عودة ${returnCode?.getValue()}): $output");
        final failTrace = await session.getFailStackTrace();
        if (failTrace != null) print("Fail stack trace: $failTrace");
      }
    } catch (e, st) {
      print("استثناء أثناء التشغيل: $e\n$st");
    }
  }



  @override
  Widget build(BuildContext context) {
    var appState = Provider.of<AppState>(context);
    return MaterialApp(
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: false,
      home: Scaffold(

        appBar: AppBar(
          leading:    appState.modeToolSelect == ModeTools.selected? IconButton(onPressed: (){
            appState.modeToolSelectSwich(ModeTools.play);
          },icon: Icon(Icons.close),):null,
          actions: [
            IconButton(onPressed: (){
              showDialog(context: context, builder: (builder)=>
                  AlertDialog(
                    title: Text("Add Ayahs"),
                    content:
                    Container(

                        height: 400,
                        child:
                        AyahsEdit()
                    ),actions: [
                    ElevatedButton(onPressed: () async {
                      await importAyahs(appState);
                      Navigator.of(builder).pop();
                    }, child: Text("Import & Download"),),

                  ],
                  )) ;
            }, icon:Icon( Icons.import_export)),
            IconButton(onPressed: (){

              for(var layer in appState.layers){
                if(layer.type==TypeLayer.text){
                  if(layer.properties.font.name!=""){
                    exportVideo(appState,context);
                  }else{
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${layer.name} ليس له خط  يجب ان تضع له مسار الخط")));
                  }
                }else if (layer.layers.isNotEmpty){
                  for(var layert in layer.layers){
                    if(layert.type==TypeLayer.text){
                      if(layert.properties.font.name!=""){
                        exportVideo(appState,context);
                      }else{
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${layert.name} ليس له خط  يجب ان تضع له مسار الخط")));
                      }
                    }else{
                      exportVideo(appState,context);
                    }
                  }
                }else {
                  exportVideo(appState,context);
                }

              }

            }, icon:Icon( Icons.done)),



            if(  appState.modeToolSelect == ModeTools.selected)...[
              IconButton(onPressed: (){appState.addGroup("group");}, icon: Icon(Icons.layers)),
              IconButton(onPressed: appState.deleteSelectedLayers, icon: Icon(Icons.delete)),
              IconButton(onPressed: (){
                if(isHide){
                  setState(() {
                    isHide=false;
                  });
                  appState.hideSelectedLayers(isHide);
                }else{
                  setState(() {
                    isHide=true;
                  });
                  appState.hideSelectedLayers(isHide);
                }


              }, icon: Icon(Icons.hide_source_rounded)),
              IconButton(onPressed:    appState.selectAllLayers, icon: Icon(Icons.select_all)),
              IconButton(onPressed: (){
                List list = [];
                for (Layer lay in appState.selectedLayers){
                  if(lay.isVisible) {
                    list.add(lay.isVisible);}}

                var bol = list.length<appState.selectedLayers.length;
                appState.lockSelectedLayers(!bol);

              }, icon: Icon(Icons.lock)),


            ]
          ],

        ),
        body: Column(
          children: [
            Flexible(
              fit: FlexFit.tight,
              child: ViewportEditPRO(),
            ),

            PlayTool(),
            Flexible(
              fit: FlexFit.loose,
              child: Align(
                alignment: Alignment.center,
                child:
                appState.modeToolSelect==ModeTools.effects?EffectsWidget():
                appState.modeToolSelect==ModeTools.properties?PropertiesWidget():
                appState.modeToolSelect==ModeTools.transform?TransformWidget():
                appState.modeToolSelect==ModeTools.keyframes?KeysFrameWidget():
                appState.modeToolSelect==ModeTools.menu? MenuPro():
                appState.modeToolSelect==ModeTools.timelineIn? Timeline():Timeline(),
              ),
            ),



          ],
        ),

      ),
    );

  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final seedColor = isDark ? Colors.tealAccent : Colors.blue;
    final scaffoldColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF5F5F7);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'effra',
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
        primary: isDark ? Colors.tealAccent.shade400 : Colors.blue.shade600,
        background: scaffoldColor,
      ),
      scaffoldBackgroundColor: scaffoldColor,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black87,
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: seedColor,
        unselectedItemColor: isDark
            ? Colors.grey.shade400
            : Colors.grey.shade600,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}