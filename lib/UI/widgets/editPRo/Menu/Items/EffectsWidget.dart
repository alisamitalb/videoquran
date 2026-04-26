import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../service/AppState.dart';

class EffectsWidget extends StatefulWidget {
  const EffectsWidget({super.key});

  @override
  State<EffectsWidget> createState() => _EffectsWidgetState();
}

class _EffectsWidgetState extends State<EffectsWidget> {
  @override
  Widget build(BuildContext context) {
    var appState = Provider.of<AppState>(context);
    return Column(children: [
      ElevatedButton(onPressed: (){
        appState.modeToolSelectSwich(ModeTools.menu);
      }, child: Text("back to Menu"))
    ],);
  }
}
