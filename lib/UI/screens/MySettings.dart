import 'dart:async';
import 'dart:io'; // Required for Directory and Platform checks
import 'dart:ui'; // Required for ImageFilter
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import 'package:videoquran/UI/widgets/glassyContainer.dart';
import 'package:videoquran/service/AppState.dart'; // Ensure correct path
import 'package:videoquran/service/services.dart'; // Ensure correct path and functions exist

import 'package:provider/provider.dart';
import 'package:dio/dio.dart'; // For downloading updates
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
//import 'package:open_file_plus/open_file_plus.dart'; // To open the downloaded APK


class MySettings extends StatefulWidget {
  const MySettings({
    super.key,

  });


  @override
  State<MySettings> createState() => _MySettingsState();
}

class _MySettingsState extends State<MySettings> {
  // Use ValueNotifier for reactive permission status updates




  @override
  void initState() {
    super.initState();

  }


  Widget _buildDeleteCheckbox({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return CheckboxListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: Theme.of(context).colorScheme.primary,
      controlAffinity:
          ListTileControlAffinity.leading, // Checkbox on the right (due to RTL)
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
    );
  }

  Future<bool> _deleteDirectoryContent(
    String path,
    ScaffoldMessengerState scaffoldMessenger,
  ) async {
    // ... (delete logic remains the same as previous response) ...
    final directory = Directory(path);
    try {
      if (await directory.exists()) {
        print("Deleting content of: $path");
        await directory.list().forEach(
          (entity) async => await entity.delete(recursive: true),
        );
        return true;
      } else {
        print("Directory not found for deletion: $path");
        return false;
      }
    } catch (e) {
      print("Error deleting directory content $path: $e");
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text("خطأ أثناء حذف $path"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
  }

  bool showPikerColorTheme=false;


  @override
  Widget build(BuildContext context) {
    var appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    return Scaffold(
      // Add Scaffold for background consistency if needed
      backgroundColor: theme.scaffoldBackgroundColor.withOpacity(
        0.95,
      ), // Slightly transparent bg
      body: ListView(
        padding: const EdgeInsets.symmetric(
          vertical: 15.0,
          horizontal: 10.0,
        ), // Overall padding
        children: [
          // --- Section: General Settings ---
          _SettingsSectionTitle(title: "العام"),
          GlassyContainer(
              blur: appState.blurUIS,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 5,
                  ),
                  title: const Text("الوضع الداكن"),
                  value: appState.isDarkMode,
                  onChanged: (value) => appState.toggleTheme(),
                  secondary: Icon(
                    appState.isDarkMode
                        ? CupertinoIcons.moon_stars_fill
                        : CupertinoIcons.sun_max_fill,
                    color: theme.iconTheme.color,
                  ),
                  activeColor: theme.colorScheme.primary,
                ),
                const _DividerGlassy(),


          // --- Section: Permissions ---
                _SettingsSectionTitle(title: " الواجهة والشكل"),



                      SwitchListTile(
                          activeColor: theme.colorScheme.primary,
                          secondary: Icon(
                            appState.blurUIS!=0
                                ? Icons.blur_on
                                : Icons.blur_off,
                            color: theme.iconTheme.color,

                          ),
                          title: Text("الضبابية"),
                          value: appState.blurUIS!=0, onChanged: (t){
                        appState.blurUISGM(t?5:0);
                      }),

          ListTile(
            trailing: Icon(showPikerColorTheme?
            Icons.navigate_next:
            Icons.keyboard_arrow_down

            ) ,
            onTap: (){
              if(showPikerColorTheme){
                showPikerColorTheme=false;
              }else{
                showPikerColorTheme=true;
              }
              setState(() {

              });
            },
            title:  Text("اللونُ الأساسيُّ للتطبيق"),),


                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 300),
                  crossFadeState: showPikerColorTheme
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  firstChild: LayoutBuilder(
                    builder: (context, constraints) {
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),

                        width: MediaQuery.of(context).size.width,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 200, maxWidth: 400),
                              child: ColorPicker(
                                pickerAreaBorderRadius: BorderRadius.circular(20),
                                showLabel: false,
                                pickerColor: appState.pryme,
                                onColorChanged: appState.changeColorThemePr,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  onPressed: () {
                                    appState.changeColorThemePr(Colors.teal.shade700);
                                  },
                                  child: const Text("إعادة ضبط اللون"),
                                ),
                                const SizedBox(width: 15),
                                ElevatedButton(
                                  onPressed: () {
                                    appState.saveColorThemePr();
                                    setState(() {
                                      showPikerColorTheme = false;
                                    });
                                  },
                                  child: const Text("حفظ"),
                                ),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  ),
                  secondChild: const SizedBox(width: double.infinity, height: 0),
                )
          ,

                SizedBox(height: 10,),
                showPikerColorTheme?const _DividerGlassy(): const SizedBox.shrink(),

          // --- Section: Export Settings ---
          // --- Section: Support & Development ---
          _SettingsSectionTitle(title: "الدعم والمساعدة"),
          GlassyContainer(
            blur: appState.blurUIS,
            margin: EdgeInsetsGeometry.all(10),
            child: Column(
              children: [


                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 5,
                  ),
                  leading: Icon(
                    CupertinoIcons.person_crop_circle_fill,
                    color: theme.iconTheme.color,
                  ),
                  title: const Text("صفحة التطبيق"),
                  subtitle: Text(
                    " إنستقرام : w.uy4  "
                    ,
                    style: TextStyle(fontSize: 12, color: theme.hintColor),
                  ),
                  trailing: Icon(
                    CupertinoIcons.chevron_back,
                    color: theme.hintColor,
                    size: 20,
                  ),
                  onTap: () async {
                    final username = "w.uy4";

                    final nativeUri = Uri.parse("instagram://user?username=$username");
                    final webUri = Uri.parse("https://www.instagram.com/$username");

                    try {
                      final launched = await launchUrl(nativeUri, mode: LaunchMode.externalApplication);

                      if (!launched) {
                        await launchUrl(webUri, mode: LaunchMode.externalApplication);
                      }
                    } catch (_) {
                      await launchUrl(webUri, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ],
            ),
          ),
                GlassyContainer(
                  blur: appState.blurUIS,
                  margin: EdgeInsetsGeometry.all(10),
                  child: Column(
                    children: [

                      const _DividerGlassy(),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 5,
                        ),
                        leading: Icon(
                          CupertinoIcons.person_crop_circle_fill,
                          color: theme.iconTheme.color,
                        ),
                        title: const Text("تواصل مع المطور"),
                        subtitle: Text(
                          " إنستقرام : alisamitalb  "
                          ,
                          style: TextStyle(fontSize: 12, color: theme.hintColor),
                        ),
                        trailing: Icon(
                          CupertinoIcons.chevron_back,
                          color: theme.hintColor,
                          size: 20,
                        ),
                        onTap: () async {
                          final username = "alisamitalb";

                          final nativeUri = Uri.parse("instagram://user?username=$username");
                          final webUri = Uri.parse("https://www.instagram.com/$username");

                          try {
                            final launched = await launchUrl(nativeUri, mode: LaunchMode.externalApplication);

                            if (!launched) {
                              await launchUrl(webUri, mode: LaunchMode.externalApplication);
                            }
                          } catch (_) {
                            await launchUrl(webUri, mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    ],
                  ),
                ),

          // --- Section: App Version ---
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 30.0),
            child: Text(
              "إصدار التطبيق: 0.0.2",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.hintColor.withOpacity(0.8),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 100), // Bottom padding

    ])
    )
        ]
    ));
  }
}

// Section Title (Slightly adjusted)
class _SettingsSectionTitle extends StatelessWidget {
  final String title;
  const _SettingsSectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        right: 16.0,
        left: 16.0,
        top: 15.0,
        bottom: 5.0,
      ),
      child: Text(
        title.toUpperCase(), // Uppercase for classic section feel
        style: TextStyle(
          fontSize: 12, // Smaller
          fontWeight: FontWeight.w600, // Bold
          color: Theme.of(context).colorScheme.primary.withOpacity(
            0.9,
          ), // Use primary color, slightly muted
          letterSpacing: 0.5, // Add spacing
        ),
      ),
    );
  }
}

// Glassy Divider
class _DividerGlassy extends StatelessWidget {
  const _DividerGlassy({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 0.8, // Thinner
      thickness: 0.8,
      indent: 16,
      endIndent: 16,
      color: Colors.white.withOpacity(0.15), // Match border color
    );
  }
}





