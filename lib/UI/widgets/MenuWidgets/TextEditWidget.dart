import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:videoquran/Model/readerNameSettingsModel.dart'; // Adjust path if needed
import 'package:videoquran/Model/tafserSettingsModel.dart'; // Adjust path if needed
import 'package:videoquran/Model/textSettingsModel.dart'; // Adjust path if needed
import 'package:videoquran/UI/widgets/MenuWidgets/EditsTexts/TextAyah.dart'; // Adjust path if needed
import 'package:videoquran/UI/widgets/MenuWidgets/EditsTexts/TextReader.dart'; // Adjust path if needed
import 'package:videoquran/UI/widgets/MenuWidgets/EditsTexts/TextTafser.dart'; // Adjust path if needed
// import 'package:videoquran/UX/progressAyah.dart'; // Uncomment if used
// import 'package:videoquran/service/apis.dart'; // Uncomment if used

import 'package:videoquran/service/AppState.dart';

// ignore: must_be_immutable
class TextEditWidget extends StatefulWidget {
  TextEditWidget({super.key, required this.appState});
  AppState appState;
  @override
  _TextEditWidgetState createState() => _TextEditWidgetState();
}

class _TextEditWidgetState extends State<TextEditWidget> {
  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;

    final int currentAyahIndex = appState.ayahsNum.contains(appState.selectAyah)
        ? appState.ayahsNum.indexOf(appState.selectAyah)
        : -1;

    final textSettings =
        (currentAyahIndex != -1 &&
            currentAyahIndex < appState.ayahsModel.length)
        ? appState.ayahsModel[currentAyahIndex]
        : TextSettingsModel();
    final tafserSettings =
        (currentAyahIndex != -1 &&
            currentAyahIndex < appState.tafsersModel.length)
        ? appState.tafsersModel[currentAyahIndex]
        : TafserSettingsModel();
    final readerSettings =
        (currentAyahIndex != -1 &&
            currentAyahIndex < appState.readerModel.length)
        ? appState.readerModel[currentAyahIndex]
        : ReaderNameSettingsModel();

    var mySetting =
        appState.ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)];
    bool isenableReader = mySetting.addTitle;
    bool isenableTafser = mySetting.addTafser;
    final showTafser = appState
        .ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)]
        .addTafser;
    final showTitle = appState
        .ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)]
        .addTitle;

    // بناء قائمة الـ widgets حسب المتوفر
    final List<Widget> stackChildren = [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0.0),
        child: buildTextSettingsPanel(appState, textSettings, context),
      ),
    ];

    if (showTafser) {
      stackChildren.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0.0),
          child: buildTafserSettingsPanel(tafserSettings, context, appState),
        ),
      );
    }

    if (showTitle) {
      stackChildren.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0.0),
          child: buildReaderSettingsPanel(readerSettings, context),
        ),
      );
    }

    // نضمن أن الـ index لا يطلع خارج الحدود
    final safeIndex = appState.selectBT.clamp(0, stackChildren.length - 1);

    return Column(
      children: [
        Expanded(
          child: IndexedStack(index: safeIndex, children: stackChildren),
        ),
        if (isenableReader || isenableTafser)
          SizedBox(
            height: 60,
            child: _buildSubNavigationBar(context, appState, Theme.of(context)),
          )
        else
          SizedBox.shrink(),
      ],
    );
  }

  Widget _buildSubNavigationBar(
    BuildContext context,
    AppState appState,
    ThemeData theme,
  ) {
    // Define items for the sub-navigation
    ;
    final subNavItems = [
      BottomNavigationBarItem(
        icon: Icon(CupertinoIcons.textformat),
        label: "الآية",
      ),
      if (appState
          .ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)]
          .addTafser)
        BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.text_quote),
          label: "التفسير",
        ),
      if (appState
          .ayahsModel[appState.ayahsNum.indexOf(appState.selectAyah)]
          .addTitle)
        BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.text_append),
          label: "العنوان",
        ),
    ];

    return BottomNavigationBar(
      currentIndex: appState.selectBT, // Use selectBT from AppState
      onTap: appState.changeBT, // Use changeBT from AppState
      backgroundColor: Colors.transparent,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      selectedItemColor:
          theme.colorScheme.secondary, // Use secondary color for sub-nav
      unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.6),
      selectedLabelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        height: 1.6,
      ),
      unselectedLabelStyle: const TextStyle(fontSize: 12, height: 1.6),
      iconSize: 15, // Slightly smaller icons for sub-nav
      items: subNavItems,
    );
  }
}
