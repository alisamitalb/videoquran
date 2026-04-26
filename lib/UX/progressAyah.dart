import 'dart:io';
import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:videoquran/Model/textSettingsModel.dart';
import 'package:videoquran/Model/videoConfig.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:videoquran/service/apis.dart';
import 'dart:math';
import 'dart:ui' as ui;
import '../service/services.dart';

Future<String> addImagesToVideo({
  required List<String> imagePaths,
  required String inputVideoPath,
  required List<Map<String, dynamic>> versesEV,
  required VideoConfig videoConfig,
  required AppState appState,
}) async {
  final basePath = await getAppStoragePath();
  final random = Random();

  final width = videoConfig.resolution.width.toInt();
  final height = videoConfig.resolution.height.toInt();

  final blurEnabled = videoConfig.blurEffectEnabled;
  final blurValue = videoConfig.blurEffectValue;
  final fadeEnabled = videoConfig.fadeEnabled;
  final fadeEnabledText = videoConfig.fadeEnabledText;
  final fadeDuration = videoConfig.fadeDuration.inMilliseconds / 1000.0;

  final valueColorVideo = appState.videoConfig.valueColorVideo;
  final enableColorVideo = appState.videoConfig.enableColorVideo;
  final colorVideo = appState.videoConfig.videoColor;

  bool gradientbottom = appState.videoConfig.gradientbottom;
  bool gradienttop = appState.videoConfig.gradientbottom;
  bool gradientbottomCenter = appState.videoConfig.gradientbottomCenter;
  bool gradienttopCenter = appState.videoConfig.gradienttopCenter;
  bool gradientbottomwhite = appState.videoConfig.gradientbottomwhite;
  bool gradienttopwhite = appState.videoConfig.gradienttopwhite;

  final outputVideoPath =
      '$basePath/final/videoEdited_${appState.selectSurah}_${appState.fromAyah}_${appState.toAyah}_${random.nextInt(10000)}.mp4';

  if (!File(inputVideoPath).existsSync()) {
    throw Exception("📁 مسار الفيديو غير موجود: $inputVideoPath");
  }
  if (versesEV.isEmpty && imagePaths.isNotEmpty) {
    throw Exception("❗ توقيتات الآيات فارغة ولكن توجد صور.");
  }
  if (imagePaths.length != versesEV.length) {
    throw Exception("❗ عدد الصور يجب أن يتطابق مع عدد توقيتات الآيات.");
  }
  if (fadeEnabledText && fadeDuration <= 0) {
    throw Exception("❗ مدة التلاشي يجب أن تكون أكبر من صفر.");
  }

  // --- 1. إعداد الإدخالات ---
  List<String> inputs = ['-i', inputVideoPath];
  for (int i = 0; i < imagePaths.length; i++) {
    final start = versesEV[i]['time'] / 1000.0;
    final end = versesEV[i]['timeEnd'] / 1000.0;
    final duration = (end - start).clamp(0.1, double.maxFinite);
    inputs.addAll([
      '-loop',
      '1',
      '-t',
      duration.toStringAsFixed(3),
      '-i',
      imagePaths[i],
    ]);
  }

  String filterComplex = "";
  String imagePreparationFilters = "";
  String slideshowStreamForOverlay = "[synced_slideshow]";

  if (imagePaths.isNotEmpty) {
    String concatInputs = "";
    for (int i = 0; i < imagePaths.length; i++) {
      final start = versesEV[i]['time'] / 1000.0;
      final end = versesEV[i]['timeEnd'] / 1000.0;
      final duration = (end - start).clamp(0.1, double.maxFinite);
      final clipLabel = "[clip$i]";

      String fadeFilters = "";
      if (fadeEnabledText) {
        final safeFadeDuration = min(fadeDuration, duration / 2);
        final fadeOutStartImg = (duration - safeFadeDuration).clamp(
          0.0,
          duration,
        );
        fadeFilters =
            ",fade=t=in:st=0:d=$safeFadeDuration:alpha=1"
            ",fade=t=out:st=${fadeOutStartImg.toStringAsFixed(3)}:d=$safeFadeDuration:alpha=1";
      }

      imagePreparationFilters +=
          "[${i + 1}:v]scale=$width:$height,format=rgba$fadeFilters$clipLabel;";
      concatInputs += clipLabel;
    }
    imagePreparationFilters +=
        "$concatInputs concat=n=${imagePaths.length}:v=1:a=0[slideshow];";
    final slideshowStartTime = versesEV[0]['time'] / 1000.0;
    imagePreparationFilters +=
        "[slideshow]setpts=PTS-STARTPTS+${slideshowStartTime.toStringAsFixed(3)}/TB[synced_slideshow];";
  }

  // --- 3. إعداد فيديو الأساس ---
  if (blurEnabled) {
    filterComplex +=
        "[0:v]scale=$width:$height,format=yuva420p,boxblur=$blurValue[base];";
  } else {
    filterComplex += "[0:v]scale=$width:$height,format=yuva420p[base];";
  }

  // --- 4. إضافة تدرج أسود شفاف دائم ---
  final gradientHeightTop = gradienttopCenter
      ? (height / 2).round()
      : (height / 3).round();
  final gradientHeightBottom = gradientbottomCenter
      ? (height / 2).round()
      : (height / 3).round();
  var colorGradientTop = gradienttopwhite ? "white" : "black";
  var colorGradientBottom = gradientbottomwhite ? "white" : "black";

  /*color=white@1.0:s=300x200:d=1[mask_base];

[mask_base]format=rgba,geq=lum='255':a='
if(gte(X\,40)*lte(X\,260)*gte(Y\,30)*lte(Y\,170),
  255,
  if(gte(X\,30)*lt(X\,40)*gte(Y\,60)*lte(Y\,140),
    255,
    if(gte(Y\,30)*lt(Y\,40)*gte(X\,60)*lte(X\,260),
      255,
      if(lt(X\,40)*lt(Y\,40)*lte((X-40)*(X-40)+(Y-40)*(Y-40)\,900),
        255,
        if(lt(X\,40)*gte(Y\,170)*lte((X-40)*(X-40)+(Y-170)*(Y-170)\,900),
          255,
          if(gt(X\,260)*lt(Y\,40)*lte((X-260)*(X-260)+(Y-40)*(Y-40)\,900),
            255,
            if(gt(X\,260)*gte(Y\,170)*lte((X-260)*(X-260)+(Y-170)*(Y-170)\,900),
              255,
              0
            )
          )
        )
      )
    )
  )
)
'[mask];





[base]split=2[base_crop][base_overlay];
[base_crop]crop=300:200:50:50[cropped];
[cropped]boxblur=20:2[blurred_crop];

[blurred_crop][mask]alphamerge[blurred_rounded];
[base_overlay][blurred_rounded]overlay=50:50:format=auto[base22];
*/
  var basec = gradientbottom ? "base_gradient" : "base";
  filterComplex += gradientbottom
      ? '''
color=$colorGradientBottom@1.0:s=${width}x${gradientHeightBottom}:d=1[grad];
[grad]format=rgba,geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='255*(Y/H)'[alpha_grad];
[base][alpha_grad]overlay=0:main_h-${gradientHeightBottom - 1}:format=auto[base_gradient];
'''
      : "";

  filterComplex += gradienttop
      ? '''
color=$colorGradientTop@1.0:s=${width}x${gradientHeightTop}:d=1[grad1];
[grad1]format=rgba,geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='255*(1-Y/H)'[alpha_grad1];
[$basec][alpha_grad1]overlay=0:0:format=auto[base_gradient1];

'''
      : "";

  var baseic = gradientbottom && gradienttop
      ? "${basec}1"
      : gradienttop
      ? "${basec}1"
      : "base";
  String lastVideoStream = "[$baseic]";

  // --- 5. تلاشي للفيديو إن وُجد ---
  final videoDuration = appState.duration.inMilliseconds / 1000.0;
  final fadeOutStart = (videoDuration - fadeDuration).clamp(0.0, videoDuration);
  if (fadeEnabled) {
    final videoFadeIn = "fade=t=in:st=0:d=$fadeDuration:alpha=1";
    final videoFadeOut = "fade=t=out:st=$fadeOutStart:d=$fadeDuration:alpha=1";
    filterComplex += "$lastVideoStream$videoFadeIn,$videoFadeOut[base_faded];";
    lastVideoStream = "[base_faded]";
  } else {
    filterComplex += "$lastVideoStream copy[base_faded];";
    lastVideoStream = "[base_faded]";
  }

  // --- 6. لون إضافي فوق الفيديو إن كان مفعل ---
  if (enableColorVideo) {
    final alpha = valueColorVideo.clamp(0.0, 1.0);
    String colorString = colorVideo.value.toRadixString(16).padLeft(8, '0');
    colorString = '0x${colorString.substring(2)}'; // 0xRRGGBB

    filterComplex +=
        "color=$colorString@$alpha:s=${width}x$height[oc];$lastVideoStream[oc]overlay=shortest=1[base_colored];";
    lastVideoStream = "[base_colored]";
  } else {
    filterComplex += "$lastVideoStream copy[base_colored];";
    lastVideoStream = "[base_colored]";
  }

  // --- 7. دمج صور الآيات إن وُجدت ---
  if (imagePaths.isNotEmpty) {
    filterComplex += imagePreparationFilters;
    filterComplex +=
        "$lastVideoStream$slideshowStreamForOverlay overlay=x=(W-w)/2:y=(H-h)/2[final_v];";
  } else {
    filterComplex += "$lastVideoStream copy[final_v];";
  }

  // --- 8. أمر FFmpeg النهائي ---
  final command = [
    '-y',
    ...inputs,
    '-filter_complex',
    filterComplex,
    '-map',
    '[final_v]',
    '-map',
    '0:a?',
    '-c:v',
    'libx264',
    '-preset',
    'veryfast',
    '-crf',
    '20',
    '-b:v',
    '3000k',
    '-b:a',
    '128k',
    '-pix_fmt',
    'yuv420p',
    '-c:a',
    'copy',
    outputVideoPath,
  ];

  print("✅ FFmpeg Command:\n${command.join(' ')}");

  final session = await FFmpegKit.executeWithArguments(command);
  final returnCode = await session.getReturnCode();

  if (ReturnCode.isSuccess(returnCode)) {
    print("✅ نجح دمج الفيديو بنجاح!");
    return outputVideoPath;
  } else {
    final logsList = await session.getAllLogs();
    for (final log in logsList) {
      print("FF:${log.getMessage()}");
    }
    throw Exception('فشل في دمج الصور مع الفيديو. راجع سجلات FFmpeg.');
  }
}

Future<String> mergeVideoFiles(List<String> videoPaths) async {
  // الحصول على مسار التخزين الأساسي
  final basePath = await getAppStoragePath();
  // تحديد مسار ملف القائمة المؤقت
  final fileListPath = '$basePath/data/video/video_list.txt';
  // تحديد مسار الفيديو المدمج الناتج
  final mergedVideoPath = '$basePath/data/video/merged_video.mp4';

  // كتابة ملف القائمة الذي يحتوي على مسارات الفيديو (يجب أن يكون لكل سطر تنسيق file 'path')
  final fileList = File(fileListPath);
  final listContent = videoPaths
      .map((path) => "file ${_escapePath(path)}")
      .join('\n');
  await fileList.writeAsString(listContent);

  // بناء الأمر باستخدام concat demuxer من FFmpeg
  final command =
      "-y -f concat -safe 0 -i ${_escapePath(fileListPath)} -c copy ${_escapePath(mergedVideoPath)}";

  final session = await FFmpegKit.execute(command);
  final returnCode = await session.getReturnCode();
  if (ReturnCode.isSuccess(returnCode)) {
    return mergedVideoPath;
  } else {
    throw Exception(
      "فشل دمج ملفات الفيديو: ${await session.getFailStackTrace()}",
    );
  }
}
enum DownloadStatus { idle, downloading, completed, failed }

Future<String> downloadFile(String url, String fileName) async {
  final basePath = await getAppStoragePath();
  final file = File('$basePath/data/downloadedAudio/$fileName');


  if (file.existsSync()) {
    print("✅ الملف موجود مسبقًا");
    return file.path;
  }

  final dio = Dio();
  DownloadStatus status = DownloadStatus.downloading;
  print("⬇️ جاري التنزيل...");

  try {
    await dio.download(
      url,
      file.path,
      onReceiveProgress: (count, total) {
        if (total != -1) {
          final progress = (count / total * 100).toStringAsFixed(0);
          print("📥 $progress%");
        }
      },
    );

    status = DownloadStatus.completed;
    print("✅ تم التنزيل: ${file.path}");
    return file.path;
  } catch (e) {
    status = DownloadStatus.failed;
    throw Exception("❌ فشل التنزيل: $e");
  }
}
Future<List<String>> downloadAyatAudio(
  Map<int, String> ayatUrls,
  String reciter,
) async {
  List<String> audioPaths = [];
  for (var entry in ayatUrls.entries) {
    int surah = entry.key ~/ 1000;
    int ayah = entry.key % 1000;
    String path = await downloadFile(
      entry.value,
      'audio_${surah}_${ayah}_$reciter.mp3',
    );
    audioPaths.add(path);
  }
  return audioPaths;
}

Future<List<String>> generateQuranImages(
  Map<int, String> ayat,
  AppState appstate,
) async {
  List<String> imagePaths = [];
  for (var entry in ayat.entries) {
    int surah = entry.key ~/ 1000;
    int ayah = entry.key % 1000;
    String imagePath = await generateQuranImage(
      entry.value,
      surah,
      ayah,
      appstate,
      0,
      Directory(""),
    );
    imagePaths.add(imagePath);
  }
  return imagePaths;
}

Shadow myShad(TextSettingsModel mySettings, Offset o) {
  return Shadow(
    color: mySettings.colorStroke.withOpacity(mySettings.strokeOpacity),
    blurRadius: mySettings.strokeBlur,
    offset: o,
  );
}

Future<String> generateQuranImage(
  String text,
  int surah,
  int ayah,
  AppState appState,
  int pathint,
  Directory pathFolder,
) async {
  final random = Random();
  final basePath = await getAppStoragePath();
  var imagePath = '$basePath/data/image/quran_text_${surah}_$ayah.png';

  if (pathint == 0) {
    imagePath = '$basePath/data/image/quran_text_${surah}_$ayah.png';
  } else if (pathint == 1) {
    if (appState.ayahs.length > 1) {
      imagePath = '${pathFolder.path}/quran_image_${surah}_${ayah}_${random.nextInt(98989898)}.png';
    } else {
      imagePath = '$basePath/final/quran_image_${surah}_${ayah}_${random.nextInt(98989898)}.png';
    }
  }

  var index = appState.ayahsNum.indexOf(ayah);
  var mySettings = appState.applyAllTextSettings
      ? appState.textSettings
      : appState.ayahsModel[index];
  var config = appState.videoConfig;
  var size = config.resolution;
  var mySettingsTFS =
      appState.tafsersModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  var mySettingsRDR =
      appState.readerModel[appState.ayahsNum.indexOf(appState.selectAyah)];

  var path = appState.ayahsModel[index].backgroundImagePath;
  ui.Image? backgroundImage;
  if (path != "") {
    backgroundImage = await loadImageFromPath(path);
  }

  final recorder = PictureRecorder();
  final canvas = Canvas(
    recorder,
    Rect.fromLTWH(
      0,
      0,
      appState.videoConfig.resolution.width,
      appState.videoConfig.resolution.height,
    ),
  );

  if (backgroundImage != null) {
    Paint imagePaint = Paint()
      ..colorFilter = mySettings.enableColorFilter
          ? ColorFilter.mode(mySettings.imageColor, BlendMode.colorBurn)
          : null
      ..imageFilter = mySettings.enableBlur
          ? ui.ImageFilter.blur(
              sigmaX: mySettings.blurSigmaX,
              sigmaY: mySettings.blurSigmaY,
            )
          : null
      ..blendMode = mySettings.enableBlendMode
          ? mySettings.imageBlendMode
          : BlendMode.srcOver
      ..filterQuality = mySettings.imageFilterQuality
      ..maskFilter = mySettings.enableGlow
          ? MaskFilter.blur(mySettings.glowStyle, mySettings.glowIntensity)
          : null
      ..isAntiAlias = mySettings.enableAntiAlias;

    canvas.drawImageRect(
      backgroundImage,
      Rect.fromLTWH(
        0,
        0,
        backgroundImage.width.toDouble(),
        backgroundImage.height.toDouble(),
      ),
      Rect.fromLTWH(0, 0, size.width, size.height),
      imagePaint,
    );
  } else {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..color =
            mySettings.backgroundVideoPath != "" ||
                appState.videoEditFile.path != ""
                ? Colors.transparent
                :  Colors.transparent,
    );
  }
  if (surah != 1 && ayah == 1) {
    text = text.replaceAll("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ", "");
  }

  Paint imagePaint = Paint()
    ..colorFilter = mySettings.enableColorFilter
        ? ColorFilter.mode(mySettings.imageColor, BlendMode.colorBurn)
        : null
    ..imageFilter = mySettings.enableBlur
        ? ui.ImageFilter.blur(
            sigmaX: mySettings.blurSigmaX,
            sigmaY: mySettings.blurSigmaY,
          )
        : null
    ..blendMode = mySettings.enableBlendMode
        ? mySettings.imageBlendMode
        : BlendMode.srcOver
    ..filterQuality = mySettings.imageFilterQuality
    ..maskFilter = mySettings.enableGlow
        ? MaskFilter.blur(mySettings.glowStyle, mySettings.glowIntensity)
        : null
    ..isAntiAlias = mySettings.enableAntiAlias;

  if (backgroundImage != null) {
    canvas.drawImageRect(
      backgroundImage,
      Rect.fromLTWH(
        0,
        0,
        backgroundImage.width.toDouble(),
        backgroundImage.height.toDouble(),
      ),
      Rect.fromLTWH(0, 0, size.width, size.height),
      imagePaint,
    );
  } else {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..color =
            mySettings.backgroundVideoPath != "" ||
                appState.videoEditFile.path != ""
            ? Colors.transparent
            :  Colors.transparent,
    );
  }

  final textSpan = TextSpan(
    children: [
      if (mySettings.addQus)
        TextSpan(
          text: mySettings.qusStart, // القوس الأول
          style: TextStyle(
            fontSize: mySettings.fontSize,
            color: mySettings.textColor,
            fontFamily: mySettings.fontQus, // خط الأقواس
          ),
        ),

      // 🔹 النص مع حدود (باستخدام الظلال)
      TextSpan(
        text: text,
        style: TextStyle(
          fontSize: mySettings.fontSize,
          fontFamily: mySettings.fontFamily,
          color: mySettings.textColor, // اللون الأساسي
          shadows: [
            if (mySettings.addTextStroke) myShad(mySettings, Offset(-2, -2)),
            if (mySettings.addTextStroke) myShad(mySettings, Offset(2, -2)),
            if (mySettings.addTextStroke) myShad(mySettings, Offset(-2, 2)),
            if (mySettings.addTextStroke) myShad(mySettings, Offset(2, 2)),
            if (mySettings.addTextShadow)
              Shadow(
                color: mySettings.shadowColor.withOpacity(
                  mySettings.shadowOpacity,
                ),
                blurRadius: mySettings.shadowBlur,
                offset: Offset(
                  mySettings.shadowOffset.dx,
                  mySettings.shadowOffset.dy,
                ),
              ),
          ],
        ),
      ),

      if (mySettings.addQus)
        TextSpan(
          text: mySettings.qusEnd, // القوس الثاني
          style: TextStyle(
            fontSize: mySettings.fontSize,
            color: mySettings.textColor,
            fontFamily: mySettings.fontQus, // خط الأقواس
          ),
        ),

      if (mySettings.addNumAyah)
        TextSpan(
          text: convertToHindiNumbers(appState.ayahs[index].ayah.toString()),
          style: TextStyle(
            fontSize: mySettings.sizeNumAyah,
            fontFamily: mySettings.fontNumAyah,
            color: mySettings.colorNumAyah,
          ),
        ),
    ],
  );

  final textSpanTFS = TextSpan(
    text: mySettingsTFS.nameTafser
        ? "${appState.selectedNametafser}:${mySettingsTFS.interpretation}"
        : mySettingsTFS.interpretation,
    style: TextStyle(
      fontSize: mySettingsTFS.fontSize,
      color: mySettingsTFS.textColor,
      fontFamily: mySettingsTFS.fontFamily,
      shadows: mySettingsTFS.addTafserShadow
          ? [
              Shadow(
                color: mySettingsTFS.shadowColor.withOpacity(
                  mySettingsTFS.shadowOpacity,
                ),
                blurRadius: mySettingsTFS.shadowBlur,
                offset: Offset(
                  mySettingsTFS.shadowOffset.dx,
                  mySettingsTFS.shadowOffset.dy,
                ),
              ),
            ]
          : null,
    ),
  );
  String surahName = mySettingsRDR.nameSurah
      ? "سورة ${surahs[appState.selectSurah - 1]["name"]}"
      : "";

  String readerName = mySettingsRDR.nameReader
      ? " بصوت: ${appState.selectedNameReciter == "" ? "لم تحدد قارئ" : appState.selectedNameReciter}"
      : "";

  String ayahRange = mySettingsRDR.numAyahts
      ? " الآيات ${appState.selectAyah}-${appState.toAyah}"
      : "";

  String finalText = "$surahName$readerName$ayahRange";

  final textSpanRDR = TextSpan(
    text: finalText,
    style: TextStyle(
      fontSize: mySettingsRDR.fontSize,
      color: mySettingsRDR.textColor,
      fontFamily: mySettingsRDR.fontFamily,
      shadows: mySettingsRDR.addReaderShadow
          ? [
              Shadow(
                color: mySettingsRDR.shadowColor.withOpacity(
                  mySettingsRDR.shadowOpacity,
                ),
                blurRadius: mySettingsRDR.shadowBlur,
                offset: Offset(
                  mySettingsRDR.shadowOffset.dx,
                  mySettingsRDR.shadowOffset.dy,
                ),
              ),
            ]
          : null,
    ),
  );
  final textPainter = TextPainter(
    text: textSpan,
    textDirection: TextDirection.rtl,
    textAlign: TextAlign.center,
  );
  final textPainterTFS = TextPainter(
    text: textSpanTFS,
    textDirection: TextDirection.rtl,
    textAlign: TextAlign.center,
  );
  final textPainterRDR = TextPainter(
    text: textSpanRDR,
    textDirection: TextDirection.rtl,
    textAlign: TextAlign.center,
  );

  textPainter.layout(maxWidth: config.resolution.width - config.textPadding);
  Offset offset = Offset(
    (config.resolution.width - textPainter.width) / 2,
    (config.resolution.height - textPainter.height) / 2,
  );
  //   ///  hg TODO gg
  // // بعد textPainter.layout(...)
  //   final textSize = textPainter.size;
  //   final double padding = 16.0; // مسافة بين النص وحدود المستطيل
  //
  // // حساب موقع المستطيل حسب offset النص
  //   final rectOffset = Offset(
  //     offset.dx - padding,
  //     offset.dy - padding,
  //   );
  //
  //   final rectSize = Size(
  //     textSize.width + padding * 2,
  //     textSize.height + padding * 2,
  //   );
  //
  // // رسم المستطيل الأسود بشفافية 0.7 وحواف دائرية 20
  //   final rectPaint = Paint()
  //     ..color = Colors.black
  //     ..style = PaintingStyle.fill;
  //
  //   final rrect = RRect.fromRectAndRadius(
  //     rectOffset & rectSize,
  //     Radius.circular(20),
  //   );
  //
  //   canvas.drawRRect(rrect, rectPaint);
  //
  // // بعدين نرسم النص فوق المستطيل
  //   textPainter.paint(canvas, offset);
  // ///  hg TODO gg
  textPainterTFS.layout(
    maxWidth: config.resolution.width - config.textPadding * 2,
  );
  Offset offsetTFS = Offset(
    (config.resolution.width - textPainter.width) / 1,
    (config.resolution.height - textPainter.height) / 1.3,
  );

  textPainterRDR.layout(
    maxWidth: config.resolution.width - config.textPadding * 2,
  );
  Offset offsetRDR = Offset(
    (config.resolution.width - textPainter.width) / 1,
    (config.resolution.height - textPainter.height) / 5,
  );

  if (mySettings.centerText) {
    offset = Offset(
      (config.resolution.width - textPainter.width) / 2,
      (config.resolution.height - textPainter.height) / 2,
    );
  } else {
    offset = Offset(mySettings.position.dx, mySettings.position.dy);
  }

  if (mySettingsTFS.centerTafser) {
    offsetTFS = Offset(
      15,
      (config.resolution.height - textPainterTFS.height) / 1.5,
    );
  } else {
    offsetTFS = Offset(mySettingsTFS.position.dx, mySettingsTFS.position.dy);
  }

  if (mySettingsRDR.centerReader) {
    offsetRDR = Offset(config.resolution.width / 2.8, 0);
  } else {
    offsetRDR = Offset(mySettingsRDR.position.dx, mySettingsRDR.position.dy);
  }

  textPainter.paint(canvas, offset);

  if (mySettings.addTafser) {
    textPainterTFS.paint(canvas, offsetTFS);
  }

  if (mySettings.addTitle) {
    textPainterRDR.paint(canvas, offsetRDR);
  }

  final image = await recorder.endRecording().toImage(
    config.resolution.width.toInt(),
    config.resolution.height.toInt(),
  );
  final byteData = await image.toByteData(format: ImageByteFormat.png);
  await File(imagePath).writeAsBytes(byteData!.buffer.asUint8List());
  return imagePath;
}

// لإنتاج الرقم العشوائي

Future<List<String>> createQuranVideosWithoutAudio({
  required List<String> imagePaths,
  List<String>? audioPaths,
  Map<String, String> ayatUrls = const {},
  required AppState appState,
}) async {
  final config = appState.videoConfig;
  final basePath = await getAppStoragePath();
  final random = Random().nextInt(1000);
  List<String> videoPaths = [];

  for (int i = 0; i < imagePaths.length; i++) {
    final imagePath = imagePaths[i];
    var audioPath = audioPaths![i];

    final duration = await _getAudioDuration(audioPath);

    var mySettings = appState.applyAllTextSettings
        ? appState.textSettings
        : appState.ayahsModel[i];
    final inputVideoBackground = (appState.ayahsModel.length > i)
        ? mySettings.backgroundVideoPath
        : '';

    // بناء أوامر الإدخال
    List<String> inputCommands = [];
    // إدخال الصورة (يتم تكرارها لمدة مدة الصوت)
    inputCommands.addAll([
      '-loop',
      '1',
      '-t',
      duration.toString(),
      '-i',
      _escapePath(imagePath),
    ]);

    // إذا كان فيديو الخلفية موجودًا
    final hasBackground = inputVideoBackground.isNotEmpty;
    if (hasBackground) {
      inputCommands.addAll(['-i', _escapePath(inputVideoBackground)]);
    }

    // بناء filter_complex
    String filterComplex = "";
    final fadeDuration = config.fadeDuration.inSeconds.toDouble();
    final fadeOutStart = (duration - fadeDuration).clamp(0, duration);
    if (hasBackground) {
      // معالجة الصورة الأمامية
      String imageFilter =
         // "[0:v]colorkey=0x000000:0.5:0.2,"
          "scale=${config.resolution.width}:${config.resolution.height},format=rgba";

      if (config.fadeEnabled && config.fadeEnabledText) {
        imageFilter +=
            ",fade=t=in:st=0:d=$fadeDuration:alpha=1,"
            "fade=t=out:st=$fadeOutStart:d=$fadeDuration:alpha=1";
      }

      imageFilter += "[vimg];";

      // معالجة فيديو الخلفية مع إضافة التلاشي
      String bgFilter =
          "[1:v]trim=duration=$duration,scale=w=${config.resolution.width}:h=${config.resolution.height}:force_original_aspect_ratio=2,crop=${config.resolution.width}:${config.resolution.height},setpts=PTS-STARTPTS";

      if (config.fadeEnabled && config.fadeEnabledVideo) {
        bgFilter +=
            ",fade=t=in:st=0:d=$fadeDuration,"
            "fade=t=out:st=$fadeOutStart:d=$fadeDuration";
      }

      if (config.blurEffectEnabled) {
        bgFilter +=
            ",boxblur=${config.blurEffectValue}:3:enable='between(t,0,$duration)'"; // تفعيل خلال المدة كاملة
      }
      bgFilter += "[bg];";

      // عملية الدمج
      String overlayFilter = "[bg][vimg]overlay=shortest=1:format=auto[vout]";
      filterComplex = imageFilter + bgFilter + overlayFilter;
    } else {
      // بدون خلفية
      //colorkey=0x000000:0.5:0.2,
      // بدون فيديو خلفي: استخدام الصورة فقط
      filterComplex =
          "[0:v]scale=${config.resolution.width}:${config.resolution.height}";
      if (config.fadeEnabled) {
        filterComplex +=
            ",fade=t=in:st=0:d=$fadeDuration,fade=t=out:st=$fadeOutStart:d=$fadeDuration";
      }
      filterComplex += "[vout]";
    }

    // تحديد ملف الفيديو الناتج للآية الحالية
    final ayahVideoPath =
        '$basePath/data/video/${config.outputFileName}_${random}_${i}_no_audio.mp4';
    videoPaths.add(ayahVideoPath);

    // بناء الأمر النهائي باستخدام قائمة من الأجزاء ثم دمجها في سلسلة واحدة

    final command = [
      '-y',
      ...inputCommands,
      '-filter_complex',
      "\"$filterComplex\"",
      '-map',
      '[vout]',
      '-metadata',
      'title=${config.outputFileName}_${random}_$i',
      '-c:v',
      'libx264',
      '-b:v',
      '${config.biteVideo.toInt()}M  -maxrate 5M -bufsize 10M',
      '-pix_fmt',
      'yuv420p',
      '-r',
      '30',
      ayahVideoPath,
    ].join(' ');
      print(command);
      print("✅ FFmpeg Command:\n$command");

    final session = await FFmpegKit.execute(command);
    final returnCode = await session.getReturnCode();
    if (!ReturnCode.isSuccess(returnCode)) {
      throw Exception(
        'فشل إنشاء الفيديو للآية رقم $i: ${await session.getFailStackTrace()}',
      );
    }
  }

  return videoPaths;
}

Future<double> _getAudioDuration(String audioPath) async {
  final session = await FFprobeKit.getMediaInformation(audioPath);
  final info = session.getMediaInformation();
  final duration = double.tryParse(info?.getDuration() ?? '');
  if (duration == null || duration <= 0) {
    throw Exception('مدة الصوت غير صالحة للملف: $audioPath');
  }
  return duration;
}

/// دالة لتأمين (escaping) مسار الملف بحيث يُمكن استخدامه في أمر FFmpeg
String _escapePath(String path) => "'${path.replaceAll("'", "'\\''")}'";

Future<String> mergeAudioFiles(
  List<String> audioPaths,
  int pathint,
  AppState appState,
) async {
  final downloadPath = await getExternalStoragePath();
  final basePath = await getAppStoragePath();
  final random = Random();
  final randomNumber = random.nextInt(1000); // يمكن تعديل النطاق حسب الحاجة
  var mergedAudioPath =
      '$basePath/data/audio/merged_audio${appState.selectSurah}_${appState.ayahs.length}.mp3';
  if (pathint == 0) {
    mergedAudioPath =
        '$basePath/data/audio/merged_audio${appState.selectSurah}_${appState.ayahs.length}.mp3';
  } else if (pathint == 1) {
    mergedAudioPath =
        '$basePath/final/audio_${appState.selectSurah}_${appState.fromAyah}_${appState.toAyah}_${appState.selectedReciter}_$randomNumber.mp3';
  }

  if (audioPaths.isEmpty) {
    throw Exception("لا يوجد ملفات صوتية لدمجها.");
  }

  final fileListPath = '$downloadPath/audio_list.txt';
  final fileList = File(fileListPath);
  String fileContent = audioPaths.map((path) => "file '$path'").join("\n");
  await fileList.writeAsString(fileContent);

  final command = "-y -f concat -safe 0 -i '$fileListPath'  '$mergedAudioPath'";

  final session = await FFmpegKit.execute(command);
  final returnCode = await session.getReturnCode();

  if (ReturnCode.isSuccess(returnCode)) {
    return mergedAudioPath;
  } else {
    throw Exception('فشل دمج الصوتيات: ${await session.getFailStackTrace()}');
  }
}

Future<String> addAudioToVideo(
  String videoPath,
  String audioPath,
  AppState appState,
) async {
  final basePath = await getAppStoragePath(); // توليد رقم عشوائي
  final random = Random();
  final randomNumber = random.nextInt(1000); // يمكن تعديل النطاق حسب الحاجة
  String re = "";
  if (appState.selectedReciter == "") {
    re = "ar.you";
  } else {
    re = appState.selectedReciter;
  }
  final finalVideoPath =
      '$basePath/final/Quranvideo_${appState.selectSurah}_${appState.fromAyah}_${appState.toAyah}_${re}_$randomNumber.mp4';
  final command =
      """
    -y -i '$videoPath' -i '$audioPath' -c:v copy -c:a aac -strict experimental -shortest '$finalVideoPath'
  """
          .replaceAll(RegExp(r'\s+'), ' ');

  final session = await FFmpegKit.execute(command);
  final returnCode = await session.getReturnCode();

  if (ReturnCode.isSuccess(returnCode)) {
    return finalVideoPath;
  } else {
    throw Exception(
      'فشل إضافة الصوت إلى الفيديو: ${await session.getFailStackTrace()}',
    );
  }
}
