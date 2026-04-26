import 'dart:async';
import 'dart:io';
import 'dart:ui'; // Required for ImageFilter

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
//import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:just_audio/just_audio.dart';

import 'package:videoquran/Model/SurahModel.dart';
import 'package:videoquran/UI/screens/videoPlayerScreen.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/AyahsEdit.dart';
import 'package:videoquran/UI/widgets/ViewPort.dart';
import 'package:videoquran/UI/widgets/glassyContainer.dart';
import 'package:videoquran/UI/widgets/menu_edits.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:videoquran/service/apis.dart';
import 'package:videoquran/service/services.dart';

import 'package:provider/provider.dart';

import '../../UX/progressAyah.dart';

class Editpage extends StatefulWidget {
  const Editpage({
    super.key,
    required this.audioPlayer,
    required this.mode,
    required this.appState,
  });
  final TypeProject mode;
  final AudioPlayer audioPlayer;
  final AppState appState;
  @override
  State<Editpage> createState() => _EditpageState();
}

class _EditpageState extends State<Editpage> {
  final ValueNotifier<double> progressNotifier = ValueNotifier<double>(0.0);
  final ValueNotifier<Map<String, String>> progressItemsNotifier =
      ValueNotifier<Map<String, String>>({});
  final ScrollController _scrollController = ScrollController();

  bool isProcessing = false;
  bool isCancelled = false;

 // final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
   //   FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
   // _initializeNotifications();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    progressNotifier.dispose();
    progressItemsNotifier.dispose();
    super.dispose();
  }

  // void _initializeNotifications() {
  //   const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  //   const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  //   flutterLocalNotificationsPlugin.initialize(initializationSettings);
  // }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _GlassyAppBar(
          title: "سورة ${surahs[appState.selectSurah - 1]["name"]}",
          subtitle: "الآيات ${appState.fromAyah}-${appState.toAyah}",
          isProcessing: isProcessing,
          onGenerate: _processVideo,
          onCancel: () => setState(() => isCancelled = true),
          appState: appState,
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Main content viewport
            AnimatedAlign(
              alignment: Alignment(
                0,
                appState.showMenuEdit && !appState.showFirstMenu ? -1.5 : -0.5,
              ),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
                    return const SizedBox();
                  }
                  return Container(
                    width: constraints.maxWidth * 0.9,
                    height: constraints.maxHeight * 0.7,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      clipBehavior: Clip.hardEdge,
                      child: Viewportet(
                        fetchAyahText: (surah, ayah) async =>
                            await fetchAyah(surah, ayah),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Bottom editing menu
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: MenuEdits(audioPlayer: widget.audioPlayer),
            ),
            // Progress overlay
            if (isProcessing) _buildProgressOverlay(context,appState),
          ],
        ),
      ),
    );
  }

  void updateProgressItem(
      String key,
      String status, {
        bool isCompleted = false,
      }) {
    final newItems = Map<String, String>.from(progressItemsNotifier.value);
    newItems[key] = status; // No need for manual prefixes
    progressItemsNotifier.value = newItems;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // void _initializeNotifications() {
  //   const AndroidInitializationSettings initializationSettingsAndroid =
  //       AndroidInitializationSettings('@mipmap/ic_launcher');
  //   const InitializationSettings initializationSettings =
  //       InitializationSettings(android: initializationSettingsAndroid);
  //   flutterLocalNotificationsPlugin.initialize(initializationSettings);
  // }
  //
  // Future<void> showNotification(String message) async {
  //   const AndroidNotificationDetails androidPlatformChannelSpecifics =
  //       AndroidNotificationDetails(
  //         'video_channel',
  //         'Video Processing',
  //         importance: Importance.high,
  //         priority: Priority.high,
  //       );
  //
  //   AppState appState = widget.appState;
  //   const NotificationDetails platformChannelSpecifics = NotificationDetails(
  //     android: androidPlatformChannelSpecifics,
  //   );
  //   await flutterLocalNotificationsPlugin.show(
  //     0,
  //     appState.mySelectPRO == TypeProject.video
  //         ? 'إنشاء الفيديو'
  //         : appState.mySelectPRO == TypeProject.photos
  //         ? 'إنشاء الصور'
  //         : appState.mySelectPRO == TypeProject.audio
  //         ? 'إنشاء الصوتيات'
  //         : appState.mySelectPRO == TypeProject.myAudio
  //         ? 'إنشاء صوتي'
  //         : appState.mySelectPRO == TypeProject.edit
  //         ? ' تعديل الفيديوهات'
  //         : "يوجد خطا",
  //     message,
  //     platformChannelSpecifics,
  //   );
  // }

  Future<void> _processVideo() async {
    setState(() {
      isProcessing = true;
      isCancelled = false;
      progressNotifier.value = 0.0;
      progressItemsNotifier.value = {};
    });

    final appState = Provider.of<AppState>(context, listen: false);
    switch (appState.mySelectPRO) {
      case TypeProject.video:
        await generateVideo();
        break;
      case TypeProject.photos:
        await generateOnlyPhotos();
        break;
      case TypeProject.audio:
        await generateAudio();
        break;
      case TypeProject.myAudio:
        await generateMyAudio();
        break;
      case TypeProject.edit:
        await generateEditVideo(appState);
        break;
      case TypeProject.pro:
        null;
        break;
    }
  }
  Future<void> generateVideo() async {
    isCancelled = false;
    const int totalSteps = 3;
    int currentStep = 0;
    progressItemsNotifier.value = {};

    void updateProgress() => progressNotifier.value = currentStep / totalSteps;

    final appState = Provider.of<AppState>(context, listen: false);
    final String reciter = appState.selectedReciter;

    List<String> imagePaths = [];
    List<String> audioPaths = [];

    try {
      currentStep = 1;
      updateProgress();
      updateProgressItem("audio", "بدء تنزيل الملفات الصوتية");

      for (int ayah = 0; ayah < appState.ayahs.length; ayah++) {
        print("${appState.ayahs.length}");
        print(ayah);
        if (isCancelled) throw Exception("تم الإيقاف بواسطة المستخدم");

        final ayahKey = "audio_$ayah";
        if (ayah == -10) {
          updateProgressItem(ayahKey, "جارٍ تنزيل آية البسملة");
        } else {
          updateProgressItem(ayahKey, "جارٍ تنزيل الآية $ayah");
        }

        String? audioUrl = await getUrlAudio(
          appState.ayahs[ayah].surah,
          appState.ayahs[ayah].ayah,
          reciter,
        );
        if (audioUrl != null) {
          String audioPath = await downloadFile(
            audioUrl,
            'audio_${appState.ayahs[ayah].surah}_${appState.ayahs[ayah].ayah}_$reciter.mp3',
          );
          audioPaths.add(audioPath);
          if (ayah == 0) {
            updateProgressItem(
              ayahKey,
              "تم تنزيل آية البسملة",
              isCompleted: true,
            );
          } else {
            updateProgressItem(
              ayahKey,
              "تم تنزيل الآية $ayah",
              isCompleted: true,
            );
          }
        }
      }
      updateProgressItem(
        "audio",
        "تم تنزيل جميع الملفات الصوتية",
        isCompleted: true,
      );

      currentStep = 2;
      updateProgress();
      updateProgressItem("images", "بدء إنشاء الصور");

      for (int ayah = 0; ayah < appState.ayahs.length; ayah++) {
        if (isCancelled) throw Exception("تم الإيقاف بواسطة المستخدم");

        final ayahKey = "image_$ayah";
        if (ayah == 0) {
          updateProgressItem(ayahKey, "جارٍ إنشاء صورة آية البسملة");
        } else {
          updateProgressItem(ayahKey, "جارٍ إنشاء صورة الآية $ayah");
        }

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
          imagePaths.add(generatedImagePath);
          if (ayah == 0) {
            updateProgressItem(
              ayahKey,
              "تم إنشاء صورة آية البسملة",
              isCompleted: true,
            );
          } else {
            updateProgressItem(
              ayahKey,
              "تم إنشاء صورة الآية $ayah",
              isCompleted: true,
            );
          }
        }
      }
      updateProgressItem("images", "تم إنشاء جميع الصور", isCompleted: true);

      currentStep = 3;
      updateProgress();
      updateProgressItem("video", "بدء تجميع الفيديو النهائي");

      if (imagePaths.isNotEmpty && audioPaths.isNotEmpty) {
        updateProgressItem("videos", "جارٍ إنشاء مقاطع الفيديو الفردية");
        List<String> videoPaths = await createQuranVideosWithoutAudio(
          imagePaths: imagePaths,
          audioPaths: audioPaths,
          appState: appState,
        );
        updateProgressItem(
          "videos",
          "تم إنشاء مقاطع الفيديو الفردية",
          isCompleted: true,
        );

        String videoPathFinal;
        if (videoPaths.length > 1) {
          updateProgressItem("merge", "جارٍ دمج مقاطع الفيديو");
          videoPathFinal = await mergeVideoFiles(videoPaths);
          updateProgressItem(
            "merge",
            "تم دمج مقاطع الفيديو",
            isCompleted: true,
          );
        } else {
          videoPathFinal = videoPaths.first;
        }

        updateProgressItem("audio_merge", "جارٍ دمج الملفات الصوتية");
        String mergedAudioPath = await mergeAudioFiles(audioPaths, 0, appState);
        updateProgressItem(
          "audio_merge",
          "تم دمج الملفات الصوتية",
          isCompleted: true,
        );

        updateProgressItem("final", "جارٍ إضافة الصوت إلى الفيديو");
        String finalVideoPath = await addAudioToVideo(
          videoPathFinal,
          mergedAudioPath,
          appState,
        );
        updateProgressItem(
          "final",
          "تم إضافة الصوت إلى الفيديو",
          isCompleted: true,
        );

        if (!isCancelled) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  VideoPlayerScreen(videoPath: finalVideoPath,appState: appState,),
            ),
          );
          if (appState.showNotifitoEnd) {
            // await showNotification("تم الإنشاء بنجاح!");
          }
          updateProgressItem("video", "تم الإنشاء بنجاح!", isCompleted: true);
          audioPaths= [];
        }
      }
    } catch (e) {
      updateProgressItem(
        "error",
        "حدث خطأ: ${e.toString().replaceAll("Exception: ", "")}",
      );
      if (appState.showNotifitoEnd) {
        //   await showNotification("فشل الإنشاء: ${e.toString().replaceAll("Exception: ", "")}",);
      }
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> generateOnlyPhotos() async {
    isCancelled = false;
    const int totalSteps = 1;
    int currentStep = 0;
    progressItemsNotifier.value = {};
    void updateProgress() => progressNotifier.value = currentStep / totalSteps;
    final appState = Provider.of<AppState>(context, listen: false);
    List<String> imagePaths = [];

    try {
      updateProgress();
      currentStep = 1;
      updateProgress();
      updateProgressItem("images", "بدء إنشاء الصور");
      final basePath = await getAppStoragePath();
      final random = DateTime.now().millisecondsSinceEpoch;
      var folderPhoto = Directory('$basePath/final/images_${appState.selectSurah}_${appState.fromAyah}_${appState.toAyah}_$random',);
      if( appState.ayahs.length>1) {
        folderPhoto = await Directory(
          '$basePath/final/images_${appState.selectSurah}_${appState
              .fromAyah}_${appState.toAyah}_$random',
        ).create(recursive: true);
      };
      for (int ayah = 0; ayah < appState.ayahs.length; ayah++) {
        if (isCancelled) throw Exception("تم الإيقاف بواسطة المستخدم");

        final ayahKey = "image_$ayah";
        if (ayah == 0) {
          updateProgressItem(ayahKey, "جارٍ إنشاء صورة آية البسملة");
        } else {
          updateProgressItem(ayahKey, "جارٍ إنشاء صورة الآية $ayah");
        }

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
            1,
            folderPhoto,
          );
          imagePaths.add(generatedImagePath);
          if (ayah == 0) {
            updateProgressItem(
              ayahKey,
              "تم إنشاء صورة آية البسملة",
              isCompleted: true,
            );
          } else {
            updateProgressItem(
              ayahKey,
              "تم إنشاء صورة الآية $ayah",
              isCompleted: true,
            );
          }
        }
      }
      updateProgressItem("images", "تم إنشاء جميع الصور", isCompleted: true);

      if (!isCancelled) {
        if (appState.showNotifitoEnd) {
          //    await showNotification("تم الإنشاء بنجاح!");
        }
        updateProgressItem("photo", "تم الإنشاء بنجاح!", isCompleted: true);
      }
    } catch (e) {
      updateProgressItem(
        "error",
        "حدث خطأ: ${e.toString().replaceAll("Exception: ", "")}",
      );
      if (appState.showNotifitoEnd) {
        //  await showNotification("فشل الإنشاء: ${e.toString().replaceAll("Exception: ", "")}",);
      }
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> generateAudio() async {
    isCancelled = false;
    const int totalSteps = 2;
    int currentStep = 0;
    progressItemsNotifier.value = {};

    void updateProgress() => progressNotifier.value = currentStep / totalSteps;

    final appState = Provider.of<AppState>(context, listen: false);
    final String reciter = appState.selectedReciter;

    List<String> audioPaths = [];

    try {
      currentStep = 1;
      updateProgress();
      updateProgressItem("audio", "بدء تنزيل الملفات الصوتية");

      for (int ayah = 0; ayah < appState.ayahs.length; ayah++) {
        if (isCancelled) throw Exception("تم الإيقاف بواسطة المستخدم");

        final ayahKey = "audio_$ayah";
        if (ayah == 0) {
          updateProgressItem(ayahKey, "جارٍ تنزيل آية البسملة");
        } else {
          updateProgressItem(ayahKey, "جارٍ تنزيل الآية $ayah");
        }

        String? audioUrl = await getUrlAudio(
          appState.ayahs[ayah].surah,
          appState.ayahs[ayah].ayah,
          reciter,
        );
        if (audioUrl != null) {
          String audioPath = await downloadFile(
            audioUrl,
            'audio_${appState.ayahs[ayah].surah}_${appState.ayahs[ayah].ayah}_$reciter.mp3',
          );

          audioPaths.add(audioPath);
          if (ayah == 0) {
            updateProgressItem(
              ayahKey,
              "تم تنزيل آية البسملة",
              isCompleted: true,
            );
          } else {
            updateProgressItem(
              ayahKey,
              "تم تنزيل الآية $ayah",
              isCompleted: true,
            );
          }
        }
      }
      updateProgressItem(
        "audio",
        "تم تنزيل جميع الملفات الصوتية",
        isCompleted: true,
      );

      currentStep = 2;
      updateProgress();
      updateProgressItem("audio", "بدء تجميع الصوتية النهائي");

      updateProgressItem("audio_merge", "جارٍ دمج الملفات الصوتية");
      String mergedAudioPath = await mergeAudioFiles(audioPaths, 1, appState);
      updateProgressItem(
        "audio_merge",
        "تم دمج الملفات الصوتية",
        isCompleted: true,
      );
      if (!isCancelled) {
        if (appState.showNotifitoEnd) {
          //  await showNotification("تم الإنشاء بنجاح!");
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  VideoPlayerScreen(videoPath: mergedAudioPath,appState: appState,),
            ),
          );
        }
        updateProgressItem("audio", "تم الإنشاء بنجاح!", isCompleted: true);
      }
    } catch (e) {
      updateProgressItem(
        "error",
        "حدث خطأ: ${e.toString().replaceAll("Exception: ", "")}",
      );
      if (appState.showNotifitoEnd) {
        //await showNotification(
        //    "فشل الإنشاء: ${e.toString().replaceAll("Exception: ", "")}",
        //);
      }
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> generateMyAudio() async {
    isCancelled = false;
    const int totalSteps = 3;
    int currentStep = 0;
    progressItemsNotifier.value = {};

    void updateProgress() => progressNotifier.value = currentStep / totalSteps;
    final appState = Provider.of<AppState>(context, listen: false);

    List<String> imagePaths = [];

    try {
      currentStep = 1;
      updateProgress();
      updateProgressItem("images", "بدء إنشاء الصور");

      for (int ayah = 0; ayah < appState.ayahs.length; ayah++) {
        if (isCancelled) throw Exception("تم الإيقاف بواسطة المستخدم");

        final ayahKey = "image_$ayah";
        if (ayah == 0) {
          updateProgressItem(ayahKey, "جارٍ إنشاء صورة آية البسملة");
        } else {
          updateProgressItem(ayahKey, "جارٍ إنشاء صورة الآية $ayah");
        }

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
          imagePaths.add(generatedImagePath);
          if (ayah == 0) {
            updateProgressItem(
              ayahKey,
              "تم إنشاء صورة آية البسملة",
              isCompleted: true,
            );
          } else {
            updateProgressItem(
              ayahKey,
              "تم إنشاء صورة الآية $ayah",
              isCompleted: true,
            );
          }
        }
      }
      updateProgressItem("images", "تم إنشاء جميع الصور", isCompleted: true);

      currentStep = 3;
      updateProgress();
      updateProgressItem("video", "بدء تجميع الفيديو النهائي");

      if (imagePaths.isNotEmpty && appState.audioPathsRe.isNotEmpty) {
        updateProgressItem("videos", "جارٍ إنشاء مقاطع الفيديو الفردية");
        List<String> videoPaths = await createQuranVideosWithoutAudio(
          imagePaths: imagePaths,
          audioPaths: appState.audioPathsRe,
          appState: appState,
        );
        updateProgressItem(
          "videos",
          "تم إنشاء مقاطع الفيديو الفردية",
          isCompleted: true,
        );

        String videoPathFinal;
        if (videoPaths.length > 1) {
          updateProgressItem("merge", "جارٍ دمج مقاطع الفيديو");
          videoPathFinal = await mergeVideoFiles(videoPaths);
          updateProgressItem(
            "merge",
            "تم دمج مقاطع الفيديو",
            isCompleted: true,
          );
        } else {
          videoPathFinal = videoPaths.first;
        }

        updateProgressItem("audio_merge", "جارٍ دمج الملفات الصوتية");
        String mergedAudioPath = await mergeAudioFiles(
          appState.audioPathsRe,
          0,
          appState,
        );
        updateProgressItem(
          "audio_merge",
          "تم دمج الملفات الصوتية",
          isCompleted: true,
        );

        updateProgressItem("final", "جارٍ إضافة الصوت إلى الفيديو");
        String finalVideoPath = await addAudioToVideo(
          videoPathFinal,
          mergedAudioPath,
          appState,
        );
        updateProgressItem(
          "final",
          "تم إضافة الصوت إلى الفيديو",
          isCompleted: true,
        );

        if (!isCancelled) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  VideoPlayerScreen(videoPath: finalVideoPath,appState: appState,),
            ),
          );
          if (appState.showNotifitoEnd) {
            //await showNotification("تم الإنشاء بنجاح!");
          }
          updateProgressItem("video", "تم الإنشاء بنجاح!", isCompleted: true);
          appState.clearAudioPath();
        }
      }
    } catch (e) {
      updateProgressItem(
        "error",
        "حدث خطأ: ${e.toString().replaceAll("Exception: ", "")}",
      );
      if (appState.showNotifitoEnd) {
        // await showNotification("فشل الإنشاء: ${e.toString().replaceAll("Exception: ", "")}",);
      }
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Future<void> generateEditVideo(AppState appState) async {
    isCancelled = false;
    const int totalSteps = 3;
    int currentStep = 0;
    progressItemsNotifier.value = {};

    void updateProgress() => progressNotifier.value = currentStep / totalSteps;

    List<String> imagePaths = [];

    try {
      currentStep = 1;
      updateProgress();
      updateProgressItem("images", "بدء إنشاء الصور");

      for (int ayahIndex = 0; ayahIndex < appState.ayahs.length; ayahIndex++) {
        if (isCancelled) throw Exception("تم الإيقاف بواسطة المستخدم");

        final ayahKey = "image_$ayahIndex";
        if (ayahIndex == 0) {
          updateProgressItem(ayahKey, "جارٍ إنشاء صورة آية البسملة");
        } else {
          updateProgressItem(ayahKey, "جارٍ إنشاء صورة الآية ${ayahIndex + 1}");
        }

        Ayah? ayahData = await fetchAyah(
          appState.ayahs[ayahIndex].surah,
          appState.ayahs[ayahIndex].ayah,
        );

        int ayahNum = appState.ayahs[ayahIndex].ayah;
        int tafserIndex = appState.ayahsNum.indexOf(ayahNum);
        if (appState.tafsersModel[tafserIndex].interpretation == "") {
          var tafserText = await getTafser(
            appState.ayahs[ayahIndex].surah,
            ayahNum,
            appState.selectedIDtafser,
          );
          var tafser = appState.tafsersModel[tafserIndex];
          tafser.interpretation = tafserText;
          appState.updateTafserSettings(tafser);
        }

        if (ayahData != null) {
          String generatedImagePath = await generateQuranImage(
            ayahData.text,
            appState.ayahs[ayahIndex].surah,
            appState.ayahs[ayahIndex].ayah,
            appState,
            0,
            Directory(""),
          );
          imagePaths.add(generatedImagePath);
          if (ayahIndex == 0) {
            updateProgressItem(
              ayahKey,
              "تم إنشاء صورة آية البسملة",
              isCompleted: true,
            );
          } else {
            updateProgressItem(
              ayahKey,
              "تم إنشاء صورة الآية ${ayahIndex + 1}",
              isCompleted: true,
            );
          }
        }
      }

      updateProgressItem("images", "تم إنشاء جميع الصور", isCompleted: true);

      currentStep = 2;
      updateProgress();
      updateProgressItem("video", "بدء تجميع الفيديو النهائي");

      var pathout = await addImagesToVideo(
        appState: appState,
        inputVideoPath: appState.videoEditFile.path,
        imagePaths: imagePaths,
        versesEV: appState.versesEV,
        videoConfig: appState.videoConfig,
      );

      currentStep = 3;
      updateProgress();
      updateProgressItem(
        "complete",
        "تم إنشاء الفيديو بنجاح",
        isCompleted: true,
      );
      if (!isCancelled) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPlayerScreen(videoPath: pathout,appState: appState,),
          ),
        );
        if (appState.showNotifitoEnd) {
          //  await showNotification("تم الإنشاء بنجاح!");
        }
        updateProgressItem("video", "تم الإنشاء بنجاح!", isCompleted: true);
      }
    } catch (e) {
      final errorStr = e.toString().replaceAll("Exception: ", "");
      updateProgressItem("error", "حدث خطأ: $errorStr");
      print("فشل الإنشاء: $errorStr");
      if (appState.showNotifitoEnd) {
        //   await showNotification("فشل الإنشاء: $errorStr");
      }
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  Widget _buildProgressOverlay(BuildContext context,AppState appState) {
    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          color: Colors.black.withOpacity(0.5),
          child: Center(child: _buildProgressSection(context,appState)),
        ),
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context,AppState appState) {
    final theme = Theme.of(context);
    return GlassyContainer(
      blur: appState.blurUIS,
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'جاري الإنشاء...',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              ValueListenableBuilder<double>(
                valueListenable: progressNotifier,
                builder: (context, value, _) => Text(
                  '${(value * 100).toStringAsFixed(0)}%',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder<double>(
            valueListenable: progressNotifier,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 12,
                backgroundColor: theme.colorScheme.onSurface.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'سجل التنفيذ:',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 150),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ValueListenableBuilder<Map<String, String>>(
              valueListenable: progressItemsNotifier,
              builder: (context, items, _) => ListView.builder(
                controller: _scrollController,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final key = items.keys.elementAt(index);
                  final status = items[key]!;
                  final isCompleted = status.contains("تم");

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        isCompleted
                            ? Icon(
                                CupertinoIcons.check_mark_circled_solid,
                                color: Colors.green.shade400,
                                size: 18,
                              )
                            : SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(status, style: theme.textTheme.bodySmall),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final bool isProcessing;
  final VoidCallback onGenerate;
  final VoidCallback onCancel;
  final AppState appState;

  const _GlassyAppBar({
    required this.title,
    required this.subtitle,
    required this.isProcessing,
    required this.onGenerate,
    required this.onCancel,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: appState.blurUIS, sigmaY: appState.blurUIS),
        child: Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor.withOpacity(0.75),
            border: Border(
              bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading:  IconButton(
              icon: const Icon(CupertinoIcons.back),
              onPressed: () => Navigator.maybePop(context),
              tooltip: 'رجوع',
            ),
            title: GestureDetector(
              onTap: () {
                if (appState.menu_edit != 0 && appState.showFirstMenu) {
                  showDialog(
                    context: context,
                    builder: (__) {
                      return Dialog(
                        backgroundColor: Colors.transparent,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: GlassyContainer(
                           blur: appState.blurUIS,
                              child:  AyahsEdit()),
                        ),
                      );
                    },
                  );
                } else if (appState.showFirstMenu) {
                  showDialog(
                    context: context,
                    builder: (__) {
                      return Dialog(
                        backgroundColor: Colors.transparent,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: GlassyContainer(
                              blur: 0,
                              child: AyahsEdit()),
                        ),
                      );
                    },
                  );
                } else if (appState.menu_edit != 0) {
                  showDialog(
                    context: context,
                    builder: (__) {
                      return Dialog(
                        backgroundColor: Colors.transparent,
                        child: Directionality(
                          textDirection: TextDirection.rtl,

                          child: GlassyContainer(
                              blur: 0,
                              child: AyahsEdit()),
                        ),
                      );
                    },
                  );
                }
              },
              child:  Row(
                spacing: 10.0,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                CircleAvatar(
                         backgroundColor:     appState.selectedNameReciter.split(" ").last==""?
              Colors.yellowAccent.shade700:null,
                    child:FittedBox(
                    child: Padding(padding: EdgeInsets.all(2.0),child:  Text('${appState.selectedNameReciter.split(" ").last==""?
                    "لم تحدد قارئ":appState.selectedNameReciter.split(" ").last}',

                    style: TextStyle(
                      color:    appState.selectedNameReciter.split(" ").last==""?
                      Colors.black87.withAlpha(150):null
                      ,)
                    )))),



                Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              )],),
            ),
            actions: [
              TextButton(
                onPressed: isProcessing ? onCancel : onGenerate,
                child: Text(
                  isProcessing ? "إيقاف" : "إنشاء",
                  style: TextStyle(
                    color: isProcessing
                        ? Colors.red.shade400
                        : theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
