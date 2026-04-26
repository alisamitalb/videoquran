import 'dart:io';
import 'dart:ui'; // Required for ImageFilter
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:just_audio/just_audio.dart';

import 'package:videoquran/UI/screens/EditPRO.dart';
import 'package:videoquran/UI/screens/MySettings.dart';
import 'package:videoquran/UI/screens/editPage.dart';

//import '../../treet/lib/forDesigners.dart';
import 'package:videoquran/UI/screens/proEdit.dart';
import 'package:videoquran/UI/screens/videoPlayerScreen.dart';
import 'package:videoquran/UI/widgets/glassyContainer.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:videoquran/service/apis.dart';
import 'package:videoquran/service/services.dart';

import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';





const double _kGlassBlur = 15.0;
const double _kBorderRadius = 24.0;

Future<List<FileSystemEntity>> getVideoFiles() async {
  try {
    final String videoDirPath = await getAppStoragePath();
    final videoDir = Directory("$videoDirPath/final/");
    if (await videoDir.exists()) {
      List<FileSystemEntity> files = videoDir.listSync().where((entity) {
        return (entity is File &&
                   (entity.path.toLowerCase().endsWith('.png') ||
                    entity.path.toLowerCase().endsWith('.mp4') ||
                    entity.path.toLowerCase().endsWith('.mp3'))) ||
                  (entity is Directory &&
                entity.path.toLowerCase().split("/").last.startsWith('images'));
      }).toList();

      return files;

    }
  } catch (e) {
    print("Error getting video files: $e");
  }
  return [];
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar', null);
  await createAppFolders();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ModernQuranApp(),),
    ),
  );

}

class ModernQuranApp extends StatelessWidget {
  const ModernQuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'قران ميديا',
          theme: _buildTheme(Brightness.light,appState.pryme),
          darkTheme: _buildTheme(Brightness.dark,appState.pryme),
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: HomePage(),
          ),

        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness,Color colorsh) {

    final isDark = brightness == Brightness.dark;
    final seedColor = isDark ? colorsh : colorsh;
    final scaffoldColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF5F5F7);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'effra',
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
        primary: isDark ? colorsh : colorsh,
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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {



  late final AudioPlayer _audioPlayer;
  late final TabController tabController;
  final GlobalKey _addButtonKey = GlobalKey();



  Future<List<FileSystemEntity>>? _videoFilesFuture;
  final Map<String, Future<String?>> _thumbnailFutures = {};

  @override
  void initState() {
    super.initState();

    tabController = TabController(length: 2, vsync: this);
    _audioPlayer = AudioPlayer();
    _refreshVideoList();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    tabController.dispose();
    super.dispose();
  }



  Future<void> _refreshVideoList() async {
    setState(() {
      _videoFilesFuture = getVideoFiles();
      _thumbnailFutures.clear();
    });
  }

  Future<String?> _generateThumbnail(String videoPath) async {
    if (_thumbnailFutures.containsKey(videoPath)) {
      return _thumbnailFutures[videoPath];
    }
    final future = _generateThumbnailInternal(videoPath);
    _thumbnailFutures[videoPath] = future;
    return future;
  }

  Future<String?> _generateThumbnailInternal(String videoPath) async {
    if (!await File(videoPath).exists()) return null;

    String videoFileName = videoPath.split(Platform.pathSeparator).last;
    String safeFileName = videoFileName.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );
    final tempDir = await getTemporaryDirectory();
    String thumbnailPath = "${tempDir.path}/${safeFileName}_thumb.jpg";
    final thumbnailFile = File(thumbnailPath);

    if (await thumbnailFile.exists()) return thumbnailPath;

    final String command =

        "-i \"$videoPath\" -ss 00:00:01 -vframes 1 -q:v 5 -y \"$thumbnailPath\"";
    final FFmpegSession session = await FFmpegKit.execute(command);
    final ReturnCode? returnCode = await session.getReturnCode();

    if (ReturnCode.isSuccess(returnCode) &&
        await thumbnailFile.exists() &&
        await thumbnailFile.length() > 0) {
      return thumbnailPath;
    } else {
      print("Thumbnail generation failed. RC: ${returnCode?.getValue()}");
      if (await thumbnailFile.exists()) await thumbnailFile.delete();
      return null;
    }
  }

  void _openGlassMenu(AppState appState) {
    final RenderBox? renderBox =
        _addButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    showGlassMenu(
      context,
      appState,
      _audioPlayer,
      buttonPosition: offset,
      buttonSize: size,
    );
  }




  void _playVideo(String videoPath) {
    final appState = Provider.of<AppState>(context, listen: false);


    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => VideoPlayerScreen(videoPath: videoPath,appState: appState),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }
  var  pageIndex=1;
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      extendBody: true, // Allow body to go behind the nav bar
      appBar: _buildAppBar(context, appState),
  //  body: SafeArea(child: EditPRO(appState: appState),)

      body: _buildMainContent(appState),
      bottomNavigationBar:     _buildBlurredBottomNavBar(context, appState ),
    );
  }

  AppBar _buildAppBar(BuildContext context, AppState appState) {
    return AppBar(
      title: const Text(
        "قران ميديا",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
      ),
      actions: [
        if (appState.mainSelect == 0)
          IconButton(
            key: _addButtonKey,
            tooltip: "إنشاء مشروع جديد",
            icon: const Icon(CupertinoIcons.add),
            onPressed: () => _openGlassMenu(appState),
          ),

        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMainContent(AppState appState) {
    return IndexedStack(

      index: appState.mainSelect,
      children: [


        RefreshIndicator(
          onRefresh: _refreshVideoList,
          child: _buildVideoListPage(appState),
        ),
        MySettings(),

      ],
    );
  }

  Widget _buildVideoListPage(AppState appState) {
    return FutureBuilder<List<FileSystemEntity>>(

      future: _videoFilesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (snapshot.hasError) {
          return _buildEmptyState(
            icon: CupertinoIcons.exclamationmark_triangle,
            title: "حدث خطأ",
            message: "لم نتمكن من تحميل المشاريع.",
          );
        }
        final files = snapshot.data;
        if (files == null || files.isEmpty) {
          return _buildEmptyState(
            icon: CupertinoIcons.film,
            title: "لا توجد مشاريع",
            message: "اضغط على زر '+' لبدء مشروع جديد.",
          );
        }
        final reversedFiles = files.reversed.toList();
        return  ListView.builder(
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 8,
            bottom: 120,
          ),
          itemCount: reversedFiles.length,
          itemBuilder: (context, index) {
            final file = reversedFiles[index];
            final fileInfo = extractFileInfo(file.path.split('/').last);
            final surah = fileInfo['surah'] ?? '';
            final reciterId = fileInfo['reciter'] ?? '';
            final reciter = getReciterById(reciterId);
            String readerName = reciter?['name'] ?? file.path.split('/').last;
            if (reciterId == "you") {
              readerName = "بصوت تم تسجيله";
            }
            if (reciterId=='مجلد صور')
             { readerName = 'مجلد صور';}else if(reciterId=="فيديو معدل"){
              readerName = 'فيديو معدل';
            }else if (reciterId=="صورة"){
              readerName = 'صورة';
            }

            final surahIndex = int.tryParse(surah) ?? 1;
            final surahName = surahs.length >= surahIndex
                ? surahs[surahIndex - 1]['name'] ?? ''
                : '';

            return _VideoListItem(
              file: file,
              thumbnailFuture: _generateThumbnail(file.path),
              surahName: surahName,
              readerName: readerName,
              fromAyah: fileInfo['fromAyah'] ?? '',
              toAyah: fileInfo['toAyah'] ?? '',
              onTap: () => _playVideo(file.path),
              appState: appState,
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 60,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildBlurredBottomNavBar(
    BuildContext context,
    AppState appState,

  ) {

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return
GlassyContainer(
    blur: appState.blurUIS,
    borderRadiusValue: 0,
    child:
  NavigationBar(
  backgroundColor:  theme.colorScheme.background.withOpacity(0.4),
  indicatorColor: theme.colorScheme.primary.withOpacity(0.2),
  selectedIndex: appState.mainSelect,
  onDestinationSelected: appState.mainSelectChange,
  destinations: [
    const NavigationDestination(
      icon: Icon(CupertinoIcons.home),
      label: 'الرئيسية',
    ),

    NavigationDestination(
      icon:
    const Icon(CupertinoIcons.settings),
      label: 'الإعدادات',
    ),
  ],


          ));
  }


}

// --- Custom Glassy Widgets ---



class _VideoListItem extends StatelessWidget {
  final FileSystemEntity file;
  final Future<String?> thumbnailFuture;
  final String surahName;
  final String readerName;
  final String fromAyah;
  final String toAyah;
  final VoidCallback onTap;
  final AppState appState;

  const _VideoListItem({
    required this.file,
    required this.thumbnailFuture,
    required this.surahName,
    required this.readerName,
    required this.fromAyah,
    required this.toAyah,
    required this.onTap,
    required  this.appState,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isFolder = file is Directory;
    final isImage = file.path.endsWith(".png");

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: appState.blurUIS, sigmaY: appState.blurUIS),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withOpacity(
                  isDark ? 0.1 : 0.4,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  _buildThumbnail(context, isFolder, isImage),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                         ( 'سورة $surahName'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          readerName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                    Text(
                     isImage?
                     convertToArabicNumbers("$fromAyah")
                         :
                     convertToArabicNumbers("$fromAyah-$toAyah")
                     ,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary.withOpacity(0.8),
                        fontSize: Theme.of(context).textTheme.titleLarge!.fontSize,
                        fontFamily: "elgreep"
                      ),
                    ),
                  
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context, bool isFolder, bool isImage) {
    IconData placeholderIcon;
    if (isFolder)
      placeholderIcon = CupertinoIcons.folder_fill;
    else if (file.path.endsWith(".png"))
      placeholderIcon = CupertinoIcons.photo;
    else if (file.path.endsWith(".mp3"))
      placeholderIcon = CupertinoIcons.speaker_2_fill;
    else
      placeholderIcon = CupertinoIcons.film_fill;
    Widget placeholder = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        placeholderIcon,
        color: Theme.of(context).colorScheme.primary,
        size: 28,
      ),
    );

    if (isFolder) return placeholder;
    if (isImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(file.path),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => placeholder,
        ),
      );
    }
    return FutureBuilder<String?>(
      future: thumbnailFuture,
      builder: (context, thumbSnapshot) {
        if (thumbSnapshot.connectionState == ConnectionState.done &&
            thumbSnapshot.data != null) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Image.file(
              File(thumbSnapshot.data!),
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
            ),
          );
        }
        return placeholder;
      },
    );
  }
}
void showGlassMenu(
    BuildContext context1,
    AppState appState,
    AudioPlayer audioPlayer, {
      required Offset buttonPosition,
      required Size buttonSize,
    }) {
  showModalBottomSheet( // تم التغيير من showBottomSheet إلى showModalBottomSheet
    context: context1,
    isScrollControlled: true, // مهم جداً إذا كان المحتوى كبير
    backgroundColor: Colors.transparent, // لجعل تأثير الـ Glass يظهر
    builder: (context) {
      return Wrap(
        children: [
          GlassMenuContent(
            appState: appState,

            audioPlayer: audioPlayer,
          )
        ],
      );
    },
  );

}class GlassMenuContent extends StatelessWidget {
  final AppState appState;
  final AudioPlayer audioPlayer;


  const GlassMenuContent({
    super.key,
    required this.appState,
    required this.audioPlayer,
  });

  @override
  Widget build(BuildContext context1) {
    return GlassyContainer(
      blur: appState.blurUIS,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(vertical: 8),
      //  FIX: Material widget allows InkWell splashes to render
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
        Center(child: Text("نوع المشروع",style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold),),),
            const SizedBox(height: 10,),
            const Divider(height: 1, indent: 0, endIndent: 0, color: Colors.white24),
            _glassMenuItem(context1, "فيديو","انشاء فيديو ايات ", CupertinoIcons.video_camera_solid, TypeProject.video),
            _glassMenuItem(context1, "صور","انشاء صور نصية للايات", CupertinoIcons.photo_on_rectangle, TypeProject.photos),
            _glassMenuItem(context1, "صوتية","تنزيل صوتيات ايات وودمجهن  بصوتية ", CupertinoIcons.music_note_2, TypeProject.audio),
            _glassMenuItem(context1, "صوتي","تسجيل صوتك وانشاء فيديو ايات بصوتك", CupertinoIcons.waveform, TypeProject.myAudio),
            const Divider(height: 1, indent: 16, endIndent: 16, color: Colors.white24),
            _glassMenuItem(context1, "تعديل","تعديل فيديو فيه تلاوة قران مثل اضافة نصوص الايات ", CupertinoIcons.pencil, TypeProject.edit),
            _glassMenuItem(context1, "إحترافي","قريبا اذا شاء الله", Icons.layers, TypeProject.pro),
          ],
        ),
      ),
    );
  }

  Widget _glassMenuItem(BuildContext contextdilog, String text,String suptitle, IconData icon, TypeProject mode) {
    final theme = Theme.of(contextdilog);

    return InkWell(
      onTap: () {
        Navigator.of(contextdilog).pop();

        // Update state regardless of mode
        appState.changeSelectType(mode);

        if (mode == TypeProject.pro) {
          Navigator.of(contextdilog).push(
            MaterialPageRoute(
              builder: (_) => Directionality(
                textDirection: TextDirection.ltr,
                child: EditPRO(appState: appState),
              ),
            ),
          );
        } else {

          appState.resetProjectState();

          Navigator.of(contextdilog).push(
            MaterialPageRoute(
              builder: (_) => Directionality(
                textDirection: TextDirection.rtl,
                child: Editpage(
                  audioPlayer: audioPlayer,
                  mode: mode,
                  appState: appState,
                ),
              ),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
     child:
     Directionality(textDirection: TextDirection.rtl, child:
     ListTile(

       leading:

            CircleAvatar(
           backgroundColor:
           text=="إحترافي"?
           Colors.yellow.withAlpha(50):null,
           foregroundColor:  text=="إحترافي"?
           Colors.yellow.withAlpha(500):null,
           radius: 25,child: Icon(icon, size: 25)),
       title:
           Text(
             text,
             style: const TextStyle(
               fontSize: 20,
               fontWeight: FontWeight.w400,

               color: Colors.white, // Ensure text is visible on glass
             ),
           ),
       subtitle:Text(
         suptitle,
         style: const TextStyle(
           fontSize: 14,
           fontWeight: FontWeight.w100,

           color: Colors.white24, // Ensure text is visible on glass


           // Ensure text is visible on glass
         ),
       ),
       ),
     ))




    );
  }
}