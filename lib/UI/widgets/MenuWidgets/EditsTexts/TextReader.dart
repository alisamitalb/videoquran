import 'package:flutter/material.dart';
import 'package:videoquran/Model/readerNameSettingsModel.dart';
import 'package:videoquran/service/AppState.dart';

import 'package:videoquran/service/apis.dart';

import 'heWidgets.dart';
import 'package:provider/provider.dart';

Widget buildReaderSettingsPanel(ReaderNameSettingsModel settings, context) {
  final appState = Provider.of<AppState>(context);
  var mySetting =
  appState.ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  bool isenable = mySetting.addTitle;

  return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: appState.selectNSRR,
              children: [
             SingleChildScrollView(
            child:  Column(
                  children: [cardLayer1Reader(appState, settings)],
                ),),
                isenable ? cardText2Reader(appState, settings) : const SizedBox(),
                isenable ? cardShadow3Reader(appState, settings) : const SizedBox(),
                isenable ? cardPosition4Reader(appState, settings) : const SizedBox(),
              ],
            ),
          ),

             BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              currentIndex: appState.selectNSRR,

              unselectedItemColor: Colors.grey,
              onTap: appState.selectNSRRChange,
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
            ),

        ],
      )
  );
}

Widget cardLayer1Reader(AppState appState, settings) {
  var mySetting =
  appState.ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  var mySettings =
      appState.readerModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  return Container(
    padding: const EdgeInsets.all(5.0),

      child:
          card(
              child: SingleChildScrollView(
                  child:
                  Column(
            children: [
              SwitchListTile(
                  title: const Text("اضافة نص العنوان"),
                  subtitle:
                      const Text("أي اسم القارئ و اسم السورة وارقام الايات"),
                  value: mySetting.addTitle,
                  onChanged: (b) {
                    var ss = mySetting;
                    ss.addTitle = b;
                    appState.updateTextSettings(ss);
                    if(!b){
                    appState.changeBT(0);}
                  }),
              if (mySetting.addTitle)
       SingleChildScrollView(
  child: Column(
                  children: [
                    CheckboxListTile(
                        title: const Text("اسم القارئ"),
                        subtitle: const Text("إظهار اسم القارئ في الفيديو"),
                        value: mySettings.nameReader,
                        onChanged: (b) {
                          mySettings.nameReader = b!;
                          appState.updateReaderSettings(settings);
                        }),
                    CheckboxListTile(
                        title: const Text("اسم السورة"),
                        subtitle: const Text("إظهار اسم السورة في نص العنوان"),
                        value: mySettings.nameSurah,
                        onChanged: (b) {
                          mySettings.nameSurah = b!;
                          appState.updateReaderSettings(settings);
                        }),
                    CheckboxListTile(
                        title: const Text("ارقام الايات"),
                        subtitle:
                            const Text("إظهار ارقام الايات في نص العنوان"),
                        value: mySettings.numAyahts,
                        onChanged: (b) {
                          mySettings.numAyahts = b!;
                          appState.updateReaderSettings(settings);
                        })
                  ],
                )
       )],
          ))

    ),
  );
}

Widget cardText2Reader(AppState appState, settings) {
  final currentTextSettings =
      appState.readerModel[appState.ayahsNum.indexOf(appState.selectAyah)];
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
              appState.updateReaderSettings(settings);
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
                  appState.updateReaderSettings(settings);
                },
              )),
          buildColorPickerCard(
            icon: Icons.palette,
            title: 'لون النص',
            color: currentTextSettings.textColor,
            onChanged: (color) {
              currentTextSettings.textColor = color;
              appState.updateReaderSettings(settings);
            },
          ),
        ],
      )));
}

Widget cardShadow3Reader(AppState appState, settings) {
  final currentTextSettings =
      appState.readerModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  return Padding(
    padding: const EdgeInsets.all(5.0),
    child: SingleChildScrollView(
      child: Column(
        children: [
          card(
              child: Row(
                children: [
                  Switch(
                      value: currentTextSettings.addReaderShadow,
                      onChanged: (onChanged) {
                        currentTextSettings.addReaderShadow = onChanged;
                        appState.updateReaderSettings(settings);
                      }),
                  const SizedBox(
                    width: 10,
                  ),
                  const Text("إظهار ظل"),
                ],
              )),
          currentTextSettings.addReaderShadow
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
                        appState.updateReaderSettings(settings);
                      },
                    ),
                    buildColorPickerCard(
                      icon: Icons.palette,
                      title: 'لون الظل',
                      color: currentTextSettings.shadowColor,
                      onChanged: (color) {
                        currentTextSettings.shadowColor = color;
                        appState.updateReaderSettings(settings);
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
                        appState.updateReaderSettings(settings);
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
                                value, currentTextSettings.shadowOffset.dy);
                            appState.updateReaderSettings(settings);
                          },
                          onYChanged: (value) {
                            currentTextSettings.shadowOffset = Offset(
                                currentTextSettings.shadowOffset.dx, value);
                            appState.updateReaderSettings(settings);
                          },
                        )),
                  ],
                )
              : const SizedBox.shrink()
        ],
      ),
    ),
  );
}

Widget cardPosition4Reader(AppState appState, settings) {
  final currentTextSettings =
      appState.readerModel[appState.ayahsNum.indexOf(appState.selectAyah)];
  return card(
    child: Padding(
      padding: const EdgeInsets.all(0.0),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('المحاذاة المركزية'),
            secondary: const Icon(Icons.center_focus_strong),
            value: currentTextSettings.centerReader,
            onChanged: (value) {
              currentTextSettings.centerReader = value;
              appState.updateReaderSettings(settings);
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
              currentTextSettings.position =
                  Offset(value, currentTextSettings.position.dy);
              appState.updateReaderSettings(settings);
            },
            onYChanged: (value) {
              currentTextSettings.position =
                  Offset(currentTextSettings.position.dx, value);
              appState.updateReaderSettings(settings);
            },
          ),
        ],
      ),
    ),
  );
}
