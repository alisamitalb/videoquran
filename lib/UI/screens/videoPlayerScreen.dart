import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/AyahsEdit.dart';
import 'package:videoquran/UI/widgets/glassyContainer.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:videoquran/service/AppState.dart';

import '../../service/apis.dart';
import '../../service/services.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoPath;
  final bool autoPlay;
  final bool looping;
  final AppState appState;

  const VideoPlayerScreen({
    super.key,
    required this.videoPath,
    this.autoPlay = true,
    this.looping = false,
    required this.appState,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late String _extension;
  bool _isAudio = false;
  // ignore: unused_field
  bool _isFolder = false;
  bool _hasError = false;
  String _errorMessage = '';

  // Video
  VideoPlayerController? _videoController;
  Future<void>? _initializeVideoPlayerFuture;

  // Audio
  AudioPlayer? _audioPlayer;
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;
  PlayerState? _audioPlayerState;
  StreamSubscription? _audioPositionSub;
  StreamSubscription? _audioStateSub;

  // Images
  List<File> _imageFiles = [];
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  // UI State
  bool _showControls = true;
  Timer? _controlsTimer;

  @override
  void initState() {
    super.initState();
    _extension = p.extension(widget.videoPath).toLowerCase();

    if (_extension == '.mp4') {
      _initializeVideo();
    } else if (_extension == '.mp3') {
      _initializeAudio();
    } else if (['.jpg', '.jpeg', '.png'].contains(_extension)) {
      _isFolder = false;
      _imageFiles = [File(widget.videoPath)];
    } else {
      _checkIfFolderAndLoadImages();
    }
    _startControlsTimer();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _audioPlayer?.dispose();
    _audioPositionSub?.cancel();
    _audioStateSub?.cancel();
    _controlsTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _initializeVideo() {
    _videoController = VideoPlayerController.file(File(widget.videoPath));
    _initializeVideoPlayerFuture = _videoController!
        .initialize()
        .then((_) {
          _videoController!.setLooping(widget.looping);
          if (widget.autoPlay) _videoController!.play();
          if (mounted) setState(() {});
        })
        .catchError((error) {
          if (mounted) setState(() => _setError('فشل تشغيل الفيديو: $error'));
        });
  }

  void _initializeAudio() async {
    _isAudio = true;
    _audioPlayer = AudioPlayer();
    try {
      await _audioPlayer!.setFilePath(widget.videoPath);
      _audioDuration = _audioPlayer!.duration ?? Duration.zero;

      _audioPositionSub = _audioPlayer!.positionStream.listen((pos) {
        if (mounted) setState(() => _audioPosition = pos);
      });
      _audioStateSub = _audioPlayer!.playerStateStream.listen((state) {
        if (mounted) setState(() => _audioPlayerState = state);
      });

      if (widget.autoPlay) _audioPlayer!.play();
    } catch (e) {
      if (mounted) setState(() => _setError('فشل تشغيل الصوت: $e'));
    }
  }

  void _checkIfFolderAndLoadImages() async {
    final dir = Directory(widget.videoPath);
    if (await dir.exists()) {
      _isFolder = true;
      final files = await dir.list().toList();
      _imageFiles = files
          .whereType<File>()
          .where(
            (file) => [
              '.jpg',
              '.jpeg',
              '.png',
            ].contains(p.extension(file.path).toLowerCase()),
          )
          .toList();
      if (_imageFiles.isEmpty) {
        if (mounted)
          setState(() => _setError('لم يتم العثور على صور في المجلد.'));
      } else {
        if (mounted) setState(() {});
      }
    } else {
      if (mounted)
        setState(() => _setError('المسار غير صالح (ليس ملف أو مجلد).'));
    }
  }

  void _setError(String message) {
    _hasError = true;
    _errorMessage = message;
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    _startControlsTimer();
  }

  void _startControlsTimer() {
    _controlsTimer?.cancel();
    if (_showControls) {
      _controlsTimer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _showControls = false);
      });
    }
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(d.inMinutes)}:${twoDigits(d.inSeconds % 60)}';
  }


  void shareFileWithInfo(String filePath, BuildContext context) async {
    final file = File(filePath);
    if (!await file.exists()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ الملف غير موجود")),
      );
      return;
    }

    final fileName = file.path.split('/').last;
    final info = extractFileInfo(fileName);
    bool _tafser = false;
    if (info.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ لم يتم التعرف على معلومات الملف")),
      );
      return;
    }
    String reciterName = reciters.firstWhere((r) => r['identifier'] == info['reciter'])['name'];

    String surahName = surahs.firstWhere(
            (r) => r['number'].toString() == info['surah'])['name'];

    final text = '''
📖 سورة: ${surahName}
من الآية: ${info['fromAyah']} إلى الآية: ${info['toAyah']}
🎙️ القارئ: ${reciterName}
''';
    await Clipboard.setData(ClipboardData(text: text));
    await Share.shareXFiles(
      [XFile(file.path)],
      text: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: IconButton(
        icon: Icon(Icons.share),
        onPressed: () {

          shareFileWithInfo(widget.videoPath, context);
        },
      ),
          ),
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _buildMediaContent(),
            _buildGradientOverlay(),
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: _buildControlsOverlay(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaContent() {
    if (_hasError) {
      return Center(
        child: Text(_errorMessage, style: const TextStyle(color: Colors.white)),
      );
    }
    if (_isAudio) {
      return const Center(
        child: Icon(CupertinoIcons.volume_up, color: Colors.white, size: 100),
      );
    }
    if (_imageFiles.isNotEmpty) {
      return PageView.builder(
        controller: _pageController,
        itemCount: _imageFiles.length,
        onPageChanged: (index) => setState(() => _currentImageIndex = index),
        itemBuilder: (context, index) => InteractiveViewer(
          child: Image.file(_imageFiles[index], fit: BoxFit.contain),
        ),
      );
    }
    return FutureBuilder(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            _videoController!.value.isInitialized) {
          return Center(
            child: AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: VideoPlayer(_videoController!),
            ),
          );
        }
        return const Center(child: CupertinoActivityIndicator());
      },
    );
  }

  Widget _buildGradientOverlay() {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.6),
                Colors.transparent,
                Colors.black.withOpacity(0.6),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return Column(
      children: [
        _GlassyAppBar(title: p.basename(widget.videoPath),appState:widget.appState ,),
        const Spacer(),
        _buildMediaControls(),
      ],
    );
  }

  Widget _buildMediaControls() {
    if (_isAudio) return _buildAudioControls();
    if (_imageFiles.isNotEmpty) return _buildImageControls();
    return _buildVideoControls();
  }

  Widget _buildVideoControls() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return const SizedBox.shrink();
    }
    return GlassyContainer(
      blur: widget.appState.blurUIS,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          VideoProgressIndicator(
            _videoController!,
            allowScrubbing: true,
            colors: const VideoProgressColors(playedColor: Colors.white),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_videoController!.value.position),
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                _formatDuration(_videoController!.value.duration),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.replay_10,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () => _videoController!.seekTo(
                  _videoController!.value.position -
                      const Duration(seconds: 10),
                ),
              ),
              IconButton(
                icon: Icon(
                  _videoController!.value.isPlaying
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_filled,
                  color: Colors.white,
                  size: 60,
                ),
                onPressed: () => setState(
                  () => _videoController!.value.isPlaying
                      ? _videoController!.pause()
                      : _videoController!.play(),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.forward_10,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () => _videoController!.seekTo(
                  _videoController!.value.position +
                      const Duration(seconds: 10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAudioControls() {
    final isPlaying = _audioPlayerState?.playing ?? false;
    return GlassyContainer(
      blur: widget.appState.blurUIS,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Slider(
            value: _audioPosition.inSeconds.toDouble().clamp(
              0.0,
              _audioDuration.inSeconds.toDouble(),
            ),
            max: _audioDuration.inSeconds.toDouble(),
            onChanged: (value) =>
                _audioPlayer!.seek(Duration(seconds: value.toInt())),
            activeColor: Colors.white,
            inactiveColor: Colors.white30,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_audioPosition),
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                _formatDuration(_audioDuration),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          IconButton(
            icon: Icon(
              isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: Colors.white,
              size: 60,
            ),
            onPressed: () =>
                isPlaying ? _audioPlayer!.pause() : _audioPlayer!.play(),
          ),
        ],
      ),
    );
  }

  Widget _buildImageControls() {
    if (_imageFiles.length <= 1) return const SizedBox.shrink();
    return GlassyContainer(
      blur: widget.appState.blurUIS,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(
              CupertinoIcons.chevron_left_circle_fill,
              color: Colors.white,
              size: 32,
            ),
            onPressed: () => _pageController.previousPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            ),
          ),
          Text(
            "${_currentImageIndex + 1} / ${_imageFiles.length}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(
              CupertinoIcons.chevron_right_circle_fill,
              color: Colors.white,
              size: 32,
            ),
            onPressed: () => _pageController.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final AppState appState;
  const _GlassyAppBar({required this.title, required this.appState});

  @override
  Widget build(BuildContext context) {
    final file = title;
    final fileInfo = extractFileInfo(file.split('/').last);
    final surah = fileInfo['surah'] ?? '';
    final reciterId = fileInfo['reciter'] ?? '';
    final reciter = getReciterById(reciterId);
    String readerName = reciter?['name'] ?? file.split('/').last;
    final surahIndex = int.tryParse(surah) ?? 1;
    final surahName = surahs.length >= surahIndex
        ? surahs[surahIndex - 1]['name'] ?? ''
        : '';
    var fromAyahTitle = fileInfo['fromAyah'] ?? '';
    var toAyahTitle = fileInfo['toAyah'] ?? '';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: appState.blurUIS, sigmaY: appState.blurUIS),
          child: AppBar(
            backgroundColor: Colors.black.withOpacity(0.3),
            elevation: 0,
            title: ListTile(
              title: Text("سورة $surahName"),
              subtitle: Text("$fromAyahTitle - $toAyahTitle"),
              trailing: Text("$readerName"),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
