import 'dart:async';

import 'package:flutter/cupertino.dart';

import 'package:flutter/material.dart';

import 'package:videoquran/Model/SurahModel.dart'; // Assuming this path is correct

import 'package:videoquran/Model/readerNameSettingsModel.dart'; // Corrected import for ReaderNameSettingsModel

import 'package:videoquran/Model/tafserSettingsModel.dart'; // Assuming this path is correct

import 'package:videoquran/Model/textSettingsModel.dart'; // Assuming this path is correct

import 'package:videoquran/service/services.dart'; // Assuming this path is correct

import 'package:video_player/video_player.dart';

import 'package:provider/provider.dart'; // Import the provider package

import '../../service/AppState.dart'; // Assuming this path is correct

import 'dart:ui' as ui;

import '../../service/apis.dart'; // Assuming this path is correct

// Global list of surahs (assuming it's defined elsewhere, e.g., in apis.dart or SurahModel.dart)

// For demonstration, I'll define a dummy one here.

// Viewportet is now a StatefulWidget to manage the currently displayed Ayah

class Viewportet extends StatefulWidget {
  final Future<Ayah?> Function(int, int) fetchAyahText;

  Viewportet({super.key, required this.fetchAyahText});

  @override
  State<Viewportet> createState() => _ViewportetState();
}

class _ViewportetState extends State<Viewportet> {
  Ayah? _currentAyah; // Holds the currently displayed Ayah

  bool _isLoadingAyah = false; // To show loading indicator for ayah text

  double _opacity = 1.0;

  Timer? _fadeTimer;

  bool _isMounted = true;

  @override
  void initState() {
    super.initState();

    _isMounted = true;

    _loadAyah();

    final appState = context.read<AppState>();

    if (appState.videoConfig.fadeEnabled) {
      _fadeTimer = Timer.periodic(
        Duration(seconds: appState.videoConfig.fadeDuration.inSeconds * 2),
        (_) {
          if (!_isMounted) return;

          setState(() {
            _opacity = _opacity == 1.0 ? 0.0 : 1.0;
          });
        },
      );
    }
  }

  @override
  void dispose() {
    _isMounted = false;

    _fadeTimer?.cancel();

    super.dispose();
  }

  @override
  void didUpdateWidget(covariant Viewportet oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Listen for changes in selectAyah from AppState to trigger new ayah load

    // We use context.read here to avoid _ViewportetState rebuilding when other AppState properties change
    final appState = context.watch<AppState>();

    if (appState.videoConfig.fadeEnabled && appState.playViewPort) {
      _startFadeTimer(appState); // شغّل التايمر
    } else {
      _fadeTimer?.cancel(); // طفي التايمر إذا انطفت الخاصية
    }
  }

  void _startFadeTimer(AppState appState) {
    _fadeTimer?.cancel(); // إلغاء التايمر القديم
    _fadeTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted) return;

      setState(() {
        _opacity = _opacity == 1.0 ? 0.0 : 1.0;
      });
    });
  }

  // This method will be called to fetch and update the current ayah

  Future<void> _loadAyah() async {
    if (_isLoadingAyah) return; // Prevent multiple simultaneous fetches

    if (mounted) {
      setState(() {
        _isLoadingAyah = true; // Set loading state
      });
    }

    final appState = context
        .read<AppState>(); // Use read to get current state without subscribing

    Ayah? fetchedAyah;

    try {
      if (appState.ayahsNum.isNotEmpty &&
          appState.ayahs.isNotEmpty &&
          appState.ayahsNum.contains(appState.selectAyah)) {
        // String a="";
        // for(int i = 0; i < appState.ayahs.length-1; i++){
        //   var  s = await widget.fetchAyahText(
        //     appState.ayahs[appState.ayahsNum[i]].surah,
        //
        //     appState.ayahs[appState.ayahsNum[i]].ayah,
        //   );
        //   a+=s!.text+" ${appState.ayahsNum[i]} ";
        //
        // }
        // fetchedAyah= Ayah(surah: 1, ayah: 1, text: "${a}");


        fetchedAyah = await widget.fetchAyahText(
          appState.ayahs[appState.ayahsNum.indexOf(appState.selectAyah)].surah,

          appState.ayahs[appState.ayahsNum.indexOf(appState.selectAyah)].ayah,
        );
      } else {
        fetchedAyah = Ayah(
          surah: 1,
          ayah: 1,
          text: "الرجاء تحديد آية",
        ); // Default if data is missing
      }
    } catch (e) {
      print("Error fetching Ayah: $e");

      fetchedAyah = Ayah(surah: 1, ayah: 1, text: "خطأ في جلب النص: $e");
    } finally {
      if (mounted) {
        setState(() {
          _currentAyah = fetchedAyah;

          _isLoadingAyah = false; // Clear loading state
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch for changes in AppState to trigger a new load

    final appState = context.watch<AppState>();

    // ================== FIX: Reload on Surah Change ==================

    // This callback checks if the currently displayed ayah matches the one selected in the app state.

    // If the surah or ayah number is different, it triggers a reload.

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isLoadingAyah)
        return; // Don't trigger a new load if one is already in progress.

      // Determine the target surah for the currently selected ayah from the playlist.

      // The playlist (`appState.ayahs`) is the source of truth for what to play.

      int? targetSurah;

      if (appState.ayahs.isNotEmpty &&
          appState.ayahsNum.isNotEmpty &&
          appState.ayahsNum.contains(appState.selectAyah)) {
        final index = appState.ayahsNum.indexOf(appState.selectAyah);

        if (index < appState.ayahs.length) {
          targetSurah = appState.ayahs[index].surah;
        }
      }

      // A reload is needed if:

      // 1. No ayah is currently displayed (_currentAyah is null).

      // 2. The surah of the displayed ayah doesn't match the target surah.

      // 3. The number of the displayed ayah doesn't match the target number.

      final bool needsReload =
          _currentAyah == null ||
          (targetSurah != null && _currentAyah!.surah != targetSurah) ||
          _currentAyah!.ayah != appState.selectAyah;

      if (needsReload) {
        _loadAyah();
      }
    });

    // =================================================================

    // Display loading indicator if ayah is being fetched for the first time or if it's explicitly loading

    if (_currentAyah == null || _isLoadingAyah) {
      return Center(
        child: Container(
          color: Colors.black, // Or a more visually appealing background

          child: const CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    // If _currentAyah is still null after initial load attempt, show an error/placeholder

    if (_currentAyah == null) {
      return const Center(child: Text('خطأ: لم يتم تحميل الآية.'));
    }

    return appState.videoConfig.fadeEnabled && appState.playViewPort
        ? Container(
            color: appState
                .ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)]
                .backColor,

            child: AnimatedOpacity(
              opacity: _opacity,
              duration: Duration(
                seconds: appState.videoConfig.fadeDuration.inSeconds,
              ),
              child: _AyahDisplay(ayah: _currentAyah!),
            ),
          )
        : _AyahDisplay(ayah: _currentAyah!);
  }
}

class _AyahDisplay extends StatefulWidget {
  final Ayah ayah; // Ayah is now passed directly

  _AyahDisplay({required this.ayah});

  @override
  _AyahDisplayState createState() => _AyahDisplayState();
}

class _AyahDisplayState extends State<_AyahDisplay> {
  ui.Image? _backgroundImage;

  static final Map<String, ui.Image> _imageCache = {}; // Image cache

  @override
  void initState() {
    super.initState();

    _loadBackgroundImage();
  }

  @override
  void didUpdateWidget(covariant _AyahDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Reload background image if the path changes

    if (widget.ayah.surah != oldWidget.ayah.surah ||
        widget.ayah.ayah != oldWidget.ayah.ayah) {
      _loadBackgroundImage();
    }
  }

  Future<void> _loadBackgroundImage() async {
    final appState = context
        .read<AppState>(); // Use read to avoid rebuilding _AyahDisplayState

    // Ensure ayahsModel and ayahsNum are valid before accessing

    if (appState.ayahsModel.isEmpty ||
        appState.ayahsNum.isEmpty ||
        !appState.ayahsNum.contains(appState.selectAyah)) {
      if (mounted) {
        setState(() {
          _backgroundImage = null;
        });
      }

      return;
    }

    var mySettings =
        appState.ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)];

    if (mySettings.backgroundImagePath.isNotEmpty) {
      String backgroundImagePath = mySettings.backgroundImagePath;

      if (_imageCache.containsKey(backgroundImagePath)) {
        if (mounted) {
          setState(() {
            _backgroundImage = _imageCache[backgroundImagePath];
          });
        }

        return;
      }

      try {
        ui.Image image = await loadImageFromPath(backgroundImagePath);

        _imageCache[backgroundImagePath] = image;

        if (mounted) {
          // Check if the widget is still in the tree before calling setState

          setState(() {
            _backgroundImage = image;
          });
        }
      } catch (e) {
        print("فشل تحميل الصورة: $e");

        if (mounted) {
          setState(() {
            _backgroundImage = null; // Clear image on error
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _backgroundImage = null; // No image, ensure state is updated
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch for relevant AppState changes

    final appState = context.watch<AppState>();

    // Ensure ayahsModel and ayahsNum are valid before accessing

    if (appState.ayahsModel.isEmpty ||
        appState.ayahsNum.isEmpty ||
        !appState.ayahsNum.contains(appState.selectAyah)) {
      // Handle case where settings are not yet loaded or ayah is not found

      return const Center(child: Text('جاري تحميل الإعدادات...'));
    }

    final currentAyahSettings =
        appState.ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)];

    final videoPath = currentAyahSettings.backgroundVideoPath;

    final videoEditFilePath = appState.videoEditFile.path;
    final videoController = appState.videoController;
    final videoConfig = appState.videoConfig;
    final bool hasVideoBackground =
        videoPath.isNotEmpty || videoEditFilePath.isNotEmpty;
    // final bool isVideoPlaying = videoController?.value.isPlaying ?? false; // Not directly used for rendering decision here
    Widget videoPlayerWidget = SizedBox(
      width: videoConfig.resolution.width,
      height: videoConfig.resolution.height,
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: videoController?.value.size.width ?? 0,
          height: videoController?.value.size.height ?? 0,
          child: videoController != null && videoController.value.isInitialized
              ? appState.videoConfig.enableColorVideo
                    ? Stack(
                        children: [
                          VideoPlayer(videoController),
                          Container(
                            color: appState.videoConfig.videoColor.withOpacity(
                              appState.videoConfig.valueColorVideo,
                            ),
                          ),
                        ],
                      )
                    : VideoPlayer(videoController)
              : Container(
                  color: Colors.black,
                ), // Placeholder while video initializes
        ),
      ),
    );
    if (videoConfig.blurEffectEnabled) {
      videoPlayerWidget = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: videoConfig.blurEffectValue,
          sigmaY: videoConfig.blurEffectValue,
        ),
        child: videoPlayerWidget,
      );
    }
    return Container(
      child:
          hasVideoBackground &&
              videoController != null &&
              videoController.value.isInitialized
          ? GestureDetector(
              onLongPress: () {
                if (appState.menu_edit == 2 && !appState.showFirstMenu) {
                  appState.menu_edit_click(2);

                  appState.showFirstMenuChange(true);
                } else {
                  appState.menu_edit_click(2);

                  appState.changeBT(0);

                  appState.showFirstMenuChange(false);
                }
              },

              onTap: () {
                if (appState.menu_edit == 1 && !appState.showFirstMenu) {
                  appState.changeBT(0);

                  appState.menu_edit_click(1);

                  appState.showFirstMenuChange(true);
                } else if (!appState.showFirstMenu) {
                  appState.showFirstMenuChange(true);
                } else {
                  appState.changeBT(0);

                  appState.menu_edit_click(1);

                  appState.showFirstMenuChange(false);
                }
              },

              onDoubleTap: () {
                if (videoController.value.isPlaying) {
                  videoController.pause();

                  if (appState.mySelectPRO == TypeProject.edit) {
                  } else {
                    videoController.setVolume(0);
                  }

                  // Assuming this is desired on pause
                } else {
                  videoController.play();

                  if (appState.mySelectPRO == TypeProject.edit) {
                  } else {
                    videoController.setVolume(0);
                  } // Assuming this is desired on play
                }

                setState(() {}); // Trigger rebuild to update play/pause state
              },

              child: Stack(
                children: [
                  videoPlayerWidget,

                  CustomPaint(
                    willChange: true,
                    size: videoConfig.resolution,
                    painter: _AyahPainter(
                      text: _processText(widget.ayah),
                      appState:
                          appState, // Pass the appState for settings access within painter
                      backgroundImage: _backgroundImage,
                    ),
                  ),
                ],
              ),
            )
          : GestureDetector(
              onLongPress: () {
                if (appState.menu_edit == 2 && !appState.showFirstMenu) {
                  appState.menu_edit_click(2);

                  appState.showFirstMenuChange(true);
                } else {
                  appState.menu_edit_click(2);

                  appState.showFirstMenuChange(false);
                }
              },

              onTap: () {
                if (appState.menu_edit == 1 && !appState.showFirstMenu) {
                  appState.changeBT(0);

                  appState.menu_edit_click(1);

                  appState.showFirstMenuChange(true);
                } else if (!appState.showFirstMenu) {
                  appState.showFirstMenuChange(true);
                } else {
                  appState.changeBT(0);

                  appState.menu_edit_click(1);

                  appState.showFirstMenuChange(false);
                }
              },

              child: CustomPaint(
                willChange: true,

                size: videoConfig.resolution,

                painter: _AyahPainter(
                  text: _processText(widget.ayah),

                  appState:
                      appState, // Pass the appState for settings access within painter

                  backgroundImage: _backgroundImage,
                ),
              ),
            ),
    );
  }

  String _processText(Ayah ayah) {
    // Check if ayah.surah and ayah.ayah are valid to avoid out-of-bounds access

    if (ayah.surah != 1 && ayah.ayah == 1) {
      return ayah.text.replaceAll("بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ", "");
    } else {
      return ayah.text;
    }
  }
}

class _AyahPainter extends CustomPainter {
  final String text;

  final AppState appState; // Keep AppState here to access all settings

  final ui.Image? backgroundImage;

  _AyahPainter({
    required this.text,

    required this.appState,

    this.backgroundImage,
  });

  Shadow myShad(TextSettingsModel mySettings, Offset o) {
    return Shadow(
      color: mySettings.colorStroke.withOpacity(mySettings.strokeOpacity),

      blurRadius: mySettings.strokeBlur,

      offset: o,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Ensure index is valid to prevent errors
    // ✨ FIX: Clip the canvas to prevent any drawing outside the designated area.
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final int index = appState.ayahsNum.contains(appState.selectAyah)
        ? appState.ayahsNum.indexOf(appState.selectAyah)
        : 0; // Default to 0 or handle error appropriately

    final mySettings = appState.applyAllTextSettings
        ? appState.textSettings
        : (appState.ayahsModel.isNotEmpty
              ? appState.ayahsModel[index]
              : TextSettingsModel()); // Provide default if empty

    final mySettingsTFS = appState.tafsersModel.isNotEmpty
        ? appState.tafsersModel[index]
        : TafserSettingsModel();

    final mySettingsRDR = appState.readerModel.isNotEmpty
        ? appState.readerModel[index]
        : ReaderNameSettingsModel(); // Using ReaderNameSettingsModel

    final config = appState.videoConfig;

    Paint imagePaint = Paint()
      ..colorFilter = mySettings.enableColorFilter
          ? ColorFilter.mode(mySettings.imageColor, mySettings.imageBlendMode)
          : null
      ..imageFilter = mySettings.enableBlur
          ? ui.ImageFilter.blur(
              sigmaX: mySettings.blurSigmaX,
              sigmaY: mySettings.blurSigmaY,
            )
          : null
      ..blendMode = mySettings.enableBlendMode
          ? mySettings.imageBlendMode
          : BlendMode.srcATop
      ..filterQuality = mySettings.imageFilterQuality
      ..maskFilter = mySettings.enableGlow
          ? MaskFilter.blur(mySettings.glowStyle, mySettings.glowIntensity)
          : null
      ..isAntiAlias = mySettings.enableAntiAlias;

    if (backgroundImage != null) {
      canvas.drawImageRect(
        backgroundImage!,

        Rect.fromLTWH(
          0,
          0,
          backgroundImage!.width.toDouble(),

          backgroundImage!.height.toDouble(),
        ),

        Rect.fromLTWH(0, 0, size.width, size.height),

        imagePaint,
      );
    } else {
      // Determine background color based on video presence

      final bool hasVideoBackground =
          appState.ayahsModel.isNotEmpty &&
          appState.ayahsNum.contains(appState.selectAyah) &&
          (appState.ayahsModel[index].backgroundVideoPath.isNotEmpty ||
              appState.videoEditFile.path.isNotEmpty);

      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height),

        Paint()
          ..color = hasVideoBackground
              ? Colors.transparent
              : mySettings.backColor,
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
              if (mySettings.addTextStroke)
                myShad(mySettings, const Offset(-2, -2)),

              if (mySettings.addTextStroke)
                myShad(mySettings, const Offset(2, -2)),

              if (mySettings.addTextStroke)
                myShad(mySettings, const Offset(-2, 2)),

              if (mySettings.addTextStroke)
                myShad(mySettings, const Offset(2, 2)),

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

        if (mySettings.addNumAyah &&
            appState.ayahs.isNotEmpty &&
            index < appState.ayahs.length)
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

    String surahName =
        (mySettingsRDR.nameSurah &&
            appState.selectSurah > 0 &&
            appState.selectSurah <= surahs.length)
        ? "سورة ${surahs[appState.selectSurah - 1]["name"]}"
        : "";

    String readerName = mySettingsRDR.nameReader
        ? " بصوت: ${appState.selectedNameReciter.isEmpty ? "لم تحدد قارئ" : appState.selectedNameReciter}"
        : "";

    // ================== FIX 1: Use fromAyah for the range ==================

    // The original code used appState.selectAyah, which is the currently playing verse.

    // This has been changed to appState.fromAyah to correctly show the selected range.

    String ayahRange = mySettingsRDR.numAyahts
        ? " الآيات ${appState.fromAyah}-${appState.toAyah}"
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

    // ================== FIX 2: Corrected positioning and painting logic ==================

    // The previous logic for positioning text was buggy and used incorrect dimensions.

    // This new logic correctly calculates the position for each text element.

    // --- Layout Painters ---

    final textPainter = TextPainter(
      text: textSpan,

      textDirection: TextDirection.rtl,

      textAlign: TextAlign.center,
    );

    textPainter.layout(maxWidth: size.width - (config.textPadding * 2));

    final textPainterTFS = TextPainter(
      text: textSpanTFS,

      textDirection: TextDirection.rtl,

      textAlign: TextAlign.center,
    );

    textPainterTFS.layout(maxWidth: size.width - (config.textPadding * 2));

    final textPainterRDR = TextPainter(
      text: textSpanRDR,

      textDirection: TextDirection.rtl,

      textAlign: TextAlign.center,
    );

    textPainterRDR.layout(maxWidth: size.width - (config.textPadding * 2));

    // --- Position and Paint Main Ayah Text ---

    Offset offset;

    if (mySettings.centerText) {
      offset = Offset(
        (size.width - textPainter.width) / 2,

        (size.height - textPainter.height) / 2,
      );
    } else {
      offset = Offset(mySettings.position.dx, mySettings.position.dy);
    }

    textPainter.paint(canvas, offset);

    // --- Position and Paint Tafsir Text ---

    if (mySettings.addTafser) {
      Offset offsetTFS;

      if (mySettingsTFS.centerTafser) {
        // Center horizontally and position below the main Ayah text

        offsetTFS = Offset(
          (size.width - textPainterTFS.width) / 2,

          offset.dy + textPainter.height + 15, // 15px padding below
        );
      } else {
        offsetTFS = Offset(
          mySettingsTFS.position.dx,
          mySettingsTFS.position.dy,
        );
      }

      textPainterTFS.paint(canvas, offsetTFS);
    }

    // --- Position and Paint Surah/Reader Title Text ---

    if (mySettings.addTitle) {
      Offset offsetRDR;

      if (mySettingsRDR.centerReader) {
        // Center horizontally and position above the main Ayah text

        // A reasonable default y position.

        double yPos = (offset.dy > 50)
            ? offset.dy - textPainterRDR.height - 15
            : 20;

        offsetRDR = Offset((size.width - textPainterRDR.width) / 2, yPos);
      } else {
        offsetRDR = Offset(
          mySettingsRDR.position.dx,
          mySettingsRDR.position.dy,
        );
      }

      textPainterRDR.paint(canvas, offsetRDR);
    }
  }

  @override
  bool shouldRepaint(covariant _AyahPainter oldDelegate) {
    // Get current and old AppState instances

    final AppState currentAppState = appState;

    final AppState oldAppState = oldDelegate.appState;

    // Determine current and old indices for settings models

    final int currentIndex =
        currentAppState.ayahsNum.contains(currentAppState.selectAyah)
        ? currentAppState.ayahsNum.indexOf(currentAppState.selectAyah)
        : 0;

    final int oldIndex = oldAppState.ayahsNum.contains(oldAppState.selectAyah)
        ? oldAppState.ayahsNum.indexOf(oldAppState.selectAyah)
        : 0;

    // Get current and old settings models, providing defaults if lists are empty

    final TextSettingsModel currentAyahSettings =
        currentAppState.applyAllTextSettings
        ? currentAppState.textSettings
        : (currentAppState.ayahsModel.isNotEmpty &&
                  currentIndex < currentAppState.ayahsModel.length
              ? currentAppState.ayahsModel[currentIndex]
              : TextSettingsModel());

    final TextSettingsModel oldAyahSettings = oldAppState.applyAllTextSettings
        ? oldAppState.textSettings
        : (oldAppState.ayahsModel.isNotEmpty &&
                  oldIndex < oldAppState.ayahsModel.length
              ? oldAppState.ayahsModel[oldIndex]
              : TextSettingsModel());

    final TafserSettingsModel currentTafserSettings =
        currentAppState.tafsersModel.isNotEmpty &&
            currentIndex < currentAppState.tafsersModel.length
        ? currentAppState.tafsersModel[currentIndex]
        : TafserSettingsModel();

    final TafserSettingsModel oldTafserSettings =
        oldAppState.tafsersModel.isNotEmpty &&
            oldIndex < oldAppState.tafsersModel.length
        ? oldAppState.tafsersModel[oldIndex]
        : TafserSettingsModel();

    final ReaderNameSettingsModel currentReaderSettings =
        currentAppState.readerModel.isNotEmpty &&
            currentIndex < currentAppState.readerModel.length
        ? currentAppState.readerModel[currentIndex]
        : ReaderNameSettingsModel();

    final ReaderNameSettingsModel oldReaderSettings =
        oldAppState.readerModel.isNotEmpty &&
            oldIndex < oldAppState.readerModel.length
        ? oldAppState.readerModel[oldIndex]
        : ReaderNameSettingsModel();

    // Compare properties that affect painting

    return oldDelegate.text != text ||
        oldAppState.selectAyah != currentAppState.selectAyah ||
        oldAppState.selectSurah != currentAppState.selectSurah ||
        oldAppState.toAyah != currentAppState.toAyah ||
        oldAppState.fromAyah != currentAppState.fromAyah ||
        oldAppState.applyAllTextSettings !=
            currentAppState.applyAllTextSettings ||
        oldDelegate.backgroundImage != backgroundImage ||
        // Compare TextSettingsModel properties
        currentAyahSettings.addQus != oldAyahSettings.addQus ||
        currentAyahSettings.qusStart != oldAyahSettings.qusStart ||
        currentAyahSettings.qusEnd != oldAyahSettings.qusEnd ||
        currentAyahSettings.fontSize != oldAyahSettings.fontSize ||
        currentAyahSettings.textColor != oldAyahSettings.textColor ||
        currentAyahSettings.fontQus != oldAyahSettings.fontQus ||
        currentAyahSettings.fontFamily != oldAyahSettings.fontFamily ||
        currentAyahSettings.addTextStroke != oldAyahSettings.addTextStroke ||
        currentAyahSettings.colorStroke != oldAyahSettings.colorStroke ||
        currentAyahSettings.strokeOpacity != oldAyahSettings.strokeOpacity ||
        currentAyahSettings.strokeBlur != oldAyahSettings.strokeBlur ||
        currentAyahSettings.addTextShadow != oldAyahSettings.addTextShadow ||
        currentAyahSettings.shadowColor != oldAyahSettings.shadowColor ||
        currentAyahSettings.shadowOpacity != oldAyahSettings.shadowOpacity ||
        currentAyahSettings.shadowBlur != oldAyahSettings.shadowBlur ||
        currentAyahSettings.shadowOffset != oldAyahSettings.shadowOffset ||
        currentAyahSettings.addNumAyah != oldAyahSettings.addNumAyah ||
        currentAyahSettings.sizeNumAyah != oldAyahSettings.sizeNumAyah ||
        currentAyahSettings.fontNumAyah != oldAyahSettings.fontNumAyah ||
        currentAyahSettings.colorNumAyah != oldAyahSettings.colorNumAyah ||
        currentAyahSettings.centerText != oldAyahSettings.centerText ||
        currentAyahSettings.position != oldAyahSettings.position ||
        currentAyahSettings.backgroundImagePath !=
            oldAyahSettings.backgroundImagePath ||
        currentAyahSettings.backColor != oldAyahSettings.backColor ||
        currentAyahSettings.enableColorFilter !=
            oldAyahSettings.enableColorFilter ||
        currentAyahSettings.imageColor != oldAyahSettings.imageColor ||
        currentAyahSettings.imageBlendMode != oldAyahSettings.imageBlendMode ||
        currentAyahSettings.enableBlur != oldAyahSettings.enableBlur ||
        currentAyahSettings.blurSigmaX != oldAyahSettings.blurSigmaX ||
        currentAyahSettings.blurSigmaY != oldAyahSettings.blurSigmaY ||
        currentAyahSettings.enableBlendMode !=
            oldAyahSettings.enableBlendMode ||
        currentAyahSettings.imageFilterQuality !=
            oldAyahSettings.imageFilterQuality ||
        currentAyahSettings.enableGlow != oldAyahSettings.enableGlow ||
        currentAyahSettings.glowStyle != oldAyahSettings.glowStyle ||
        currentAyahSettings.glowIntensity != oldAyahSettings.glowIntensity ||
        currentAyahSettings.enableAntiAlias !=
            oldAyahSettings.enableAntiAlias ||
        // Compare TafserSettingsModel properties
        currentTafserSettings.nameTafser != oldTafserSettings.nameTafser ||
        currentTafserSettings.interpretation !=
            oldTafserSettings.interpretation ||
        currentTafserSettings.fontSize != oldTafserSettings.fontSize ||
        currentTafserSettings.textColor != oldTafserSettings.textColor ||
        currentTafserSettings.fontFamily != oldTafserSettings.fontFamily ||
        currentTafserSettings.addTafserShadow !=
            oldTafserSettings.addTafserShadow ||
        currentTafserSettings.shadowColor != oldTafserSettings.shadowColor ||
        currentTafserSettings.shadowOpacity !=
            oldTafserSettings.shadowOpacity ||
        currentTafserSettings.shadowBlur != oldTafserSettings.shadowBlur ||
        currentTafserSettings.shadowOffset != oldTafserSettings.shadowOffset ||
        currentTafserSettings.centerTafser != oldTafserSettings.centerTafser ||
        currentTafserSettings.position != oldTafserSettings.position ||
        // Compare ReaderNameSettingsModel properties
        currentReaderSettings.nameSurah != oldReaderSettings.nameSurah ||
        currentReaderSettings.nameReader != oldReaderSettings.nameReader ||
        currentReaderSettings.numAyahts != oldReaderSettings.numAyahts ||
        currentReaderSettings.fontSize != oldReaderSettings.fontSize ||
        currentReaderSettings.textColor != oldReaderSettings.textColor ||
        currentReaderSettings.fontFamily != oldReaderSettings.fontFamily ||
        currentReaderSettings.addReaderShadow !=
            oldReaderSettings.addReaderShadow ||
        currentReaderSettings.shadowColor != oldReaderSettings.shadowColor ||
        currentReaderSettings.shadowOpacity !=
            oldReaderSettings.shadowOpacity ||
        currentReaderSettings.shadowBlur != oldReaderSettings.shadowBlur ||
        currentReaderSettings.shadowOffset != oldReaderSettings.shadowOffset ||
        currentReaderSettings.centerReader != oldReaderSettings.centerReader ||
        currentReaderSettings.position != oldReaderSettings.position ||
        // Compare VideoConfig properties
        oldAppState.videoConfig.resolution !=
            currentAppState.videoConfig.resolution ||
        oldAppState.videoConfig.textPadding !=
            currentAppState.videoConfig.textPadding ||
        oldAppState.videoConfig.blurEffectEnabled !=
            currentAppState.videoConfig.blurEffectEnabled ||
        oldAppState.videoConfig.blurEffectValue !=
            currentAppState.videoConfig.blurEffectValue ||
        // Compare video paths
        (currentAppState.ayahsModel.isNotEmpty &&
                    currentIndex < currentAppState.ayahsModel.length
                ? currentAppState.ayahsModel[currentIndex].backgroundVideoPath
                : '') !=
            (oldAppState.ayahsModel.isNotEmpty &&
                    oldIndex < currentAppState.ayahsModel.length
                ? oldAppState.ayahsModel[oldIndex].backgroundVideoPath
                : '') ||
        oldAppState.videoEditFile.path != currentAppState.videoEditFile.path;
  }
}
