import 'dart:io';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:videoquran/UI/widgets/glassyContainer.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:provider/provider.dart';

import '../../../service/apis.dart';

// --- Styling Constants ---
const double _kBorderRadius = 22.0;

class MediaEdit extends StatefulWidget {
  final AppState appState;
  const MediaEdit({super.key, required this.appState});

  @override
  State<MediaEdit> createState() => _MediaPickerCardState();
}

class _MediaPickerCardState extends State<MediaEdit> {
  Future<void> _pickMedia(bool isPhoto) async {
    var appState = widget.appState;
    var index = widget.appState.ayahsNum.indexOf(widget.appState.selectAyah);

    final settings = appState.applyAllTextSettings
        ? appState.textSettings
        : appState.ayahsModel[index];

    final result = await FilePicker.pickFiles(
      type: isPhoto ? FileType.image : FileType.video,
      allowMultiple: !appState.applyAllTextSettings,
    );

    if (result != null && result.files.isNotEmpty) {
      int maxFiles = appState.ayahs.length;
      final selectedFiles = result.files.take(maxFiles).toList();
      setState(() {
        appState.clearMedia;

        for (var file in selectedFiles) {
          appState.addMedia(file.path!);
          isPhoto
              ? settings.backgroundImagePath = file.path!
              : settings.backgroundVideoPath = file.path!;
          appState.updateTextSettings(settings);
        }
      });
      print("تم اختيار ${selectedFiles.length} ملف/ملفات.");
      if (!isPhoto)
        appState.initControllerVideo(File(settings.backgroundVideoPath), true);
    } else {
      print("لم يتم اختيار أي ملف.");
    }
  }

  void _removeMedia() {
    final appState = widget.appState;
    final index = appState.ayahsNum.indexOf(appState.selectAyah);
    final settings = appState.applyAllTextSettings
        ? appState.textSettings
        : appState.ayahsModel[index];

    setState(() {
      settings.backgroundImagePath = '';
      settings.backgroundVideoPath = '';
      appState.videoController?.dispose();
      appState.videoController = null;
      appState.updateTextSettings(settings);
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final index = appState.ayahsNum.indexOf(appState.selectAyah);
    if (index == -1) return const Center(child: Text("الرجاء تحديد آية أولاً"));

    final settings = appState.applyAllTextSettings
        ? appState.textSettings
        : appState.ayahsModel[index];
    final hasImage = settings.backgroundImagePath.isNotEmpty;
    final hasVideo =
        settings.backgroundVideoPath.isNotEmpty ||
        appState.videoEditFile.path.isNotEmpty;
    final hasMedia = hasImage || hasVideo || hasImage;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          hasMedia
              ? _buildMediaPreview(context, settings, hasImage,appState)
              : _buildAddMediaButtons(appState),
        ],
      ),
    );
  }

  Widget _buildAddMediaButtons(AppState appState) {
    return Row(
      children: [
        Expanded(
          child: _AddMediaButton(
            icon: CupertinoIcons.photo_on_rectangle,
            label: 'إضافة صورة',
            onTap: () => _pickMedia(true),
            appState: appState,
          ),

        ),
        if (appState.mySelectPRO != TypeProject.photos) ...[
          const SizedBox(width: 12),
          Expanded(
            child: _AddMediaButton(
              icon: CupertinoIcons.video_camera_solid,
              label: 'إضافة فيديو',
              onTap: () => _pickMedia(false),
              appState: appState,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMediaPreview(
    BuildContext context,
    dynamic settings,
    bool hasImage,
      AppState appState
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        GlassyContainer(
          blur: appState.blurUIS,
          padding: const EdgeInsets.all(8),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_kBorderRadius - 8),
              child: hasImage
                  ? Image.file(
                      File(settings.backgroundImagePath),
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Colors.black,
                      child: const Center(
                        child: Icon(
                          CupertinoIcons.film_fill,
                          color: Colors.white,
                          size: 48,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              icon: const Icon(CupertinoIcons.clear_fill, size: 16),
              label: const Text('إزالة'),
              onPressed: _removeMedia,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.errorContainer,
                foregroundColor: theme.colorScheme.onErrorContainer,
              ),
            ),
            SizedBox(width: 20,),
            ElevatedButton.icon(
              icon: const Icon(CupertinoIcons.wand_stars_inverse, size: 16),
              label: const Text('التأثيرات'),
              onPressed: (){
                appState.menu_edit_click(4);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AddMediaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final AppState appState;


  const _AddMediaButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(_kBorderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_kBorderRadius),
        child: GlassyContainer(
          blur: appState.blurUIS,
          height: 120,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
