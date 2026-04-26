import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:videoquran/UI/widgets/editPRo/PlayTool.dart';
import 'package:videoquran/UI/widgets/editPRo/ViewPort.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:videoquran/Model/proEdit/effects.dart';
import 'package:videoquran/Model/proEdit/layer.dart';
import 'package:videoquran/Model/proEdit/marker.dart';
import 'package:videoquran/Model/proEdit/properties.dart';

import '../../../service/AppState.dart';
import '../../../service/services.dart';




class Timeline extends StatefulWidget {
   const Timeline({super.key});

  @override
  State<Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<Timeline> {
  @override
  Widget build(BuildContext context) {
    var appState = Provider.of<AppState>(context);
    bool isTimeLineIn=   appState.modeToolSelect == ModeTools.timelineIn ;
    bool select =   appState.modeToolSelect == ModeTools.select ;
    return  buildTimeLine(appState,

        (isTimeLineIn )
            ? appState.layers[appState.selectLayer].layers
            : appState.layers
    );
  }

  Widget buildTimeLine(AppState appState,List<Layer> layers) {
    var verticalScrollController = appState.verticalScrollController;
    var horizontalScrollController = appState.horizontalScrollController;
    var timelineContentWidth = appState.timelineContentWidth;
    var totalDuration = appState.totalDuration;

    const double layerNamesWidth = 50.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double totalLayersHeight = layers.length * (32 + 4);
        final double timelineHeight = constraints.maxHeight - 40;
        final double actualTimelineHeight = max(
            totalLayersHeight, timelineHeight);

        return Scrollbar(
          controller:  verticalScrollController,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            controller:  verticalScrollController,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller:  horizontalScrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // The time ruler at the top of the timeline.
                  _buildTimeRuler(appState,
                    verticalScrollController ,
                    horizontalScrollController,
                    timelineContentWidth,
                    totalDuration,
                  ),
                  // The main timeline content with layers and markers.
                  SizedBox(
                    width:  timelineContentWidth + layerNamesWidth+20,
                    height: actualTimelineHeight,
                    child: Stack(
                      children: [
                        // A container for alignment.
                        Row(
                          children: [
                            // Left side: Layer names.
                            SizedBox(
                              width: 50,
                              child: ReorderableListView.builder(
                                scrollController:  verticalScrollController,
                                onReorder: (int oldIndex, int newIndex) {
                                  setState(() {
                                    if (newIndex > oldIndex) {
                                      newIndex -= 1;
                                    }
                                    final Layer item = layers.removeAt(
                                        oldIndex);
                                    layers.insert(newIndex, item);
                                  });
                                },
                                itemCount: layers.isNotEmpty? layers.length:0,
                                itemBuilder: (BuildContext context, int index) {
                                  final layer = layers[index];
                                  return _buildLayerName(layer, index,appState,layers);
                                },
                              ),
                            ),

                            // Right side: The timeline tracks and elements.
                          ],
                        ),
                        // Draggable layer blocks.
                     if(layers.isNotEmpty)...[   ...layers.map((layer) {
                          final index = layers.indexOf(layer);
                          final double top = index * (32 + 4) + 2;
                          final double left = (layer.start.inMicroseconds /  totalDuration.inMicroseconds.toDouble()) *  timelineContentWidth;
                          final double width = (layer.duration.inMicroseconds /  totalDuration.inMicroseconds.toDouble()) *  timelineContentWidth;

                          return Positioned(
                              top: top,
                              left: left + layerNamesWidth, // Corrected position to account for the name column width
                              child: _buildTimelineLayer(layer, width,appState,
                                   verticalScrollController ,
                                    horizontalScrollController,
                                    timelineContentWidth,
                                    totalDuration,
                                     layers



                              ) );
                        }).toList(),
                        // The playhead indicator.
                        _buildPlayheadOverlay(actualTimelineHeight, appState,    verticalScrollController ,
                          horizontalScrollController,
                          timelineContentWidth,
                          totalDuration),
                        // Draggable marker indicators.
                        ... appState.markers.map((marker) {
                          final double left = (marker.positionInSeconds /  totalDuration.inSeconds) *  timelineContentWidth;
                          return Positioned(
                            top: 0,
                            bottom: 0,
                            left: left + layerNamesWidth, // Corrected position to account for the name column width
                            child: _buildMarkerIndicator(marker, actualTimelineHeight, appState,    verticalScrollController ,
                              horizontalScrollController,
                              timelineContentWidth,
                              totalDuration,),
                          );
                        }).toList(),]
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }



  Widget _buildTimelineLayer(Layer layer, double width, AppState appState,
  ScrollController verticalScrollController ,
  ScrollController  horizontalScrollController,
  double  timelineContentWidth,
  Duration  totalDuration,
      List<Layer> layers
      ) {

    var _selectedLayerId = (appState.selectLayer >= 0 && appState.selectLayer < layers.length)
        ? layers[appState.selectLayer].id
        : 0;

    final isSelected = _selectedLayerId == layer.id;
    return GestureDetector(
      onTap: (){
        appState.selectLayers(layers[layers.indexOf(layer)]);
        appState.modeToolSelectSwich(ModeTools.select);
      },
      onHorizontalDragUpdate: (details) {
        setState(() {
          final newStartTimeInMicroseconds = layer.start.inMicroseconds + (details.primaryDelta! /  timelineContentWidth) *  totalDuration.inMicroseconds.toDouble();
          if (newStartTimeInMicroseconds >= 0) {
            layer.start = Duration(microseconds: newStartTimeInMicroseconds.round());
          }
        });
      },
      // onLongPress: () {
      //
      // },
      child: Container(
        height: 32,
        width: width,

        decoration: BoxDecoration(

          gradient: LinearGradient(
              begin: AlignmentGeometry.topCenter,
              end: AlignmentGeometry.bottomCenter,

              colors: [
                layer.colortimeline,
                 appState.modeToolSelect == ModeTools.selected?   appState.selectedLayers.contains(layer)?CupertinoColors.activeBlue:    appState.modeToolSelect == ModeTools.selected? Colors.grey.shade800:  Colors.black:Colors.black
              ]),

          borderRadius: BorderRadius.circular(4),
          border: isSelected ? Border.all(color: Theme.of(context).hoverColor, width: 2) : Border(top : BorderSide(color: Colors.white.withAlpha(99), width: 1)),
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                layer.name
                /* +' ${_formatTime(
                     layer.start.inSeconds.toDouble())} - ${_formatTime(
                     (layer.start.inSeconds.toDouble() +
                         layer.duration.inSeconds.toDouble()))}'*/
                ,
                style: const TextStyle(fontSize: 10, color: Colors.white),
                textAlign: TextAlign.start,
              ),
            ),
            // Left Resizing Handle
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeLeftRight,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      appState.horizontalScrollController.animateTo(details.globalPosition.dx,
                          duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
                      final timeDelta = (details.primaryDelta! /  timelineContentWidth) *
                           totalDuration.inSeconds.toDouble();
                      layer.start =
                          layer.start + Duration(microseconds: (timeDelta *
                              1000000).round());
                      layer.duration =
                          layer.duration - Duration(microseconds: (timeDelta *
                              1000000).round());
                      if (layer.duration.inMicroseconds < 100000) {
                        layer.duration = const Duration(milliseconds: 100);
                      }
                    });
                  },
                  child: Container(
                    width: 10,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(4),
                            bottomLeft: Radius.circular(4)

                        )),
                  ),
                ),
              ),
            ),
            // Right Resizing Handle
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeLeftRight,
                child: GestureDetector(

                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      appState.horizontalScrollController.animateTo(details.globalPosition.dx,
                          duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
                      final timeDelta = (details.primaryDelta! /  timelineContentWidth) *
                           totalDuration.inSeconds.toDouble();
                      layer.duration =
                          layer.duration + Duration(microseconds: (timeDelta *
                              1000000).round());
                      if (layer.duration.inMicroseconds < 100000) {
                        layer.duration = const Duration(milliseconds: 100);
                      }
                    });
                  },
                  child: Container(
                    width: 10,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.only(
                            topRight: Radius.circular(4),
                            bottomRight: Radius.circular(4)

                        )),

                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayerName(Layer layer, int index , AppState appState,List<Layer> layers) {
    var _selectedLayerId = (appState.selectLayer >= 0 && appState.selectLayer < layers.length)
        ? layers[appState.selectLayer].id
        : 0;
    final isSelected = _selectedLayerId == layer.id;

    return

      Container(
        key: Key(layer.id),
        height: 32,
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
        decoration: BoxDecoration(
          border:  Border.all(color: Colors.white.withAlpha(50)),
          gradient:
          isSelected?
          LinearGradient(colors: [
            layer.colortimeline,
            layer.colortimeline,
          ]):
          LinearGradient(colors: [
               appState.modeToolSelect == ModeTools.selected?   appState.selectedLayers.contains(layer)?CupertinoColors.systemBlue: layer.colortimeline.withAlpha(5): layer.colortimeline.withAlpha(5),
               appState.modeToolSelect == ModeTools.selected?      appState.selectedLayers.contains(layer)?CupertinoColors.systemBlue:Colors.black:Colors.black
          ]),
          borderRadius: BorderRadius.circular(4),
        ),
        child:
        // The ReorderableDragStartListener is placed on the entire row for long-press to reorder.
        ReorderableDragStartListener(

          index: index,
          child: GestureDetector(
              onTap: (){
                if(   appState.modeToolSelect == ModeTools.selected){
                  if(appState.selectedLayers.contains(layer)){
                    appState.removeLayerSelected(layer);
                  }else{
                    appState.addLayerSelected(layer);
                  }

                }else{
                  appState.selectLayers(layer);
                }

              },
              onLongPress: (){
             appState.modeToolSelectSwich(ModeTools.selected);
             appState.addLayerSelected(layer);
              },
              child:  SizedBox(width: 20,
              child:   appState.modeToolSelect == ModeTools.selected?  appState.selectedLayers.contains(layer)?Icon(Icons.done, color: Colors.white):Icon(Icons.drag_handle, color: Colors.white):Icon(Icons.drag_handle, color: Colors.white))),
        ),

      );
  }

  Widget _buildTimeRuler(AppState appState,
  ScrollController verticalScrollController ,
  ScrollController  horizontalScrollController,
  double  timelineContentWidth,
  Duration  totalDuration
      ) {
    final List<Widget> timeLabels = [];
    final double pixelsPerSecond =  timelineContentWidth /
         totalDuration.inSeconds.toDouble();
    const double layerNamesWidth = 50.0;




    for (int i = 0; i <=  totalDuration.inSeconds; i++) {
      timeLabels.add(
        Positioned(
          left: (i * pixelsPerSecond) + layerNamesWidth,
          // Add padding for layer names.
          child: Column(
            children: [
              Text(
                '${i}s',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12),
              ),
              Container(
                width: 1,
                height: 5,
                //  color: Colors.black54,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width:  timelineContentWidth + layerNamesWidth+325.4,
      // Match the width of the whole scroll view
      height: 40,

      child: Stack(
        children: [
          ...timeLabels,
          // Playhead time display
          AnimatedBuilder(
            animation:  horizontalScrollController,
            builder: (context, child) {
              final offset =  horizontalScrollController.hasClients
                  ?  horizontalScrollController.offset
                  : 0.0;
              final currentTime = (offset /  timelineContentWidth) *
                   totalDuration.inSeconds;
              WidgetsBinding.instance.addPostFrameCallback((_) {
              //  appState.currentTime(currentTime);
              });

              return Positioned(
                left: offset + layerNamesWidth,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red[800],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    formatTime(appState.currentTimeInSeconds),
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlayheadOverlay(double timelineHeight,AppState appState,    verticalScrollController ,
      horizontalScrollController,
      timelineContentWidth,
      totalDuration) {
    const double layerNamesWidth = 50.0;
    return AnimatedBuilder(
      animation:  horizontalScrollController,
      builder: (context, child) {
        final offset =  horizontalScrollController.hasClients ?  horizontalScrollController.offset : 0.0;
        final left = offset;
        return Positioned(
          left: left + layerNamesWidth,
          top: 0,
          bottom: 0,
          child: Container(
            width: 2,
            height: timelineHeight,
            color: Colors.red,
          ),
        );
      },
    );
  }

  Widget _buildMarkerIndicator(Marker marker, double timelineHeight,AppState appState,    verticalScrollController ,
      horizontalScrollController,
      timelineContentWidth,
      totalDuration) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          marker.positionInSeconds += details.primaryDelta! / ( timelineContentWidth /  totalDuration.inSeconds);
          if (marker.positionInSeconds < 0) marker.positionInSeconds = 0;
          if (marker.positionInSeconds >  totalDuration.inSeconds) marker.positionInSeconds =  totalDuration.inSeconds.toDouble();
        });
      },
      // onTap: () => _showEditNameDialog(marker.id, marker.name, isLayer: false),
      //onLongPress: () => _showMarkerContextMenu(marker),
      child: Container(
        width: 16,
        height: timelineHeight,
        decoration: BoxDecoration(
          color: Colors.red[300],
        ),
        child: Column(
          children: [
            const Icon(Icons.flag, color: Colors.white),
            Text(
              marker.name,
              style: const TextStyle(color: Colors.white, fontSize: 8),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }


}
