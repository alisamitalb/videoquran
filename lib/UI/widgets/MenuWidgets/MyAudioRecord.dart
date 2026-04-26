import 'dart:io'; // <-- استيراد dart:io للتعامل مع حذف الملفات
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:videoquran/service/services.dart';
import 'package:record/record.dart';

import "package:path/path.dart" as p;
import 'package:just_audio/just_audio.dart';

class MyAudioRecord extends StatefulWidget {
  final AppState appState;
  const MyAudioRecord({super.key, required this.appState});

  @override
  State<MyAudioRecord> createState() => _MyAudioRecordState();
}

class _MyAudioRecordState extends State<MyAudioRecord> {
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isRecording = false;
  String? _currentlyRecordingKey;

  bool _isPlaying = false;
  String? _currentlyPlayingKey;

  @override
  void initState() {
    super.initState();
    _audioPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state.playing;
        if (state.processingState == ProcessingState.completed) {
          _isPlaying = false;
          _currentlyPlayingKey = null;
        }
      });
    });
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  String? _getAudioPathForKey(String verseKey) {
    try {
      // ابحث عن أول مسار ينتهي باسم الملف المتوقع
      return widget.appState.audioPathsRe.firstWhere(
        (path) => p.basename(path) == '$verseKey.m4a',
      );
    } catch (e) {
      // firstWhere تطلق خطأ إذا لم تجد أي عنصر، لذلك نعيد null هنا
      return null;
    }
  }

  bool _hasRecording(String verseKey) {
    return _getAudioPathForKey(verseKey) != null;
  }
  // ------------------------------------------

  Future<void> _handleRecord(String verseKey) async {
    if (_isPlaying) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("يرجى إيقاف التشغيل.")));
      return;
    }

    // إيقاف التسجيل الحالي
    if (_isRecording && _currentlyRecordingKey == verseKey) {
      final String? newPath = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _currentlyRecordingKey = null;
      });
      if (newPath != null) {
        // إضافة المسار الجديد إلى AppState
        widget.appState.addAudioPath(newPath);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("تم حفظ التسجيل.")));
      }
    }
    // بدء تسجيل جديد
    else if (!_isRecording) {
      // *** المنطق الجديد: التعامل مع إعادة التسجيل ***
      final oldPath = _getAudioPathForKey(verseKey);
      if (oldPath != null) {
        // إذا كان هناك تسجيل قديم، قم بحذفه أولاً
        try {
          await File(oldPath).delete(); // حذف الملف من ذاكرة الجهاز
          widget.appState.removeAudioPath(oldPath); // حذفه من AppState
        } catch (e) {
          print("Error deleting old file: $e");
        }
      }

      // الآن ابدأ التسجيل الجديد كالمعتاد
      if (await _audioRecorder.hasPermission()) {
        final dir = await getAppStoragePath();
        final path = p.join(dir, 'data/audio/$verseKey.m4a');
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: path,
        );
        setState(() {
          _isRecording = true;
          _currentlyRecordingKey = verseKey;
        });
      }
    }
  }

  Future<void> _handlePlay(String verseKey) async {
    if (_isRecording) return;

    // **استخدام الدالة المساعدة للحصول على المسار**
    final path = _getAudioPathForKey(verseKey);
    if (path == null) return;

    if (_isPlaying && _currentlyPlayingKey == verseKey) {
      await _audioPlayer.stop();
    } else {
      try {
        setState(() {
          _currentlyPlayingKey = verseKey;
        });
        await _audioPlayer.setAudioSource(AudioSource.uri(Uri.file(path)));
        _audioPlayer.play();
      } catch (e) {
        print("Error playing audio: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ayahs = widget.appState.ayahs;
    return ListView.builder(
      itemCount: ayahs.length,
      itemBuilder: (_, index) {
        final ayah = ayahs[index];
        final verseKey = '${ayah.surah}_${ayah.ayah}';

        // **استخدام الدالة المساعدة للتحقق من وجود تسجيل**
        final hasRecording = _hasRecording(verseKey);
        final isRecordingThis =
            _isRecording && _currentlyRecordingKey == verseKey;
        final isPlayingThis = _isPlaying && _currentlyPlayingKey == verseKey;

        return GestureDetector(
          onTap: () {
            widget.appState.selectAyah_click(ayah.ayah);
          },
          child: LiquidGlassListTile(
            appState: widget.appState,
            select: ayahs[index].ayah == widget.appState.selectAyah,
            title: "${index + 1}",
            actions: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasRecording && !isRecordingThis)
                  IconButton(
                    icon: Icon(
                      isPlayingThis
                          ? CupertinoIcons.stop_fill
                          : CupertinoIcons.play_arrow_solid,
                    ),
                    color: Colors.lightBlueAccent,
                    onPressed: () {
                      _handlePlay(verseKey);
                      widget.appState.selectAyah_click(ayah.ayah);
                    },
                    tooltip: isPlayingThis ? 'إيقاف' : 'تشغيل',
                  ),
                IconButton(
                  icon: Icon(
                    isRecordingThis
                        ? CupertinoIcons.stop_fill
                        : (hasRecording
                              ? CupertinoIcons.arrow_2_circlepath
                              : CupertinoIcons.mic_fill),
                  ),
                  color: isRecordingThis ? Colors.red : Colors.white,
                  onPressed: () {
                    _handleRecord(verseKey);
                    widget.appState.selectAyah_click(ayah.ayah);
                  },
                  tooltip: isRecordingThis
                      ? 'إيقاف التسجيل'
                      : (hasRecording ? 'إعادة التسجيل' : 'تسجيل'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// الكلاس الخاص بـ ListTile لم يتغير
class LiquidGlassListTile extends StatelessWidget {
  // ... نفس الكود السابق ...
  final String title;
  final Widget actions;
  final VoidCallback? onLongPress;
  final bool select;
  final AppState appState;

  const LiquidGlassListTile({
    super.key,
    required this.title,
    required this.actions,
    this.onLongPress,
    required this.select,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),

        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: appState.blurUIS, sigmaY: appState.blurUIS),
          child: Container(
            decoration: BoxDecoration(
              color: select
                  ? Colors.yellowAccent.withOpacity(0.5)
                  : Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: select
                    ? Colors.yellow.withOpacity(0.5)
                    : Colors.white.withOpacity(0.2),
              ),
            ),
            child: ListTile(
              title: Text(
                title,
                textAlign: TextAlign.right,
                style: TextStyle(
                  height: 2.5,
                  color: Colors.white,
                  fontSize:
                      appState
                          .ayahsModel[appState.ayahsNum.indexOf(
                            appState.selectAyah,
                          )]
                          .fontSize /
                      3,
                  fontFamily: appState
                      .ayahsModel[appState.ayahsNum.indexOf(
                        appState.selectAyah,
                      )]
                      .fontFamily,
                ),
              ),
              trailing: actions,
              onLongPress: onLongPress,
            ),
          ),
        ),
      ),
    );
  }
}

// ملاحظة: تأكد من أن كلاس AppState يحتوي الآن على دوال مثل هذه
/*
class AppState extends ChangeNotifier {
  // ...
  List<String> audioPaths = []; // الآن هي قائمة من المسارات

  // دالة لإضافة مسار جديد
  void addAudioPath(String path) {
    audioPaths.add(path);
    notifyListeners();
  }

  // دالة لحذف مسار قديم (مهم جداً لإعادة التسجيل)
  void removeAudioPath(String path) {
    audioPaths.remove(path);
    notifyListeners();
  }
  // ...
}
*/
