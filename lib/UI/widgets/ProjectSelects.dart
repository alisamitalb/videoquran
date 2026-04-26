import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:videoquran/UI/screens/editPage.dart';
import 'package:videoquran/UI/widgets/MenuWidgets/VideoEditWidget.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:videoquran/service/apis.dart';

class SelectProjects extends StatefulWidget {
  SelectProjects({
    super.key,
    required this.appState,
    required this.context,
    required this.audioPlayer,
  });
  final AppState appState;
  final BuildContext context;
  final AudioPlayer audioPlayer;

  @override
  State<SelectProjects> createState() => _SelectProjectsState();
}

class _SelectProjectsState extends State<SelectProjects> {
  String selectedResolution = "High";
  double imageSize = 1.0;

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    var width = size.width;
    var height = size.height;
    final appState = widget.appState;
    final AudioPlayer audioPlayer = widget.audioPlayer;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(),

          actions: [
            ElevatedButton(
              onPressed: () async {


                if (appState.mySelectPRO == TypeProject.myAudio) {
                  appState.selectedReciter_select("ar.you", "انت");
                  appState.clearAudioPath();
                } else {
                  appState.selectedReciter_select(
                    "ar.ahmedajamy",
                    "أحمد بن علي العجمي",
                  );
                }

                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Directionality(
                      textDirection: TextDirection.rtl,
                      child: Editpage(
                        appState: appState,
                        audioPlayer: audioPlayer,
                        mode: widget.appState.mySelectPRO,
                      ),
                    ),
                  ),
                );
                Navigator.pop(context);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text("إنشاء", textDirection: TextDirection.rtl),
                  Icon(Icons.add, textDirection: TextDirection.rtl),
                ],
              ),
            ),
            SizedBox(width: 5),
          ],
          title: Text(
            "إعدادات المشروع",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        body: Container(
          width: width,
          padding: EdgeInsets.all(10),
          child: Stack(
            children: [
              SizedBox(width: width, height: height),

              SingleChildScrollView(child: VideoEditWidget()),

              Positioned(
                right: 0,
                left: 0,
                bottom: 50,
                child: Column(
                  children: [
                    ListTile(
                      title: Text(
                        "نوع المشروع",
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                    Container(
                      height: 100,
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: appState.blurUIS, sigmaY: appState.blurUIS),
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: TypeProject.values.map((type) {
                              final isSelected = type == appState.mySelectPRO;

                              IconData iconData;
                              String label;
                              switch (type) {

                                case TypeProject.video:
                                  iconData = Icons.video_file_rounded;
                                  label = "فيديو";
                                  break;
                                case TypeProject.photos:
                                  iconData = Icons.photo_library_sharp;
                                  label = "صور";
                                  break;
                                case TypeProject.audio:
                                  iconData = Icons.volume_up_rounded;
                                  label = "صوتية";
                                  break;
                                case TypeProject.myAudio:
                                  iconData = Icons.mic;
                                  label = "صوتي";
                                  break;
                                case TypeProject.edit:
                                  iconData = Icons.edit;
                                  label = "تعديل";
                                  break;
                                case TypeProject.pro:
                                  iconData = Icons.percent;
                                  label = "pro";
                                  break;



                              }

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    appState.mySelectPRO = type;
                                    widget.appState.changeSelectType(type);
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 200),
                                  margin: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 10,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.orange.withOpacity(0.3)
                                        : Colors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(16),
                                    border: isSelected
                                        ? Border.all(
                                            color: Colors.orangeAccent,
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(iconData, color: Colors.white),
                                      SizedBox(height: 4),
                                      Text(
                                        label,
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
