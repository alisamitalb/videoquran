import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:videoquran/UI/screens/editVideo.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/AyahsEdit.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/MediaEdit.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/MyAudioRecord.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/TextEditWidget.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/VideoEditWidget.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/effects.dart';
import 'package:videoquran/service/AppState.dart';

import 'package:provider/provider.dart';

import '../../Model/textSettingsModel.dart';
import '../../service/apis.dart';
import 'MenuWidgets/AddTexts.dart';
import 'glassyContainer.dart';


const Duration _kAnimationDuration = Duration(milliseconds: 400);

class MenuEdits extends StatelessWidget {
  const MenuEdits({super.key, required this.audioPlayer});
  final AudioPlayer audioPlayer;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        // The main layout is a column containing the dynamic edit panel
        // and the persistent player controls at the bottom.
        return Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (appState.showFirstMenu) ...[
              _PlayerControlBar(appState: appState),
            ],
            AnimatedSwitcher(
              duration: _kAnimationDuration,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.95,
                      end: 1.0,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: appState.showFirstMenu
                  ? _buildMainMenuGrid(context, appState)
                  : _buildEditPanel(context, appState),
            ),
          ],
        );
      },
    );
  }

  /// Builds the main grid of editing options (Ayahs, Text, Media, etc.).
  Widget _buildMainMenuGrid(BuildContext context, AppState appState) {
    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': CupertinoIcons.doc_text_fill,
        'label': 'الآيات',
        'index': 0,
        'visible': true,
      },
      {
        'icon': CupertinoIcons.textbox,
        'label': 'النصوص',
        'index': 1,
        'visible': appState.mySelectPRO != TypeProject.audio,
      },
      _getMediaMenuItem(appState),

        {
          'icon': CupertinoIcons.photo_fill_on_rectangle_fill,
          'label': 'إعدادات',
          'index': 3,
          'visible': appState.mySelectPRO != TypeProject.audio,
        },
     {
        'icon': CupertinoIcons.wand_stars_inverse,
        'label': 'التأثيرات',
        'index': 4,
        'visible': appState.mySelectPRO != TypeProject.audio ,
      },
    {
        'icon': CupertinoIcons.add,
        'label': 'إضافة نص',
        'index': 5,
        'visible': appState.mySelectPRO != TypeProject.audio,
      },
    ];

    return GlassyContainer(
      blur: appState.blurUIS,
      key: const ValueKey('MainMenuGrid'),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: menuItems.where((item) => item['visible']).map((item) {
          bool isSelected = appState.menu_edit == item['index'];
          return _MenuButton(
            icon: item['icon'],
            label: item['label'],
            isSelected: isSelected,
            onTap: () {
              appState.menu_edit_click(item['index']);
              appState.showFirstMenuChange(false);
            },
          );
        }).toList(),
      ),
    );
  }

  Map<String, dynamic> _getMediaMenuItem(AppState appState) {
    switch (appState.mySelectPRO) {
      case TypeProject.myAudio:
        return {
          'icon': CupertinoIcons.mic_fill,
          'label': 'الصوتيات',
          'index': 2,
          'visible': true,
        };
      case TypeProject.edit:
        return {
          'icon': Icons.view_timeline_rounded,
          'label': 'الوقت',
          'index': 2,
          'visible': true,
        };
      case TypeProject.audio:
        return {
          'icon': CupertinoIcons.speaker_2_fill,
          'label': 'الصوتيات',
          'index': 2,
          'visible': true,
        };
      default:
        return {
          'icon': CupertinoIcons.photo_fill_on_rectangle_fill,
          'label': 'الخلفية',
          'index': 2,
          'visible': true,
        };
    }
  }


  Widget _buildEditPanel(BuildContext context, AppState appState) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    MediaQueryData mediaQuery = MediaQuery.of(context);
    double panelHeight = mediaQuery.size.height/1.6;
    if (appState.menu_edit == 0) panelHeight = 350;

    return GlassyContainer(
      blur: appState.blurUIS,
      key: ValueKey('EditPanel_${appState.menu_edit}'),
      height: panelHeight,
      borderRadiusValue: 0,
      tintColor: theme.scaffoldBackgroundColor.withOpacity(
        isDark ? 0.85 : 0.75,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(CupertinoIcons.chevron_back),
                  tooltip: 'رجوع',
                  onPressed: () => appState.showFirstMenuChange(true),
                ),

                !appState.showFirstMenu
                    ?

                _PlayerControlBar(appState: appState)
                    : SizedBox.shrink(),
              ],
            ),
          ),
          const Divider(height: 0.0, thickness: 0.0),
          Expanded(
            child: IndexedStack(
              index: appState.menu_edit,
              children: [
                const AyahsEdit(),
                TextEditWidget(appState: appState),
                _getMediaWidget(appState),
                const VideoEditWidget(),
                Effects(appState: appState),
                buildAddTextPanel(context, appState),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getMediaWidget(AppState appState) {
    switch (appState.mySelectPRO) {
      case TypeProject.myAudio:
        return MyAudioRecord(appState: appState);
      case TypeProject.edit:
        return EditVideo(appState: appState);
      case TypeProject.audio:
        return const VideoEditWidget();
      default:
        return MediaEdit(appState: appState);
    }
  }
}

/// A dedicated widget for the bottom player control bar.

/// A dedicated widget for the bottom player control bar.
class _PlayerControlBar extends StatelessWidget {
  const _PlayerControlBar({required this.appState});
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassyContainer(
      blur: appState.blurUIS,
      margin: EdgeInsets.all(
        appState.showFirstMenu ? 12 : 0,),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 2,), // Reduced vertical padding
      child: Row(
        mainAxisAlignment: appState.showFirstMenu
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.skip_next_rounded, size: 24),
            onPressed: () {
              int nextAyah = appState.selectAyah + 1;
              if (nextAyah > appState.toAyah) {
                appState.selectAyah_click(appState.fromAyah);
              } else {
                appState.selectAyah_click(nextAyah);
              }
            },
          ), // Reduced size
          // Previous Button
         // Reduced size
          // Play/Pause Button
          if (appState.mySelectPRO != TypeProject.audio) _PlayPauseButton(
            isPlaying: appState.playViewPort,
            onTap: () {
              if (appState.playViewPort) {
                appState.playViewPortChange(false);
              } else {
                appState.playViewPortChange(true);
              }
            },
          ),

          IconButton(
            icon: const Icon(Icons.skip_previous_rounded, size: 24),
            onPressed: () {
              int previousAyah = appState.selectAyah - 1;
              if (previousAyah < appState.fromAyah) {
                appState.selectAyah_click(appState.fromAyah);
              } else {
                appState.selectAyah_click(previousAyah);
              }
            },
          ),
          const SizedBox(width: 0), // Reduced spacing
          // Ayah Selector Dropdown
          Center(
            child: SizedBox(
              width: 100,
              height: 50,
              // مثلا عرض ثابت
              child: DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: theme.colorScheme.surface.withOpacity(0.1),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ), // Reduced vertical padding
                ),
                value: appState.ayahsNum.contains(appState.selectAyah)
                    ? appState.selectAyah
                    : null,
                dropdownColor: theme.cardColor,
                icon: const Icon(Icons.arrow_drop_down_rounded, size: 16),
                items: List.generate(appState.ayahs.length, (index) {
                  int ayahNum = appState.ayahsNum[index];
                  String displayValue = "آية $ayahNum";
                  if (ayahNum == 1000) displayValue = "البسملة";
                  return DropdownMenuItem<int>(
                    value: ayahNum,
                    child: Text(displayValue, overflow: TextOverflow.ellipsis),
                  );
                }),
                onChanged: (int? newValue) {
                  if (newValue != null) appState.selectAyah_click(newValue);
                },
              ),
            ),
          ),
          if (appState.mySelectPRO != TypeProject.audio)   Tooltip(
            message: appState.applyAllTextSettings
                ? 'إلغاء تطبيق الإعدادات على كل النصوص'
                : 'تطبيق الإعدادات على كل النصوص',
            child: IconButton(
              icon: Icon(
                appState.applyAllTextSettings
                    ? Icons.layers_rounded
                    : Icons.layers_clear_rounded,
                color: appState.applyAllTextSettings
                    ? theme.colorScheme.primary
                    : theme.iconTheme.color?.withOpacity(0.7),
              ),
              onPressed: () {
                final int index = appState.ayahsNum.indexOf(
                  appState.selectAyah,
                );
                final currentSettings =
                    (index != -1 && index < appState.ayahsModel.length)
                    ? appState.ayahsModel[index]
                    : TextSettingsModel();
                appState.applySettingsAllText(
                  !appState.applyAllTextSettings,
                  currentSettings,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A reusable glassy button for the main menu grid.
class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 100,
          height: 90,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(isSelected ? 0.2 : 0.05),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onTap;
  const _PlayPauseButton({required this.isPlaying, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40, // Reduced size
        height: 40, // Reduced size
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colorScheme.primary,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.5),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Icon(
            isPlaying ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
            color: theme.colorScheme.onPrimary,
            size: 28, // Reduced size
          ),
        ),
      ),
    );
  }
}
