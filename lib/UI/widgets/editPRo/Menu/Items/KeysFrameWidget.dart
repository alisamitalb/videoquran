import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../service/AppState.dart';
class KeysFrameWidget extends StatefulWidget {
  const KeysFrameWidget({super.key});

  @override
  State<KeysFrameWidget> createState() => _KeysFrameWidgetState();
}

class _KeysFrameWidgetState extends State<KeysFrameWidget> {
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
