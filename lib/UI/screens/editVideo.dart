import 'package:flutter/material.dart';
import 'package:videoquran/Model/SurahModel.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:videoquran/service/apis.dart';
import 'package:videoquran/service/services.dart';
import 'package:video_player/video_player.dart';

class EditVideo extends StatefulWidget {
  final AppState appState;
  const EditVideo({super.key, required this.appState});

  @override
  State<EditVideo> createState() => _EditVideoState();
}

class _EditVideoState extends State<EditVideo> {
  VideoPlayerController? get _controller => widget.appState.videoController;

  Duration _current = Duration.zero;
  Duration _duration = Duration.zero;

  int surah = 0;
  int fromAyah = 1;
  int toAyah = 1;
  int selectAyah = 1;

  Offset versePosition = const Offset(10, 50);

  @override
  void initState() {
    super.initState();
    final controller = widget.appState.videoController;
    selectAyah = widget.appState.selectAyah;
    if (controller != null) {
      controller.addListener(() {
        if (mounted) {
          setState(() {
            _current = controller.value.position;
            _duration = controller.value.duration;
          });
        }
      });
    }
  }

  void _addSingleVerse(AppState appState) async {
    if (selectAyah > appState.toAyah) return;

    if (appState.versesEV.any((v) => v['ayah'] == selectAyah)) return;

    final surahData = surahs[surah];
    Ayah? verse = await fetchAyah(surahData['number'], selectAyah);
    var ss = await appState.position;

    if (verse != null) {
      setState(() {
        appState.addVersesEV({
          "surah": surahData["name"],
          "ayah": selectAyah,
          "text": verse.text,
          "time": ss.inMilliseconds,
          "timeEnd": ss.inMilliseconds,
        });
        int prevAyah = selectAyah - 1;
        int prevIndex = appState.versesEV.indexWhere(
          (v) => v['ayah'] == prevAyah,
        );
        if (prevIndex != -1) {
          appState.versesEV[prevIndex]["timeEnd"] = ss.inMilliseconds;
        }
        if (selectAyah == appState.toAyah) {
          int lastIndex = appState.versesEV.indexWhere(
            (v) => v['ayah'] == selectAyah,
          );
          if (lastIndex != -1) {
            appState.versesEV[lastIndex]["timeEnd"] =
                appState.duration.inMilliseconds;
            setState(() {});
          }
        }

        if (selectAyah <= appState.toAyah) {
          setState(() {
            selectAyah = selectAyah + 1;
          });
        }
      });
    }
  }

  Widget _buildVideoControls(
    VideoPlayerController? controller,
    AppState appState,
  ) {
    if (controller == null || !controller.value.isInitialized)
      return SizedBox();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.replay_10),
          onPressed: () {
            final newTime = _current - const Duration(seconds: 1);
            controller.seekTo(
              newTime > Duration.zero ? newTime : Duration.zero,
            );
          },
        ),
        IconButton(
          icon: Icon(
            controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
          ),
          onPressed: () {
            setState(() {});
            controller.value.isPlaying ? controller.pause() : controller.play();
          },
        ),
        IconButton(
          icon: const Icon(Icons.forward_10),
          onPressed: () {
            final newTime = _current + const Duration(seconds: 1);
            if (newTime < _duration) {
              controller.seekTo(newTime);
            }
          },
        ),
        Text(
          "${(appState.position.inMilliseconds / 1000).toStringAsFixed(2)} / ${(appState.duration.inMilliseconds / 1000).toStringAsFixed(2)} s",
        ),
      ],
    );
  }

  Widget _buildTimeline(Duration current, AppState appState) {
    final width = MediaQuery.of(context).size.width;
    if (appState.duration.inMilliseconds == 0) return Container();

    return appState.versesEV.isEmpty
        ? SizedBox()
        : Stack(
            children: [
              ...appState.versesEV.map((v) {
                double left =
                    (v["time"] / appState.duration.inMilliseconds) *
                    (width / 1.13);
                return Positioned(
                  left: left - 12,
                  top: 30,
                  child: Column(
                    children: [
                      Icon(
                        Icons.bookmark,
                        size: 16,
                        color: Colors.green.shade700,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade800,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          "${v["ayah"]}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
  }

  Widget _buildVersePicker(AppState appState) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 20),
            ElevatedButton.icon(
              onPressed: (selectAyah - 1 == appState.toAyah)
                  ? null
                  : () {
                      if (_controller != null) {
                        _addSingleVerse(appState);
                      }
                    },
              icon: const Icon(Icons.book),
              label: const Text("إضافة الآيات"),
            ),
            Spacer(),
            ElevatedButton.icon(
              onPressed: appState.versesEV.isEmpty
                  ? null
                  : () {
                      appState.clearVersesEV();
                      setState(() {
                        selectAyah = fromAyah;
                      });
                    },
              icon: const Icon(Icons.remove),
              label: const Text("حذف الاوقات"),
            ),
          ],
        ),
      ],
    );
  }

  // ignore: unused_element
  String _getCurrentVerseText(AppState appState) {
    if (appState.versesEV.isEmpty) return "";
    final versesBeforeCurrent = appState.versesEV
        .where((v) => v['time'] <= _current.inMilliseconds)
        .toList();
    if (versesBeforeCurrent.isEmpty) return "";
    versesBeforeCurrent.sort((a, b) => a['time'].compareTo(b['time']));
    return versesBeforeCurrent.last['text'] ?? "";
  }

  @override
  Widget build(BuildContext context) {
    AppState appState = widget.appState;
    final controller = _controller;

    if (controller != null && controller.value.isInitialized) {
      toAyah = widget.appState.toAyah;
      fromAyah = widget.appState.fromAyah;
      surah = widget.appState.selectSurah - 1;
    }

    return controller != null && controller.value.isInitialized
        ? Scaffold(
            backgroundColor: Colors.transparent,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  _buildVideoControls(controller, appState),
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(0)),
                    child: Stack(
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: SizedBox(
                            height: 100,
                            child: VideoProgressIndicator(
                              controller,
                              allowScrubbing: true,
                              padding: const EdgeInsets.all(0),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(0),
                            child: _buildTimeline(_current, appState),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildVersePicker(appState),
                  const Divider(),
                  const Text(
                    "الآيات المضافة:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...appState.versesEV.map(
                    (v) => ListTile(
                      leading: Icon(
                        Icons.bookmark,
                        color:
                            appState.position.inMilliseconds >= v["time"] &&
                                appState.position.inMilliseconds <= v["timeEnd"]
                            ? Colors.red
                            : null,
                      ),
                      title: Text("سورة ${v['surah']} - آية ${v['ayah']}"),
                      subtitle: Text(
                        "${v['text']}\nالوقت: ${(v['time'] / 1000).toStringAsFixed(2)} ثانية"
                        " - ${(v['timeEnd'] / 1000).toStringAsFixed(2)} ثانية",
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          )
        : const Center(child: Text("لم تجلب فيديو بعد."));
  }
}
