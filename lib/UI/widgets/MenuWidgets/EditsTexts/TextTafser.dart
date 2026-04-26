import 'package:flutter/material.dart';
import 'package:videoquran/Model/tafserSettingsModel.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:videoquran/service/apis.dart';
import 'heWidgets.dart';

Widget buildTafserSettingsPanel(
  TafserSettingsModel settings,
  context,
  AppState appState,
) {
  var mySetting =
      appState.ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  bool isenable = mySetting.addTafser;
  return Scaffold(
    backgroundColor: Colors.transparent,
    body: Column(
      children: [
        Expanded(
          child: IndexedStack(
            index: appState.selectNSRT,
            children: [
              Column(children: [cardLayer1Tafser(appState, settings)]),
              isenable ? cardText2Tafser(appState, settings) : const SizedBox(),
              isenable
                  ? cardShadow3Tafser(appState, settings)
                  : const SizedBox(),
              isenable
                  ? cardPosition4Tafser(appState, settings)
                  : const SizedBox(),
            ],
          ),
        ),
        BottomNavigationBar(
          type: BottomNavigationBarType.fixed, // لضمان ظهور جميع العناصر
          currentIndex: appState.selectNSRT,
          unselectedItemColor: Colors.grey,
          onTap: appState.selectNSRTChange,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.done),
              label: 'تفعيل',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.text_fields),
              label: 'النص',
              backgroundColor: isenable ? null : Colors.grey.shade300,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.text_fields),
              label: 'الظل',
              backgroundColor: isenable ? null : Colors.grey.shade300,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.open_with),
              label: 'الموضع',
              backgroundColor: isenable ? null : Colors.grey.shade300,
            ),
          ],
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ],
    ),
  );
}

Widget cardLayer1Tafser(AppState appState, TafserSettingsModel settings) {
  var mySetting =
      appState.ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  var mySettings =
      appState.tafsersModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  return Container(
    padding: const EdgeInsets.all(5.0),
    child: SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text("اضافة نص تفسير"),
                  subtitle: const Text("اضافة تفسير او ترجمة للنص القرءاني"),
                  value: mySetting.addTafser,
                  onChanged: (b) {
                    mySetting.addTafser = b;
                    appState.updateTextSettings(mySetting);
                    if (!b) {
                      appState.changeBT(0);
                    }
                  },
                ),
                if (mySetting.addTafser)
                  Column(
                    children: [
                      CheckboxListTile(
                        title: const Text("اسم التفسير"),
                        subtitle: const Text("إضافة اسم التفسير مع التفسير"),
                        value: mySettings.nameTafser,
                        onChanged: (b) {
                          mySettings.nameTafser = b!;
                          appState.updateTafserSettings(settings);
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget cardText2Tafser(AppState appState, TafserSettingsModel settings) {
  final currentTextSettings =
      appState.tafsersModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    child: SingleChildScrollView(
      child: Column(
        children: [
          buildSliderCard(
            icon: Icons.format_size,
            title: 'حجم الخط',
            value: currentTextSettings.fontSize,
            min: 40,
            max: 200,
            divisions: 30,
            onChanged: (value) {
              currentTextSettings.fontSize = value;
              appState.updateTafserSettings(settings);
            },
          ),
          card(
            child: DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'اختر الخط',
                prefixIcon: const Icon(Icons.font_download_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              value: currentTextSettings.fontFamily,
              items: List.generate(fontListTsfser.length, (index) {
                return DropdownMenuItem(
                  value: fontListTsfser[index],
                  child: Text(
                    fontListTsfser[index],
                    style: TextStyle(fontFamily: fontListTsfser[index]),
                  ),
                );
              }),
              onChanged: (v) {
                currentTextSettings.fontFamily = v!;
                appState.updateTafserSettings(settings);
              },
            ),
          ),
          buildColorPickerCard(
            icon: Icons.palette,
            title: 'لون النص',
            color: currentTextSettings.textColor,
            onChanged: (color) {
              currentTextSettings.textColor = color;
              appState.updateTafserSettings(settings);
            },
          ),
        ],
      ),
    ),
  );
}

Widget cardShadow3Tafser(AppState appState, TafserSettingsModel settings) {
  final currentTextSettings =
      appState.tafsersModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  return Padding(
    padding: const EdgeInsets.all(5.0),
    child: SingleChildScrollView(
      child: Column(
        children: [
          card(
            child: Row(
              children: [
                Switch(
                  value: currentTextSettings.addTafserShadow,
                  onChanged: (onChanged) {
                    currentTextSettings.addTafserShadow = onChanged;
                    appState.updateTafserSettings(settings);
                  },
                ),
                const SizedBox(width: 10),
                const Text("إظهار ظل"),
              ],
            ),
          ),
          currentTextSettings.addTafserShadow
              ? Column(
                  children: [
                    buildSliderCard(
                      icon: Icons.format_size,
                      title: 'ضبابية الظل',
                      value: currentTextSettings.shadowBlur,
                      min: 0,
                      max: 200,
                      divisions: 10,
                      onChanged: (value) {
                        currentTextSettings.shadowBlur = value;
                        appState.updateTafserSettings(settings);
                      },
                    ),
                    buildColorPickerCard(
                      icon: Icons.palette,
                      title: 'لون الظل',
                      color: currentTextSettings.shadowColor,
                      onChanged: (color) {
                        currentTextSettings.shadowColor = color;
                        appState.updateTafserSettings(settings);
                      },
                    ),
                    buildSliderCard(
                      icon: Icons.opacity,
                      title: 'شفافية الظل',
                      value: currentTextSettings.shadowOpacity,
                      min: 0,
                      max: 1,
                      divisions: 2,
                      onChanged: (value) {
                        currentTextSettings.shadowOpacity = value;
                        appState.updateTafserSettings(settings);
                      },
                    ),
                    card(
                      child: buildVectorControl(
                        icon: Icons.arrow_right_alt,
                        title: 'إزاحة الظل',
                        xValue: currentTextSettings.shadowOffset.dx,
                        yValue: currentTextSettings.shadowOffset.dy,
                        onXChanged: (value) {
                          currentTextSettings.shadowOffset = Offset(
                            value,
                            currentTextSettings.shadowOffset.dy,
                          );
                          appState.updateTafserSettings(settings);
                        },
                        onYChanged: (value) {
                          currentTextSettings.shadowOffset = Offset(
                            currentTextSettings.shadowOffset.dx,
                            value,
                          );
                          appState.updateTafserSettings(settings);
                        },
                      ),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ],
      ),
    ),
  );
}

Widget cardPosition4Tafser(AppState appState, TafserSettingsModel settings) {
  final currentTextSettings =
      appState.tafsersModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  return Card(
    elevation: 2,
    child: Padding(
      padding: const EdgeInsets.all(0.0),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('المحاذاة المركزية'),
            secondary: const Icon(Icons.center_focus_strong),
            value: currentTextSettings.centerTafser,
            onChanged: (value) {
              currentTextSettings.centerTafser = value;
              appState.updateTafserSettings(settings);
            },
          ),
          buildVectorControl(
            icon: Icons.navigation,
            title: 'الموضع المخصص',
            xValue: currentTextSettings.position.dx,
            yValue: currentTextSettings.position.dy,
            xMax: appState.videoConfig.resolution.width,
            yMax: appState.videoConfig.resolution.height,
            onXChanged: (value) {
              currentTextSettings.position = Offset(
                value,
                currentTextSettings.position.dy,
              );
              appState.updateTafserSettings(settings);
            },
            onYChanged: (value) {
              currentTextSettings.position = Offset(
                currentTextSettings.position.dx,
                value,
              );
              appState.updateTafserSettings(settings);
            },
          ),
        ],
      ),
    ),
  );
}
