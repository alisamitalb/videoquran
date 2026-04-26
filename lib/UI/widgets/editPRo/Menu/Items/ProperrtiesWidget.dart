import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:icons_launcher/utils/utils.dart';
import 'package:provider/provider.dart';

import '../../../../../Model/proEdit/layer.dart';
import '../../../../../service/AppState.dart';
class PropertiesWidget extends StatefulWidget {
  const PropertiesWidget({super.key});

  @override
  State<PropertiesWidget> createState() => _PropertiesWidgetState();
}




class _PropertiesWidgetState extends State<PropertiesWidget> {
  TextEditingController textEditingController=TextEditingController();
  String? selectedFontPath;

  Future<void> pickFont(AppState appState) async {
    Layer layerSelected = appState.layers[appState.selectLayer];

    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['ttf', 'otf'], // بس ملفات الخطوط
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedFontPath = result.files.single.path!;
      });
      appState.updateLayer(layerSelected.id,fontName: selectedFontPath);
    }
  }
  @override
  void initState() {

    super.initState();
  }
  @override
  void dispose() {
       textEditingController.clear();

    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    var appState = Provider.of<AppState>(context);
    Layer layerSelected = appState.layers[appState.selectLayer];
  var font=   layerSelected.properties.font;
  var stroke = font.stroke;
  var shadow = font.shadow;
    return SingleChildScrollView(child: Column(children: [

      ElevatedButton(onPressed: (){
        appState.modeToolSelectSwich(ModeTools.menu);
      }, child: Text("back to Menu")),
      if(layerSelected.type==TypeLayer.text)...[
        TextField(controller: textEditingController,onChanged: (g){
          appState.updateLayer(layerSelected.id,content: textEditingController.text);
        },),
      _buildSlider("Font size",font.size,(d){
        appState.updateLayer(layerSelected.id,fontSize: d);},
          0,1000
      ),
      _buildButtonsPikerFont(appState),
      _buildPikerColor(font.color,(c){}),
        _buildShadow(font.shadowS, shadow.color, shadow.blur, shadow.spread, shadow.displacement,
                (b){appState.updateLayer(layerSelected.id,shadow: b);},
                (){appState.updateLayer(layerSelected.id,shadowColor:Colors.red);},
                (){appState.updateLayer(layerSelected.id,shadowBlur: 10.0);},
                (){appState.updateLayer(layerSelected.id,shadowSpread: 1);},
                (){appState.updateLayer(layerSelected.id,shadowDisplacement: Offset.zero);}),

     _buildStroke(font.strokeS, stroke.color,  stroke.width, (b){
    appState.updateLayer(layerSelected.id,stroke: b);
    }, (){appState.updateLayer(layerSelected.id,strokeColor: Colors.red);}, (){appState.updateLayer(layerSelected.id,strokeWidth: 21);})
      ],
      if(layerSelected.type==TypeLayer.video)...[
        _buildSlider("Volume ", layerSelected.volume, (v){

          appState.updateLayer(layerSelected.id,volume: v);
          appState.videoControllers[layerSelected.id]!.setVolume(v!);
        }, 0.0, 1.0)
      ],
      if(layerSelected.type==TypeLayer.audio)...[
        _buildSlider("Volume ", layerSelected.volume, (v){

          appState.updateLayer(layerSelected.id,volume: v);
          appState.audioControllers[layerSelected.id]!.setVolume(v!);
        }, 0.0, 100.0)
      ]



    ],));}


  Widget _buildStroke(
      bool enable,
      Color color,
      double width ,

      Function(bool?)  onChangeEnable,
      Function  onChangeColor,
      Function  onChangeWidth,

      ){
    return Container(child: Column(children: [
      SwitchListTile(
          title: Text("Stroke add"),
          value: enable, onChanged: onChangeEnable)
    ],),);
  }
  Widget _buildShadow(
      bool enable,
  Color color,
  double blur ,
  double spread ,
  Offset displacement,
      Function(bool?)  onChangeEnable,
    Function  onChangeColor,
    Function  onChangeBlur,
    Function  onChangeSpread,
    Function  onChangeOffset
      ){
    return Container(child: Column(children: [
       SwitchListTile(
           title: Text("Shadow add"),
           value: enable, onChanged: onChangeEnable)
    ],),);
  }
  Widget _buildPikerColor(Color color,Function( Color?) onChanged){
    return InkWell(
        onTap: (){onChanged(Colors.red);},
        child: Container(
          decoration: BoxDecoration(
              color : color,
              borderRadius: BorderRadius.circular(20)),

      child: Icon(Icons.color_lens,color: Colors.black,),));
  }

  Widget _buildButtonsPikerFont (AppState appState){
    return
      Column(children: [
        Text("getFont"),
        Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(tooltip: "from files",onPressed: (){
            pickFont(appState);
          },icon:Icon(Icons.file_present_rounded)),
          IconButton(tooltip: "from network",onPressed: (){},icon:Icon(Icons.file_download_rounded)),
        ],)],);

  }

  Widget _buildSlider (String name , double value, Function(double?) onChanged,double min,double max  ){
    return Column(children: [Text(name),
      Slider.adaptive(
          min: min,max: max,
          value: value, onChanged: onChanged)
    ],);
  }
}
