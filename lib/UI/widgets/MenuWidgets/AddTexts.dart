import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../Model/textSettingsModel.dart';
import '../../../service/AppState.dart';
import '../glassyContainer.dart';

const double _kBorderRadius = 28.0;

Widget buildAddTextPanel(BuildContext context, AppState appState) {
  final index = appState.ayahsNum.indexOf(appState.selectAyah);
  if (index == -1) return const SizedBox.shrink();

  final settings = appState.applyAllTextSettings
      ? appState.textSettings
      : appState.ayahsModel[index];

  final bool canAddTafsir = !settings.addTafser;
  final bool canAddTitle = !settings.addTitle;

  return Padding(
    padding: const EdgeInsets.all(16.0),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Display for currently added texts
        GlassyContainer(
          blur: appState.blurUIS,
          child: Column(
            children: [
              if (settings.addTafser)
                _AddedTextCard(
                  onTap: () {
                    appState.changeBT(1);
                    appState.menu_edit_click(1);
                  },
                  icon: CupertinoIcons.text_quote,
                  title: "نص التفسير",
                  onRemove: () {
                    settings.addTafser = false;
                    appState.updateTextSettings(settings);
                  },
                ),
              if (settings.addTafser && settings.addTitle)
                const _DividerGlassy(),
              if (settings.addTitle)
                _AddedTextCard(
                  onTap: () {
                    appState.changeBT(2);
                    appState.menu_edit_click(1);
                  },
                  icon: CupertinoIcons.text_append,
                  title: "نص العنوان",
                  onRemove: () {
                    settings.addTitle = false;
                    appState.updateTextSettings(settings);
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Button to add new texts
        if (canAddTafsir || canAddTitle)
          _AddTextButton(
            appState: appState,
            onTap: () => _showAddTextDialog(context, appState, settings),
          ),

        SizedBox(height: 20),
        if (settings.addTafser) ...[
          GestureDetector(
            onTap: () {
              appState.changeBT(1);
              appState.menu_edit_click(1);
            },
            child: Text("اريد التعديل على شكل  نص التفسير"),
          ),
        ],
        SizedBox(height: 10),
        if (settings.addTitle) ...[
          GestureDetector(
            onTap: () {
              appState.changeBT(2);
              appState.menu_edit_click(1);
            },
            child: Text("اريد التعديل على شكل  نص العنوان"),
          ),
        ],
      ],
    ),
  );
}

void _showAddTextDialog(
  BuildContext context,
  AppState appState,
  TextSettingsModel settings,
) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (context) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: appState.blurUIS, sigmaY: appState.blurUIS),
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_kBorderRadius),
          ),
          backgroundColor: (isDark ? Colors.grey[900] : Colors.white)
              ?.withOpacity(0.6),
          elevation: 0,
          child: GlassyContainer(
          blur: appState.blurUIS,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("إضافة نص جديد", style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                if (!settings.addTafser)
                  ListTile(
                    leading: const Icon(CupertinoIcons.text_quote),
                    title: const Text("إضافة نص التفسير"),
                    onTap: () {
                      settings.addTafser = true;
                      appState.updateTextSettings(settings);
                      Navigator.of(context).pop();
                    },
                  ),
                if (!settings.addTitle)
                  ListTile(
                    leading: const Icon(CupertinoIcons.text_append),
                    title: const Text("إضافة نص العنوان"),
                    onTap: () {
                      settings.addTitle = true;
                      appState.updateTextSettings(settings);
                      Navigator.of(context).pop();
                    },
                  ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("إلغاء"),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _AddTextButton extends StatelessWidget {
  final VoidCallback onTap;
  final AppState appState;

  const _AddTextButton({required this.onTap, required this.appState});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassyContainer(
          blur: appState.blurUIS,
        height: 55,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.add, size: 22),
              SizedBox(width: 8),
              Text(
                "إضافة نص",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddedTextCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onRemove;
  final Function() onTap;

  const _AddedTextCard({
    required this.icon,
    required this.title,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: IconButton(
        icon: const Icon(
          CupertinoIcons.trash,
          color: Colors.redAccent,
          size: 20,
        ),
        onPressed: onRemove,
        tooltip: "إزالة النص",
      ),
    );
  }
}

class _DividerGlassy extends StatelessWidget {
  const _DividerGlassy();
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: Colors.white.withOpacity(0.12),
    );
  }
}
