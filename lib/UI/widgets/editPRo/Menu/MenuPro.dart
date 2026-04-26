import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../service/AppState.dart';
class MenuPro extends StatefulWidget {
  const MenuPro({super.key});

  @override
  State<MenuPro> createState() => _MenuProState();
}

class _MenuProState extends State<MenuPro> {
  @override
  Widget build(BuildContext context) {
    var appState = Provider.of<AppState>(context);
    return Container(child: Column(children: [


      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        _buildSection("Effects", Icons.auto_fix_high_rounded,Colors.green,Colors.white,(){appState.modeToolSelectSwich(ModeTools.effects);}),
        _buildSection("Transform", Icons.transform,Colors.deepOrange,Colors.white,(){appState.modeToolSelectSwich(ModeTools.transform);}),

      ],),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildSection("Properties", Icons.design_services,Colors.deepPurple,Colors.white,(){appState.modeToolSelectSwich(ModeTools.properties);}),
        _buildSection("KeysFrame", Icons.auto_graph,Colors.blueAccent,Colors.white,(){appState.modeToolSelectSwich(ModeTools.keyframes);}),

      ],),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildSection("Transmation", Icons.auto_awesome_mosaic,Colors.teal,Colors.white,(){appState.modeToolSelectSwich(ModeTools.transmation);}),

        _buildSection("Blend Mode", Icons.blur_on_rounded,Colors.purple,Colors.white,(){appState.modeToolSelectSwich(ModeTools.blendMode);}),
      ],),

    ],),);
  }

  Widget _buildSection(String name , IconData icon,Color being, Color end,Function() onPressed){
     double height =80;
     double width = 160;
    return MouseRegion(

        onEnter: (g){
          setState(() {
            height=100;
            width=140;
          });
        },
        onExit: (g){
          setState(() {
            height=80;
            width=160;
          });
        },
        onHover: (a){
          setState(() {
            height=100;
            width=140;
          });
        },
        child: GestureDetector(
            onTap: onPressed,
            child:    AnimatedContainer(
          duration: Duration(milliseconds: 300),
      height: height,
      width: width,
      margin:const  EdgeInsets.all(5) ,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius:BorderRadius.circular(25),
        gradient: LinearGradient(
            transform: GradientRotation(-1),
            stops: [0.0,200],
            colors: [
          being.withAlpha(800),
              end,
        ])
      ),
      child: Column(children: [
      Icon(icon),
      Text(name)
    ],),)));
  }
}
