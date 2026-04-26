import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../Model/proEdit/layer.dart';
import '../../../../../service/AppState.dart';
class TransformWidget extends StatefulWidget {
  const TransformWidget({super.key});

  @override
  State<TransformWidget> createState() => _TransformWidgetState();}
class _TransformWidgetState extends State<TransformWidget> {
  @override
  Widget build(BuildContext context) {
    var appState = Provider.of<AppState>(context);
    Layer layerSelected = appState.layers[appState.selectLayer];
    return SingleChildScrollView(child: Column(children: [
      Row(children: [
        IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: (){
          appState.modeToolSelectSwich(ModeTools.menu);
        }, tooltip: "back to Menu"),
      ],),
    
      _buildSlider("width",layerSelected.width,(d){
        appState.updateLayer(layerSelected.id,width: d);},
      0,1000
      ), _buildSlider("height",layerSelected.height,(d){
        appState.updateLayer(layerSelected.id,height: d);},
          0,1000
      ), _buildSlider("scaleY",layerSelected.scaleY,(d){
        appState.updateLayer(layerSelected.id,scaleY: d);},
          0.1,1000
      ),_buildSlider("scaleX",layerSelected.scaleX,(d){
        appState.updateLayer(layerSelected.id,scaleX: d);},
          0.1,1000
      ),
      _buildSlider("positionX",layerSelected.positionX,(d){
        appState.updateLayer(layerSelected.id,positionX: d);},
          -1000,1000
      ),_buildSlider("positionY",layerSelected.positionY,(d){
        appState.updateLayer(layerSelected.id,positionY: d);},
         -1000,1000
      ),
      _buildSlider("positionZ",layerSelected.positionZ,(d){
        appState.updateLayer(layerSelected.id,positionZ: d);},
         -1000,1000
      ),_buildSlider("rotation",layerSelected.rotation,(d){
        appState.updateLayer(layerSelected.id,rotation: d);},
         -1000,1000
      ),
      _buildSlider("rotationX",layerSelected.rotationX,(d){
        appState.updateLayer(layerSelected.id,rotationX: d);},
          -1000,1000
      ),
      _buildSlider("rotationY",layerSelected.rotationY,(d){
        appState.updateLayer(layerSelected.id,rotationY: d);},
          -1000,1000
      ), _buildSlider("skewX",layerSelected.skewX,(d){
        appState.updateLayer(layerSelected.id,skewX: d);},
          0,1000
      ),
      _buildSlider("skewY",layerSelected.skewY,(d){
        appState.updateLayer(layerSelected.id,skewY: d);},
          0,1000
      ),






    ],));
  }


  Widget _buildSlider (String name , double value, Function(double?) onChanged,double min,double max  ){
    return Column(children: [
      ListTile(title: Text(name),
      trailing: Text("$value")
      ,subtitle: Slider.adaptive(
          min: min,max: max,
          value: value, onChanged: onChanged),),

    ],);
  }
}
