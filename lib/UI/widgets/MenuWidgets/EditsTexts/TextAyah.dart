import 'dart:io';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:videoquran/Model/textSettingsModel.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:videoquran/service/apis.dart';
import 'package:videoquran/service/services.dart';

// --- Styling Constants ---
const Duration _kAnimationDuration = Duration(milliseconds: 300);
const double _kGlassBlur = 15.0;
const double _kBorderRadius = 22.0;
const double _kItemSpacing = 16.0;

/// Main build function for the text settings panel.
Widget buildTextSettingsPanel(
  AppState appState,
  TextSettingsModel initialSettings,
  BuildContext context,
) {
  final theme = Theme.of(context);
  final int index = appState.ayahsNum.indexOf(appState.selectAyah);
  final currentSettings = (index != -1 && index < appState.ayahsModel.length)
      ? appState.ayahsModel[index]
      : TextSettingsModel();

  return Column(
    children: [
      Expanded(
        child: AnimatedSwitcher(
          duration: _kAnimationDuration,
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),

          child: IndexedStack(
            key: ValueKey(appState.selectNSRA),
            index: appState.selectNSRA,
            children: [
              _buildTabContent(
                child: _TabText(
                  appState: appState,
                  currentSettings: currentSettings,
                ),
              ),
              _buildTabContent(
                child: TabFont(
                  appState: appState,
                  currentSettings: currentSettings,
                ),
              ),
              _buildTabContent(
                child: _TabShadow(
                  appState: appState,
                  currentSettings: currentSettings,
                ),
              ),
              _buildTabContent(
                child: _TabStroke(
                  appState: appState,
                  currentSettings: currentSettings,
                ),
              ),
              _buildTabContent(
                child: _TabPosition(
                  appState: appState,
                  currentSettings: currentSettings,
                ),
              ),
              _buildTabContent(
                child: _TabJoint(
                  appState: appState,
                  currentSettings: currentSettings,
                ),
              ),
            ],
          ),
        ),
      ),
      _buildSettingsNavigationBar(context, appState, theme),
    ],
  );
}

/// Builds the top bar for selecting Ayah and applying settings to all.

/// Builds the main navigation bar for the settings panel.
Widget _buildSettingsNavigationBar(
  BuildContext context,
  AppState appState,
  ThemeData theme,
) {
  final isDark = theme.brightness == Brightness.dark;
  return  Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor.withOpacity(
              isDark ? 0.7 : 0.8,
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: appState.selectNSRA,
            onTap: appState.selectNSRAChange,
            backgroundColor: Colors.transparent,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: theme.colorScheme.primary,
            unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.6),
            selectedLabelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              height: 1.8,
            ),
            unselectedLabelStyle: const TextStyle(fontSize: 11, height: 1.8),
            iconSize: 22,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.textformat),
                label: "النص",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.font_download_rounded),
                label: "الخط",
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.wand_stars_inverse),
                label: "الظل",
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.square_on_square),
                label: "الحدود",
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.move),
                label: "الموضع",
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.link),
                label: "الملحق",
              ),
            ],
      ),

  );
}

Widget _buildTabContent({required Widget child}) {
  return SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    child: child,
  );
}

// --- Tab Content Widgets ---

class _TabText extends StatelessWidget {
  final AppState appState;
  final TextSettingsModel currentSettings;
  const _TabText({required this.appState, required this.currentSettings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        _GlassyContainer(
          child: Column(
            children: [
              _SliderCard(
                icon: CupertinoIcons.textformat_size,
                title: 'حجم الخط',
                value: currentSettings.fontSize,
                min: 20,
                max: appState.videoConfig.resolution.height,
                onChanged: (value) {
                  currentSettings.fontSize = value;
                  appState.updateTextSettings(currentSettings);
                },
              ),
        const SizedBox(height: _kItemSpacing),
        _GlassyContainer(
          child: Column(
            children: [
              ColorPickerCard(
                icon: CupertinoIcons.paintbrush_fill,
                title: 'لون النص',
                color: currentSettings.textColor,
                onChanged: (color) {
                  currentSettings.textColor = color;
                  appState.updateTextSettings(currentSettings);
                }, appState: appState,
              ),
              const _DividerGlassy(),
              ColorPickerCard(
                icon: CupertinoIcons.color_filter_fill,
                title: 'لون الخلفية',
                color: currentSettings.backColor,
                onChanged: (color) {
                  currentSettings.backColor = color;
                  appState.updateTextSettings(currentSettings);
                }, appState: appState,
              ),
            ],
          ),
        ),
      ],
    )
    )
   ] );
  }
}


class TabFont extends StatefulWidget {
  final AppState appState;
  final TextSettingsModel currentSettings;

  const TabFont({super.key, required this.appState, required this.currentSettings});

  @override
  State<TabFont> createState() => _TabFontState();
}
Future<void> loadDynamicFont(String filePath) async {
  try {
    final File fontFile = File(filePath);
    final List<int> fontBytes = await fontFile.readAsBytes();

    // نستخدم اسم الملف كـ Font Family Name
    final String familyName = filePath.split('/').last;

    final fontLoader = FontLoader(familyName);
    fontLoader.addFont(Future.value(ByteData.view(Uint8List.fromList(fontBytes).buffer)));
    await fontLoader.load();

    print("تم تحميل الخط بنجاح: $familyName");
  } catch (e) {
    print("خطأ في تحميل الخط: $e");
  }
}

class _TabFontState extends State<TabFont> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _loadExternalFonts();
    _tabController = TabController(length: 2, vsync: this);
  }
   List<FileSystemEntity> files =[];
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        _GlassyContainer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(icon: Icon(Icons.font_download), text: "الخطوط"),
                  Tab(icon: Icon(Icons.add_box), text: "إضافة خط"),
                ],
              ),
              SizedBox(
                height: 300,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildFontList(theme),
                      _buildAddFontPlaceholder(theme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildAddFontPlaceholder(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Divider(height: 1),
          Expanded(

            child: ListView.separated(
              padding: const EdgeInsets.only(top: 1, bottom: 100),
              itemCount: files.length+1,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: theme.dividerColor.withOpacity(0.2),
                indent: 20,
                endIndent: 20,
              ),
              itemBuilder: (context, inde) {
                final index = inde>0?inde-1:inde;
                final fontPath = files[index].path;
                final fontname = fontPath.split("/").last;
                final fontName = fontname.split(".").first;
                final isSelected = fontname == widget.currentSettings.fontFamily;

                return inde==0?ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  title: Text(
                      "اختر خط من الجهاز"),
                  trailing:  Icon(Icons.file_upload,),
               onTap:  () async {
                 try {
                   FilePickerResult? result = await FilePicker.pickFiles(
                     type: FileType.custom,
                     allowedExtensions: ['ttf', 'otf'],
                   );

                   if (result != null && result.files.single.path != null) {
                     File file = File(result.files.single.path!);
                     String fileName = result.files.single.name;

                     final directory = await getAppStoragePath();
                     // إنشاء المجلد إذا لم يكن موجوداً
                     final folder = Directory('${directory}/data/fonts');
                     if (!await folder.exists()) {
                       await folder.create(recursive: true);
                     }

                     final File newFile = await file.copy('${folder.path}/$fileName');

                     // تحديث الواجهة فوراً
                     setState(() {
                       // هنا نقوم باستدعاء دالة تحديث القائمة (سنكتبها بالأسفل)
                       _loadExternalFonts();
                     });

                     ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(content: Text('تم حفظ الخط في: $fileName')),
                     );
                   }
                 } catch (e) {
                   print("Error saving font: $e");
                 }
               },

                ):ListTile(
                  selected: isSelected,
                  trailing: isSelected
                      ? Icon(Icons.check, color: theme.colorScheme.primary)
                      : null,
                  title: Text(
                    fontName,
                    style: TextStyle(
                      fontFamily: fontPath,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  onTap: () async {
                    if (fontPath.isNotEmpty) {
                      await loadDynamicFont(fontPath);
                      setState(() {
                        widget.currentSettings.fontFamily = fontPath.split('/').last;
                      });

                      widget.appState.updateTextSettings(widget.currentSettings);
                    }
                  },
                );

              },

            ),
          ),

        ],
      ),
    );
  }
  List<File> externalFonts = [];

// دالة لقراءة الملفات من المجلد
  Future<void> _loadExternalFonts() async {
    final directory = await getAppStoragePath();
    final folder = Directory('${directory}/data/fonts');

    if (await folder.exists()) {
      // جلب كل ملفات ttf و otf
      files = folder.listSync();
      setState(() {
        externalFonts = files
            .whereType<File>()
            .where((f) => f.path.endsWith('.ttf') || f.path.endsWith('.otf'))
            .toList();
      });

    }
  }


  Widget _buildFontList(ThemeData theme) {
    return Container(

      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: fontList.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: theme.dividerColor.withOpacity(0.2),
          indent: 20,
          endIndent: 20,
        ),
        itemBuilder: (context, index) {
          final font = fontList[index];
          final isSelected = font == widget.currentSettings.fontFamily;

          return ListTile(
            // جعل العنصر المختار بلون مختلف قليلاً
            selected: isSelected,

            title: Text(
              fontListNames[index],
              style: TextStyle(
                fontFamily: font,
              ),
            ),
            onTap: () {
              if (font.isNotEmpty) {
                setState(() { // لإعادة بناء الواجهة وتحديث علامة الصح
                  widget.currentSettings.fontFamily = font;
                });
                widget.appState.updateTextSettings(widget.currentSettings);
              }
            },
          );
        },
      ),
    );
  }



}

class _TabShadow extends StatelessWidget {
  final AppState appState;
  final TextSettingsModel currentSettings;
  const _TabShadow({required this.appState, required this.currentSettings});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _GlassyContainer(
          child: _buildGlassySwitch(
            context: context,
            title: "تفعيل ظل للنص",
            value: currentSettings.addTextShadow,
            onChanged: (value) {
              currentSettings.addTextShadow = value;
              appState.updateTextSettings(currentSettings);
            },
            icon: CupertinoIcons.wand_stars_inverse,
          ),
        ),
        AnimatedSize(
          duration: _kAnimationDuration,
          curve: Curves.easeInOut,
          child: !currentSettings.addTextShadow
              ? const SizedBox.shrink()
              : Column(
                  key: const ValueKey('shadow_options'),
                  children: [
                    const SizedBox(height: _kItemSpacing),
                    _GlassyContainer(
                      child: Column(
                        children: [
                          _SliderCard(
                            icon: CupertinoIcons
                                .slider_horizontal_below_rectangle,
                            title: 'ضبابية الظل',
                            value: currentSettings.shadowBlur,
                            min: 0,
                            max: 50,
                            divisions: 10,
                            onChanged: (value) {
                              currentSettings.shadowBlur = value;
                              appState.updateTextSettings(currentSettings);
                            },
                          ),
                          const _DividerGlassy(),
                          ColorPickerCard(
                            icon: CupertinoIcons.paintbrush,
                            title: 'لون الظل',
                            color: currentSettings.shadowColor,
                            onChanged: (color) {
                              currentSettings.shadowColor = color;
                              appState.updateTextSettings(currentSettings);
                            }, appState: appState,
                          ),
                          const _DividerGlassy(),
                          _VectorControl(
                            icon: CupertinoIcons.move,
                            title: 'إزاحة الظل (أفقي / رأسي)',
                            xValue: currentSettings.shadowOffset.dx,
                            yValue: currentSettings.shadowOffset.dy,
                            min: -20,
                            max: 20,
                            onXChanged: (value) {
                              currentSettings.shadowOffset = Offset(
                                value,
                                currentSettings.shadowOffset.dy,
                              );
                              appState.updateTextSettings(currentSettings);
                            },
                            onYChanged: (value) {
                              currentSettings.shadowOffset = Offset(
                                currentSettings.shadowOffset.dx,
                                value,
                              );
                              appState.updateTextSettings(currentSettings);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _TabStroke extends StatelessWidget {
  final AppState appState;
  final TextSettingsModel currentSettings;
  const _TabStroke({required this.appState, required this.currentSettings});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _GlassyContainer(
          child: _buildGlassySwitch(
            context: context,
            title: "تفعيل حدود للنص",
            value: currentSettings.addTextStroke,
            onChanged: (value) {
              currentSettings.addTextStroke = value;
              appState.updateTextSettings(currentSettings);
            },
            icon: CupertinoIcons.square_on_square,
          ),
        ),
        AnimatedSize(
          duration: _kAnimationDuration,
          curve: Curves.easeInOut,
          child: !currentSettings.addTextStroke
              ? const SizedBox.shrink()
              : Column(
                  key: const ValueKey('stroke_options'),
                  children: [
                    const SizedBox(height: _kItemSpacing),
                    _GlassyContainer(
                      child: Column(
                        children: [
                          _SliderCard(
                            icon: CupertinoIcons
                                .line_horizontal_3_decrease_circle,
                            title: 'عرض الحدود',
                            value: currentSettings.strokeBlur,
                            min: 0.0,
                            max: 10,
                            divisions: 20,
                            onChanged: (value) {
                              currentSettings.strokeBlur = value;
                              appState.updateTextSettings(currentSettings);
                            },
                          ),
                          const _DividerGlassy(),
                          ColorPickerCard(
                            icon: CupertinoIcons.paintbrush,
                            title: 'لون الحدود',
                            color: currentSettings.colorStroke,
                            onChanged: (color) {
                              currentSettings.colorStroke = color;
                              appState.updateTextSettings(currentSettings);

                            }, appState: appState,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _TabPosition extends StatelessWidget {
  final AppState appState;
  final TextSettingsModel currentSettings;
  const _TabPosition({required this.appState, required this.currentSettings});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _GlassyContainer(
          child: _buildGlassySwitch(
            context: context,
            title: 'توسيط النص أفقيًا',
            value: currentSettings.centerText,
            onChanged: (value) {
              currentSettings.centerText = value;
              appState.updateTextSettings(currentSettings);
            },
            icon: CupertinoIcons.text_aligncenter,
          ),
        ),
        const SizedBox(height: _kItemSpacing),
        _GlassyContainer(
          child: Opacity(
            opacity: currentSettings.centerText ? 0.4 : 1.0,
            child: IgnorePointer(
              ignoring: currentSettings.centerText,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: _VectorControl(
                  icon: CupertinoIcons.move,
                  title: 'الموضع المخصص (أفقي / رأسي)',
                  xValue: currentSettings.position.dx,
                  yValue: currentSettings.position.dy,
                  xMin: -appState.videoConfig.resolution.width,
                  xMax: appState.videoConfig.resolution.width,
                  yMin: -appState.videoConfig.resolution.height,
                  yMax: appState.videoConfig.resolution.height,
                  onXChanged: (value) {
                    currentSettings.position = Offset(
                      value,
                      currentSettings.position.dy,
                    );
                    appState.updateTextSettings(currentSettings);
                  },
                  onYChanged: (value) {
                    currentSettings.position = Offset(
                      currentSettings.position.dx,
                      value,
                    );
                    appState.updateTextSettings(currentSettings);
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TabJoint extends StatelessWidget {
  final AppState appState;
  final TextSettingsModel currentSettings;
  const _TabJoint({required this.appState, required this.currentSettings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool showNumAyahOptions = currentSettings.addNumAyah;
    final bool showQusOptions = currentSettings.addQus;

    return Column(
      children: [
        _GlassyContainer(
          child: Column(
            children: [
              if (appState.selectSurah != 1 && appState.selectSurah != 9) ...[
                _buildGlassyCheckbox(
                  context: context,
                  title: "إظهار البسملة في البداية",
                  value: appState.basmalla,
                  onChanged: (b) => appState.basmallaChange(b!),
                ),
                const _DividerGlassy(),
              ],
              _buildGlassyCheckbox(
                context: context,
                title: "إظهار رقم الآية",
                value: currentSettings.addNumAyah,
                onChanged: (b) {
                  currentSettings.addNumAyah = b!;
                  appState.updateTextSettings(currentSettings);
                },
              ),
              const _DividerGlassy(),
              _buildGlassyCheckbox(
                context: context,
                title: "إضافة أقواس للآية",
                value: currentSettings.addQus,
                onChanged: (b) {
                  currentSettings.addQus = b!;
                  appState.updateTextSettings(currentSettings);
                },
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: _kAnimationDuration,
          curve: Curves.easeInOut,
          child: !showNumAyahOptions
              ? const SizedBox.shrink()
              : Column(
                  key: const ValueKey('num_ayah_options'),
                  children: [
                    const SizedBox(height: _kItemSpacing),
                    _GlassyContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SettingsSectionTitleSmall(
                            title: "تنسيق رقم الآية",
                          ),
                          _SliderCard(
                            icon: CupertinoIcons.textformat_size,
                            title: 'حجم رقم الآية',
                            value: currentSettings.sizeNumAyah,
                            min: 15,
                            max: 100,
                            divisions: 17,
                            onChanged: (value) {
                              currentSettings.sizeNumAyah = value;
                              appState.updateTextSettings(currentSettings);
                            },
                          ),
                          const _DividerGlassy(),
                          ColorPickerCard(
                            icon: CupertinoIcons.paintbrush,
                            title: 'لون رقم الآية',
                            color: currentSettings.colorNumAyah,
                            onChanged: (color) {
                              currentSettings.colorNumAyah = color;
                              appState.updateTextSettings(currentSettings);
                            },
                            appState: appState,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        AnimatedSize(
          duration: _kAnimationDuration,
          curve: Curves.easeInOut,
          child: !showQusOptions
              ? const SizedBox.shrink()
              : Column(
                  key: const ValueKey('qus_options'),
                  children: [
                    const SizedBox(height: _kItemSpacing),
                    _GlassyContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SettingsSectionTitleSmall(
                            title: "تنسيق الأقواس",
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'شكل الأقواس',
                                border: InputBorder.none,
                                prefixIcon: Icon(
                                  CupertinoIcons.textformat_abc_dottedunderline,
                                  size: 20,
                                  color: theme.iconTheme.color?.withOpacity(
                                    0.7,
                                  ),
                                ),
                              ),
                              value:
                                  "${currentSettings.qusStart}${currentSettings.qusEnd}",
                              items: ["{}", "[]", "()", "<>", "﴿﴾"]
                                  .map(
                                    (pair) => DropdownMenuItem(
                                      value: pair,
                                      child: Text(
                                        pair,
                                        style: TextStyle(
                                          fontFamily: currentSettings.fontQus,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (String? newValue) {
                                if (newValue != null && newValue.length == 2) {
                                  currentSettings.qusStart = newValue[0];
                                  currentSettings.qusEnd = newValue[1];
                                  appState.updateTextSettings(currentSettings);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

// --- Reusable Helper Widgets ---

class _GlassyContainer extends StatelessWidget {
  final Widget child;
  const _GlassyContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.white.withOpacity(0.4);

    return ClipRRect(
      borderRadius: BorderRadius.circular(_kBorderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _kGlassBlur, sigmaY: _kGlassBlur),
        child: Container(
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(_kBorderRadius),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1.0,
            ),
          ),
          child: child,
        ),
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

Widget _buildGlassySwitch({
  required BuildContext context,
  required String title,
  required IconData icon,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  final theme = Theme.of(context);
  return SwitchListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
    title: Text(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    ),
    value: value,
    onChanged: onChanged,
    secondary: Icon(icon, color: theme.iconTheme.color?.withOpacity(0.8)),
    activeColor: theme.colorScheme.primary,
    dense: true,
  );
}

Widget _buildGlassyCheckbox({
  required BuildContext context,
  required String title,
  required bool value,
  required ValueChanged<bool?> onChanged,
}) {
  return CheckboxListTile(
    title: Text(title, style: const TextStyle(fontSize: 14)),
    value: value,
    onChanged: onChanged,
    activeColor: Theme.of(context).colorScheme.primary,
    controlAffinity: ListTileControlAffinity.leading,
    dense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
    visualDensity: VisualDensity.compact,
  );
}

class _SettingsSectionTitleSmall extends StatelessWidget {
  final String title;
  const _SettingsSectionTitleSmall({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary.withOpacity(0.9),
        ),
      ),
    );
  }
}

enum PickerType { standard, material }

class ColorPickerCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final ValueChanged<Color> onChanged;
  final AppState appState;

  const ColorPickerCard({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.onChanged,
    required this.appState,
  });

  void _showColorPicker(BuildContext context) {
    Color pickedColor = color;
    PickerType selectedPickerType = PickerType.standard;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBackgroundColor = isDark
        ? Colors.grey[850]!.withOpacity(0.8)
        : Colors.white.withOpacity(0.85);
    final borderColor = isDark ? Colors.white24 : Colors.black12;
    final textColor = isDark ? Colors.white : Colors.black87;

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            Widget buildPicker() {
              switch (selectedPickerType) {
                case PickerType.material:
                  return MaterialPicker(
                    pickerColor: pickedColor,
                    onColorChanged: (c) => setState(() => pickedColor = c),
                    enableLabel: true,
                  );
                default:
                  return ColorPicker(
                    pickerColor: pickedColor,
                    onColorChanged: (c) => setState(() => pickedColor = c),
                    pickerAreaHeightPercent: 0.7,
                    enableAlpha: true,
                    displayThumbColor: true,
                    labelTypes: const [
                      ColorLabelType.rgb,
                      ColorLabelType.hex,
                      ColorLabelType.hsv,
                    ],
                    labelTextStyle: TextStyle(
                      color: textColor.withOpacity(0.9),
                      fontSize: 12,
                    ),
                    colorPickerWidth: 300,
                  );
              }
            }

            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: appState.blurUIS, sigmaY: appState.blurUIS),
                  child: Container(
                    decoration: BoxDecoration(
                      color: dialogBackgroundColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor, width: 1.0),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(color: textColor),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        SegmentedButton<PickerType>(
                          segments: const <ButtonSegment<PickerType>>[
                            ButtonSegment<PickerType>(
                              value: PickerType.standard,
                              label: Text('مخصص'),
                              icon: Icon(Icons.palette_outlined),
                            ),
                            ButtonSegment<PickerType>(
                              value: PickerType.material,
                              label: Text('طبقات'),
                              icon: Icon(Icons.style_outlined),
                            ),
                          ],
                          selected: <PickerType>{selectedPickerType},
                          onSelectionChanged: (Set<PickerType> newSelection) =>
                              setState(
                                () => selectedPickerType = newSelection.first,
                              ),
                          style: SegmentedButton.styleFrom(
                            backgroundColor: isDark
                                ? Colors.black26
                                : Colors.white38,
                            foregroundColor: textColor.withOpacity(0.9),
                            selectedForegroundColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                            selectedBackgroundColor: isDark
                                ? Colors.black45
                                : Colors.white70,
                            side: BorderSide(color: borderColor),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Container(
                              key: ValueKey(selectedPickerType),
                              child: buildPicker(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: textColor.withOpacity(0.8),
                              ),
                              child: Text(
                                MaterialLocalizations.of(
                                  dialogContext,
                                ).cancelButtonLabel,
                              ),
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: textColor.withOpacity(0.8),
                              ),
                              child: Text(
                                MaterialLocalizations.of(
                                  dialogContext,
                                ).okButtonLabel,
                              ),
                              onPressed: () {
                                onChanged(pickedColor);
                                Navigator.of(dialogContext).pop();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.iconTheme.color?.withOpacity(0.8)),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: GestureDetector(
        onTap: () => _showColorPicker(context),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: theme.dividerColor.withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
        ),
      ),
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: () => _showColorPicker(context),
    );
  }
}

class _SliderCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  const _SliderCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: theme.iconTheme.color?.withOpacity(0.8), size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Slider(
                  value: value,
                  min: min,
                  max: max,
                  divisions: divisions,
                  label: value.toStringAsFixed(1),
                  onChanged: onChanged,
                ),
              ],
            ),
          ),
          Text(value.toStringAsFixed(0), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _VectorControl extends StatelessWidget {
  final IconData icon;
  final String title;
  final double xValue;
  final double yValue;
  final double? min;
  final double? max;
  final double? xMin;
  final double? xMax;
  final double? yMin;
  final double? yMax;
  final ValueChanged<double> onXChanged;
  final ValueChanged<double> onYChanged;

  const _VectorControl({
    required this.icon,
    required this.title,
    required this.xValue,
    required this.yValue,
    this.min,
    this.max,
    this.xMin,
    this.xMax,
    this.yMin,
    this.yMax,
    required this.onXChanged,
    required this.onYChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: theme.iconTheme.color?.withOpacity(0.8),
                size: 22,
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text("X:", style: TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  value: xValue,
                  min: xMin ?? -50,
                  max: xMax ?? 50,
                  label: xValue.toStringAsFixed(1),
                  onChanged: onXChanged,
                ),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  xValue.toStringAsFixed(1),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Text("Y:", style: TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  value: yValue,
                  min: yMin ?? -50,
                  max: yMax ?? 50,
                  label: yValue.toStringAsFixed(1),
                  onChanged: onYChanged,
                ),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  yValue.toStringAsFixed(1),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
