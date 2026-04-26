import 'dart:io';
import 'dart:ui'; // Required for ImageFilter
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:videoquran/UI/widgets/ListMy.dart'; // Ensure correct path
import 'package:provider/provider.dart';
import 'package:videoquran/service/AppState.dart'; // Ensure correct path
import 'package:videoquran/service/apis.dart';

class AyahsEdit extends StatefulWidget {
  const AyahsEdit({super.key});

  @override
  _AyahsEditState createState() => _AyahsEditState();
}

class _AyahsEditState extends State<AyahsEdit> {
  int? _selectedFromAyah;
  int? _selectedToAyah;
  late int _selectedSurahIndex;
  late String _selectedReciterId;
  late String _selectedReciterName;
  late String _selectedTafseerId;
  late String _selectedTafseerName;

  final GlobalKey<FormFieldState> _fromAyahKey = GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> _toAyahKey = GlobalKey<FormFieldState>();

  @override
  void initState() {
    super.initState();
    // Initialize state from Provider without listening to changes here
    final appState = Provider.of<AppState>(context, listen: false);
    _selectedSurahIndex = appState.selectSurah - 1;
    _selectedReciterId = appState.selectedReciter;
    _selectedReciterName = appState.selectedNameReciter;
    _selectedTafseerId = appState.selectedIDtafser;
    _selectedTafseerName = appState.selectedNametafser;

    // Validate and set initial Ayah values
    final currentTotalAyahs = surahs[_selectedSurahIndex]['ayahs'] as int;
    if (appState.fromAyah >= 1 && appState.fromAyah <= currentTotalAyahs) {
      _selectedFromAyah = appState.fromAyah;
    }
    if (appState.toAyah >= (_selectedFromAyah ?? 1) &&
        appState.toAyah <= currentTotalAyahs) {
      _selectedToAyah = appState.toAyah;
    }
  }

  // A beautifully crafted glassy selection button.
  // Uses BackdropFilter for a true frosted glass effect.
  Widget _buildGlassySelectionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required bool isSelected,
    required String tooltip,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final selectedColor = colorScheme.primary;
    final backgroundColor = isSelected
        ? selectedColor.withOpacity(isDark ? 0.25 : 0.15)
        : (isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.white.withOpacity(0.2));
    final foregroundColor = isSelected
        ? selectedColor
        : (isDark ? Colors.white70 : Colors.black87);
    final borderColor = isSelected
        ? selectedColor.withOpacity(0.4)
        : (isDark
              ? Colors.white.withOpacity(0.15)
              : Colors.white.withOpacity(0.3));

    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child:  InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: foregroundColor, size: 18),
                  const SizedBox(width: 8),

                  Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: foregroundColor,
                    ),
                  ),

                  if (isSelected && icon != CupertinoIcons.book_fill) ...[
                    const SizedBox(width: 4),
                    Icon(
                      CupertinoIcons.check_mark_circled_solid,
                      size: 14,
                      color: selectedColor.withOpacity(0.8),
                    ),
                  ],
                ],
              ),
            ),
      )),
    );
  }

  // A glassy dropdown field that feels integrated and modern.
  Widget _buildGlassyDropdownField({
    required String hint,
    required int? value,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?> onChanged,
    required bool enabled,
    required GlobalKey<FormFieldState> key,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = isDark ? Colors.white : Colors.black;

    return IgnorePointer(
      ignoring: !enabled,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.4,
        duration: const Duration(milliseconds: 300),
        child:  Container(
              decoration: BoxDecoration(
                color: (isDark ? Colors.black : Colors.white).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child:  DropdownButtonFormField<int>(
                key: key,
                value: value,
                items: items,
                onChanged: enabled ? onChanged : null,
                style: TextStyle(
                  color: baseColor.withOpacity(0.85),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: baseColor.withOpacity(0.6),
                ),
                decoration:  InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(
                    color: baseColor.withOpacity(0.5),
                    fontSize: 13.5,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  border: InputBorder.none,
                ),
                dropdownColor: (isDark ? Colors.grey[850] : Colors.white)
                    ?.withOpacity(0.95),
              ),
            ),
          ),

    );
  }

  // A fully glassy dialog for an immersive selection experience.
  void _showSelectionDialog<T>({
    required AppState appState,
    required BuildContext context,
    required String title,
    required List<Map<String, dynamic>> items,
    required String nameKey,
    required String idKey,
    required T currentSelectedId,
    required Function(Map<String, dynamic>) onSelected,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: appState.blurUIS,
            sigmaY: appState.blurUIS,
          ), // 🔥 Blur للخلفية بالكامل
          child: Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: Colors.white.withOpacity(0.15), width: 1),
            ),
            backgroundColor: (isDark ? Colors.grey[900] : Colors.white)
                ?.withOpacity(0.5),
            elevation: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                    const Divider(
                      height: 1,
                      thickness: 0.5,
                      color: Colors.white24,
                    ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 0,
                          color: Colors.white.withOpacity(0.1),
                          indent: 20,
                          endIndent: 20,
                        ),
                        itemBuilder: (ctx, index) {
                          final item = items[index];
                          final bool isSelected =
                              item[idKey] == currentSelectedId;
                          return Material(
                            color: isSelected
                                ? theme.colorScheme.primary.withOpacity(0.2)
                                : Colors.transparent,
                            child: ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 6,
                              ),
                              title: Directionality(
                                textDirection: TextDirection.rtl,
                                child: Text(
                                  item[nameKey] ?? '؟',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : (isDark
                                              ? Colors.white
                                              : Colors.black.withOpacity(0.8)),
                                  ),
                                ),
                              ),
                              trailing: isSelected
                                  ? Icon(
                                      CupertinoIcons.check_mark,
                                      color: theme.colorScheme.primary,
                                      size: 18,
                                    )
                                  : null,
                              onTap: () {
                                onSelected(item);
                                Navigator.pop(context);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showReciterSelectionDialog(BuildContext context, AppState appState) {
    List<Map<String, dynamic>> reciteres = List.from(
      reciters,
    ); // Create a mutable copy
    if (appState.mySelectPRO != TypeProject.myAudio) {
      reciteres.removeWhere((reciter) => reciter["identifier"] == "ar.you");
    }
    _showSelectionDialog<String>(
      appState: appState,
      context: context,
      title: 'اختر القارئ',
      items: reciteres,
      nameKey: 'name',
      idKey: 'identifier',
      currentSelectedId: _selectedReciterId,
      onSelected: (reciter) {
        final String id = reciter["identifier"];
        final String name = reciter["name"];
        if (mounted)
          setState(() {
            _selectedReciterId = id;
            _selectedReciterName = name;
          });
        appState.selectedReciter_select(id, name);
      },
    );
  }

  void _showTafseerSelectionDialog(BuildContext context, AppState appState) {
    _showSelectionDialog<String>(
      appState: appState,
      context: context,
      title: 'اختر التفسير',
      items: tafser,
      nameKey: 'name',
      idKey: 'identifier',
      currentSelectedId: _selectedTafseerId,
      onSelected: (tafseer) {
        final String id = tafseer["identifier"];
        final String name = tafseer["name"];
        if (mounted)
          setState(() {
            _selectedTafseerId = id;
            _selectedTafseerName = name;
          });
        appState.selectedTafser_select(id, name);
      },
    );
  }

  Future<void> _pickVideo(AppState appState) async {
    final result = await FilePicker.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );
    if (result != null && result.files.isNotEmpty) {
      appState.selectVideoEditFile(File(result.files.single.path!));
      appState.initControllerVideo(appState.videoEditFile, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final currentSurahData = surahs[appState.selectSurah - 1];
    final int totalAyahs = currentSurahData["ayahs"];
    final String currentSurahName = currentSurahData["name"];
    final String surahButtonLabel = "$currentSurahName ($totalAyahs)";
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      color: isDark
          ? Colors.black.withOpacity(0.1)
          : Colors.black.withOpacity(0.03),
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                if (appState.mySelectPRO == TypeProject.edit)
                  _buildGlassySelectionButton(
                    icon: CupertinoIcons.video_camera_solid,
                    label: "اختر الفيديو",
                    tooltip: "اختر مقطع فيديو من جهازك",
                    isSelected: appState.videoEditFile.path.isNotEmpty,
                    onPressed: () => _pickVideo(appState),
                  ),
                _buildGlassySelectionButton(
                  icon: CupertinoIcons.book_fill,
                  label: surahButtonLabel,
                  tooltip: "اختر السورة",
                  isSelected: true,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) =>
                          ListMy(getlist: surahs, appState: appState),
                    );
                    setState(() {


                      _selectedFromAyah = 1;
                      _selectedToAyah = 1;
                    });
                  },
                ),
                if (appState.mySelectPRO == TypeProject.video ||
                    appState.mySelectPRO == TypeProject.audio)
                  _buildGlassySelectionButton(
                    icon: CupertinoIcons.person_fill,
                    label: _selectedReciterName.isNotEmpty
                        ? _selectedReciterName
                        : "اختر القارئ",
                    tooltip: "اختر القارئ",
                    isSelected: _selectedReciterName.isNotEmpty,
                    onPressed: () =>
                        _showReciterSelectionDialog(context, appState),
                  ),
                if (appState.mySelectPRO != TypeProject.audio)   _buildGlassySelectionButton(
                  icon: CupertinoIcons.text_bubble_fill,
                  label: _selectedTafseerName.isNotEmpty
                      ? _selectedTafseerName
                      : "اختر التفسير",
                  tooltip: "اختر التفسير",
                  isSelected: _selectedTafseerName.isNotEmpty,
                  onPressed: () =>
                      _showTafseerSelectionDialog(context, appState),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildGlassyDropdownField(
                    key: _fromAyahKey,
                    hint: 'من الآية',
                    value: _selectedFromAyah,
                    enabled: true,
                    items: List.generate(_selectedToAyah ?? totalAyahs, (
                      index,
                    ) {
                      final ayahNum = index + 1;
                      return DropdownMenuItem(
                        value: ayahNum,
                        child: Text("آية رقم $ayahNum"),
                      );
                    }),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedFromAyah = value;
                        if (_selectedToAyah != null &&
                            _selectedToAyah! < value) {
                          _selectedToAyah = null;
                          _toAyahKey.currentState?.reset();
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildGlassyDropdownField(
                    key: _toAyahKey,
                    hint: 'إلى الآية',
                    value: _selectedToAyah,
                    enabled: _selectedFromAyah != null,
                    items: _selectedFromAyah == null
                        ? []
                        : List.generate(totalAyahs - _selectedFromAyah! + 1, (
                            index,
                          ) {
                            final ayahNum = _selectedFromAyah! + index;
                            return DropdownMenuItem(
                              value: ayahNum,
                              child: Text("آية رقم $ayahNum"),
                            );
                          }),
                    onChanged: (value) {
                      setState(() {
                        _selectedToAyah = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Tooltip(
                    message: "تحديد جميع آيات السورة المختارة",
                    child: _GlassyActionButton(
                      onPressed: () {
                        setState(() {
                          _selectedFromAyah = 1;
                          _selectedToAyah = totalAyahs;
                        });
                        appState.selectAyahs(1, totalAyahs);
                      },
                      child: const FittedBox(child:  Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.book_circle, size: 18),
                          SizedBox(width: 8),
                          Text("السورة كاملة"),
                        ],
                      )),
                    ),
                  ),
                ),
                if (!(appState.fromAyah == _selectedFromAyah &&
                    appState.toAyah == _selectedToAyah)) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Tooltip(
                      message: "تأكيد اختيار الآيات والقارئ والتفسير",
                      child: _GlassyActionButton(
                        onPressed:
                            (_selectedFromAyah != null &&
                                _selectedToAyah != null)
                            ? () {
                                appState.selectSurah_click(
                                  appState.selectSurah,
                                );
                                appState.selectAyahs(
                                  _selectedFromAyah!,
                                  _selectedToAyah!,
                                );
                              }
                            : null,
                        isPrimary: true,
                        child: const  FittedBox(child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.check_mark_circled_solid,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text("تأكيد"),
                          ],
                        )),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// A dedicated, reusable glassy action button widget.
class _GlassyActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool isPrimary;

  const _GlassyActionButton({
    required this.onPressed,
    required this.child,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final backgroundColor = isPrimary
        ? colorScheme.primary
        : (isDark
              ? Colors.white.withOpacity(0.12)
              : Colors.white.withOpacity(0.4));

    final foregroundColor = isPrimary
        ? (colorScheme.onPrimary)
        : (isDark ? Colors.white70 : Colors.black87);

    final double elevation = isPrimary ? 4.0 : 0.0;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        foregroundColor: foregroundColor,
        backgroundColor: backgroundColor,
        disabledBackgroundColor: backgroundColor.withOpacity(0.5),
        elevation: elevation,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: isPrimary
              ? BorderSide.none
              : BorderSide(color: Colors.white.withOpacity(0.2), width: 1),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      child: child,
    );
  }
}
