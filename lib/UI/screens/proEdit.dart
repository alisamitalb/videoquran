// main.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';




class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Timeline Layers',
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        useMaterial3: true,
      ),
      home: const TimelineScreen(),
    );
  }
}

// A simple data model for a timeline layer.
class TimelineLayer {
  final String id;
  String name;
  Duration duration;
  Duration startTime;
  // Type of layer for color coding
  final String type;

  TimelineLayer({
    required this.id,
    required this.name,
    required this.duration,
    required this.startTime,
    this.type = 'Video',
  });
}

// A data model for a timeline marker.
class TimelineMarker {
  final String id;
  String name;
  double positionInSeconds;

  TimelineMarker({
    required this.id,
    required this.name,
    required this.positionInSeconds,
  });
}

// A StatefulWidget to manage the state of the list of layers.
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

// Add TickerProviderStateMixin for animation controller
class _TimelineScreenState extends State<TimelineScreen> with SingleTickerProviderStateMixin {
  // A list of items representing the video layers.
  final List<TimelineLayer> _layers = List.generate(
    10,
        (index) => TimelineLayer(
      id: const Uuid().v4(),
      name: 'طبقة ${index + 1}',
      duration: Duration(seconds: 3 + (index % 5)),
      startTime: Duration(seconds: (index * 0.5).round()),
      type: index % 3 == 0 ? 'Audio' : index % 3 == 1 ? 'Text' : 'Video',
    ),
  );

  // A list of timeline markers.
  final List<TimelineMarker> _markers = [];

  // The total duration of the timeline.
  final Duration _totalDuration = const Duration(seconds: 40);
  // The current time position on the timeline.
  double _currentTimeInSeconds = 0.0;
  // ValueNotifier for performance optimization
  final ValueNotifier<double> _currentTimeNotifier = ValueNotifier<double>(0.0);

  // Zoom level for the timeline.
  double _zoomLevel = 1.0;
  // Base width for the timeline content.
  final double _baseTimelineWidth = 4000.0;

  // Controller for the horizontal scroll view of the timeline.
  final ScrollController _horizontalScrollController = ScrollController();
  // Controller for the vertical scroll view of the entire timeline.
  final ScrollController _verticalScrollController = ScrollController();

  // Animation controller for the playhead.
  late AnimationController _playheadController;

  // Track the currently selected layer to enable the split button.
  String? _selectedLayerId;

  @override
  void initState() {
    super.initState();
    // No more listener on the scroll controller! Performance is now optimized.
    _playheadController = AnimationController(
      vsync: this,
      duration: _totalDuration,
    )..addListener(() {
      final newTime = _playheadController.value * _totalDuration.inSeconds;
      _currentTimeInSeconds = newTime;
      _currentTimeNotifier.value = newTime; // Update the ValueNotifier
      final newOffset = _currentTimeInSeconds / _totalDuration.inSeconds * _timelineContentWidth;
      _horizontalScrollController.jumpTo(newOffset);
    });
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    _playheadController.dispose();
    _currentTimeNotifier.dispose();
    super.dispose();
  }

  // Adds a new layer to the timeline.
  void _addLayer() {
    setState(() {
      final newLayer = TimelineLayer(
        id: const Uuid().v4(),
        name: 'طبقة جديدة',
        duration: const Duration(seconds: 5),
        startTime: Duration(seconds: _currentTimeInSeconds.round()),
      );
      _layers.add(newLayer);
    });
  }

  // Deletes a layer from the timeline.
  void _deleteLayer(String id) {
    setState(() {
      _layers.removeWhere((layer) => layer.id == id);
      if (_selectedLayerId == id) {
        _selectedLayerId = null;
      }
    });
  }

  // Duplicates a layer.
  void _duplicateLayer(String id) {
    setState(() {
      final layerToDuplicate = _layers.firstWhere((layer) => layer.id == id);
      final duplicatedLayer = TimelineLayer(
        id: const Uuid().v4(),
        name: '${layerToDuplicate.name} (نسخة)',
        duration: layerToDuplicate.duration,
        startTime: layerToDuplicate.startTime + const Duration(seconds: 1),
        type: layerToDuplicate.type,
      );
      _layers.add(duplicatedLayer);
    });
  }

  // Splits a layer at the current playhead position.
  void _splitLayer(String id) {
    setState(() {
      final layerToSplit = _layers.firstWhere((layer) => layer.id == id);
      final splitTimeInSeconds = _currentTimeInSeconds;
      final layerStartTimeInSeconds = layerToSplit.startTime.inSeconds.toDouble();

      if (splitTimeInSeconds > layerStartTimeInSeconds && splitTimeInSeconds < layerStartTimeInSeconds + layerToSplit.duration.inSeconds.toDouble()) {
        final newDuration1 = Duration(seconds: (splitTimeInSeconds - layerStartTimeInSeconds).round());
        final newDuration2 = Duration(seconds: (layerToSplit.duration.inSeconds.toDouble() - newDuration1.inSeconds.toDouble()).round());
        final newStartTime2 = Duration(seconds: splitTimeInSeconds.round());

        // Update the first part of the split layer
        layerToSplit.duration = newDuration1;

        // Create the second part of the split layer
        final secondPart = TimelineLayer(
          id: const Uuid().v4(),
          name: '${layerToSplit.name} (جزء)',
          duration: newDuration2,
          startTime: newStartTime2,
          type: layerToSplit.type,
        );
        _layers.add(secondPart);
      }
    });
  }

  // Splits the currently selected layer.
  void _splitSelectedLayer() {
    if (_selectedLayerId != null) {
      _splitLayer(_selectedLayerId!);
    } else {
      // You can add a visual cue here, like a Snackbar, to tell the user to select a layer.
      print("No layer selected to split.");
    }
  }

  // Edits the name of a layer.
  void _editLayerName(String id, String newName) {
    setState(() {
      final layer = _layers.firstWhere((layer) => layer.id == id);
      layer.name = newName;
    });
  }

  // Adds a new marker at the current time.
  void _addMarker() {
    setState(() {
      final newMarker = TimelineMarker(
        id: const Uuid().v4(),
        name: 'علامة جديدة',
        positionInSeconds: _currentTimeInSeconds,
      );
      _markers.add(newMarker);
    });
  }

  // Deletes a marker from the timeline.
  void _deleteMarker(String id) {
    setState(() {
      _markers.removeWhere((marker) => marker.id == id);
    });
  }

  // Edits the name of a marker.
  void _editMarkerName(String id, String newName) {
    setState(() {
      final marker = _markers.firstWhere((marker) => marker.id == id);
      marker.name = newName;
    });
  }

  // Play/Pause the timeline.
  void _playPause() {
    if (_playheadController.isAnimating) {
      _playheadController.stop();
    } else {
      _playheadController.forward(from: _currentTimeInSeconds / _totalDuration.inSeconds);
    }
  }

  // Jump to the start of the timeline.
  void _goToStart() {
    _horizontalScrollController.jumpTo(0);
    _playheadController.stop();
    setState(() {
      _currentTimeInSeconds = 0;
      _currentTimeNotifier.value = 0;
    });
  }

  // Jump to the end of the timeline.
  void _goToEnd() {
    _horizontalScrollController.jumpTo(_timelineContentWidth);
    _playheadController.stop();
    setState(() {
      _currentTimeInSeconds = _totalDuration.inSeconds.toDouble();
      _currentTimeNotifier.value = _totalDuration.inSeconds.toDouble();
    });
  }

  // Zoom in on the timeline.
  void _zoomIn() {
    setState(() {
      if (_zoomLevel < 3.0) {
        final currentOffset = _horizontalScrollController.offset;
        final currentPosition = currentOffset / _timelineContentWidth;
        _zoomLevel += 0.2;
        final newOffset = _timelineContentWidth * currentPosition;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _horizontalScrollController.jumpTo(newOffset);
        });
      }
    });
  }

  // Zoom out on the timeline.
  void _zoomOut() {
    setState(() {
      if (_zoomLevel > 0.5) {
        final currentOffset = _horizontalScrollController.offset;
        final currentPosition = currentOffset / _timelineContentWidth;
        _zoomLevel -= 0.2;
        final newOffset = _timelineContentWidth * currentPosition;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _horizontalScrollController.jumpTo(newOffset);
        });
      }
    });
  }

  // Get the timeline content width based on the zoom level.
  double get _timelineContentWidth => _baseTimelineWidth * _zoomLevel;

  // Convert seconds to HH:MM:SS.ms format.
  String _formatTime(double seconds) {
    final int h = (seconds / 3600).floor();
    final int m = ((seconds % 3600) / 60).floor();
    final int s = (seconds % 60).floor();
    final int ms = ((seconds - s) * 1000).round();
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}.${ms.toString().padLeft(3, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('طبقات التعديل'),
        backgroundColor: Colors.blueGrey[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle),
            tooltip: 'إضافة طبقة',
            onPressed: _addLayer,
          ),
          IconButton(
            icon: const Icon(Icons.flag),
            tooltip: 'إضافة علامة',
            onPressed: _addMarker,
          ),
          IconButton(
            icon: const Icon(Icons.skip_previous),
            tooltip: 'انتقال إلى البداية',
            onPressed: _goToStart,
          ),
          IconButton(
            icon: Icon(_playheadController.isAnimating ? Icons.pause : Icons.play_arrow),
            tooltip: _playheadController.isAnimating ? 'إيقاف مؤقت' : 'تشغيل',
            onPressed: _playPause,
          ),
          IconButton(
            icon: const Icon(Icons.skip_next),
            tooltip: 'انتقال إلى النهاية',
            onPressed: _goToEnd,
          ),
          IconButton(
            icon: const Icon(Icons.content_cut),
            tooltip: 'تقسيم الطبقة المحددة',
            onPressed: _splitSelectedLayer,
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out),
            tooltip: 'تصغير',
            onPressed: _zoomOut,
          ),
          IconButton(
            icon: const Icon(Icons.zoom_in),
            tooltip: 'تكبير',
            onPressed: _zoomIn,
          ),
        ],
      ),
      body: _buildTimelineView(),
    );
  }

  // Helper method to build the visual timeline view.
  Widget _buildTimelineView() {
    // The fixed wid
    // th for the left-side layer name column.
    const double layerNamesWidth = 140.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double totalLayersHeight = _layers.length * (32 + 4);
        final double timelineHeight = constraints.maxHeight - 40; // Minus the height of the ruler
        final double actualTimelineHeight = max(totalLayersHeight, timelineHeight);

        return Scrollbar(
          controller: _verticalScrollController,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            controller: _verticalScrollController,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _horizontalScrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The time ruler at the top of the timeline.
                  _buildTimeRuler(),
                  // The main timeline content with layers and markers.
                  SizedBox(
                    width: _timelineContentWidth + layerNamesWidth,
                    height: actualTimelineHeight,
                    child: Stack(
                      children: [
                        // A container for alignment.
                        Row(
                          children: [
                            // Left side: Layer names.
                            SizedBox(
                              width: layerNamesWidth,
                              child: ReorderableListView.builder(
                                scrollController: _verticalScrollController,
                                onReorder: (int oldIndex, int newIndex) {
                                  setState(() {
                                    if (newIndex > oldIndex) {
                                      newIndex -= 1;
                                    }
                                    final TimelineLayer item = _layers.removeAt(oldIndex);
                                    _layers.insert(newIndex, item);
                                  });
                                },
                                itemCount: _layers.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final layer = _layers[index];
                                  return _buildLayerName(layer, index);
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Right side: The timeline tracks and elements.
                            Expanded(
                              child: Stack(
                                children: [
                                  // Timeline tracks for all layers.
                                  Positioned.fill(
                                    child: Column(
                                      children: _layers.map((layer) {
                                        return Padding(
                                          key: Key(layer.id),
                                          padding: const EdgeInsets.symmetric(vertical: 2.0,
                                              horizontal: 8.0),
                                          child: Container(
                                            height: 32,
                                            width: _timelineContentWidth,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Draggable layer blocks.
                        ..._layers.map((layer) {
                          final index = _layers.indexOf(layer);
                          final double top = index * (32 + 4) + 2;
                          final double left = (layer.startTime.inMicroseconds / _totalDuration.inMicroseconds.toDouble()) * _timelineContentWidth;
                          final double width = (layer.duration.inMicroseconds / _totalDuration.inMicroseconds.toDouble()) * _timelineContentWidth;

                          return Positioned(
                            top: top,
                            left: left + layerNamesWidth, // Corrected position to account for the name column width
                            child: _buildTimelineLayer(layer, width),
                          );
                        }).toList(),
                        // The playhead indicator.
                        _buildPlayheadOverlay(actualTimelineHeight),
                        // Draggable marker indicators.
                        ..._markers.map((marker) {
                          final double left = (marker.positionInSeconds / _totalDuration.inSeconds) * _timelineContentWidth;
                          return Positioned(
                            top: 0,
                            bottom: 0,
                            left: left + layerNamesWidth, // Corrected position to account for the name column width
                            child: _buildMarkerIndicator(marker, actualTimelineHeight),
                          );
                        }).toList(),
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

  // Helper method to build a timeline layer block with resizing handles.
  Widget _buildTimelineLayer(TimelineLayer layer, double width) {
    final isSelected = _selectedLayerId == layer.id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLayerId = layer.id;
        });
      },
      // Drag the whole block
      onHorizontalDragUpdate: (details) {
        setState(() {
          final newStartTimeInMicroseconds = layer.startTime.inMicroseconds + (details.primaryDelta! / _timelineContentWidth) * _totalDuration.inMicroseconds.toDouble();
          if (newStartTimeInMicroseconds >= 0) {
            layer.startTime = Duration(microseconds: newStartTimeInMicroseconds.round());
          }
        });
      },
      onLongPress: () => _showLayerContextMenu(layer),
      child: Container(
        height: 32,
        width: width,
        decoration: BoxDecoration(
          color: _getLayerColor(layer.type).withOpacity(0.8),
          borderRadius: BorderRadius.circular(4),
          border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                '${_formatTime(layer.startTime.inSeconds.toDouble())} - ${_formatTime((layer.startTime.inSeconds.toDouble() + layer.duration.inSeconds.toDouble()))}',
                style: const TextStyle(fontSize: 10, color: Colors.white),
                textAlign: TextAlign.center,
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
                      final timeDelta = (details.primaryDelta! / _timelineContentWidth) * _totalDuration.inSeconds.toDouble();
                      layer.startTime = layer.startTime + Duration(microseconds: (timeDelta * 1000000).round());
                      layer.duration = layer.duration - Duration(microseconds: (timeDelta * 1000000).round());
                      if (layer.duration.inMicroseconds < 100000) {
                        layer.duration = const Duration(milliseconds: 100);
                      }
                    });
                  },
                  child: Container(
                    width: 8,
                    color: Colors.white.withOpacity(0.5),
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
                      final timeDelta = (details.primaryDelta! / _timelineContentWidth) * _totalDuration.inSeconds.toDouble();
                      layer.duration = layer.duration + Duration(microseconds: (timeDelta * 1000000).round());
                      if (layer.duration.inMicroseconds < 100000) {
                        layer.duration = const Duration(milliseconds: 100);
                      }
                    });
                  },
                  child: Container(
                    width: 8,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build a single layer name widget with drag handle.
  Widget _buildLayerName(TimelineLayer layer, int index) {
    return Padding(
      key: Key(layer.id),
      padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 8.0),
      child: Container(
        height: 32,

        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.blueGrey[700],
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _showEditNameDialog(layer.id, layer.name, isLayer: true),
                child: Text(
                  layer.name,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 16),
              onPressed: () => _deleteLayer(layer.id),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            // The ReorderableDragStartListener is placed on the entire row for long-press to reorder.
            ReorderableDragStartListener(
              index: index,
              child: const SizedBox(width: 20, child: Icon(Icons.drag_handle, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build the time ruler.
  Widget _buildTimeRuler() {
    final List<Widget> timeLabels = [];
    final double pixelsPerSecond = _timelineContentWidth / _totalDuration.inSeconds.toDouble();
    const double layerNamesWidth = 140.0;

    for (int i = 0; i <= _totalDuration.inSeconds; i++) {
      timeLabels.add(
        Positioned(
          left: (i * pixelsPerSecond) + layerNamesWidth, // Add padding for layer names.
          child: Column(
            children: [
              Text(
                '${i}s',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
              Container(
                width: 1,
                height: 5,
                color: Colors.black54,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: _timelineContentWidth + layerNamesWidth, // Match the width of the whole scroll view
      height: 40,
      color: Colors.white,
      child: Stack(
        children: [
          ...timeLabels,
          // Playhead time display
          AnimatedBuilder(
            animation: _horizontalScrollController,
            builder: (context, child) {
              final offset = _horizontalScrollController.hasClients ? _horizontalScrollController.offset : 0.0;
              final currentTime = (offset / _timelineContentWidth) * _totalDuration.inSeconds;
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
                    _formatTime(currentTime),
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

  // Helper method to build a marker indicator.
  Widget _buildMarkerIndicator(TimelineMarker marker, double timelineHeight) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          marker.positionInSeconds += details.primaryDelta! / (_timelineContentWidth / _totalDuration.inSeconds);
          if (marker.positionInSeconds < 0) marker.positionInSeconds = 0;
          if (marker.positionInSeconds > _totalDuration.inSeconds) marker.positionInSeconds = _totalDuration.inSeconds.toDouble();
        });
      },
      onTap: () => _showEditNameDialog(marker.id, marker.name, isLayer: false),
      onLongPress: () => _showMarkerContextMenu(marker),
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

  // Helper method to get color for a layer based on its type.
  Color _getLayerColor(String type) {
    switch (type) {
      case 'Video':
        return Colors.blue;
      case 'Audio':
        return Colors.green;
      case 'Text':
        return Colors.purple;
      default:
        return Colors.orange;
    }
  }

  // Helper method to build the playhead (current time indicator) overlay.
  Widget _buildPlayheadOverlay(double timelineHeight) {
    const double layerNamesWidth = 140.0;
    return AnimatedBuilder(
      animation: _horizontalScrollController,
      builder: (context, child) {
        final offset = _horizontalScrollController.hasClients ? _horizontalScrollController.offset : 0.0;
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

  // Show a dialog to edit the name of a layer or marker.
  Future<void> _showEditNameDialog(String id, String currentName, {required bool isLayer}) async {
    String newName = currentName;
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(isLayer ? 'تعديل اسم الطبقة' : 'تعديل اسم العلامة'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(hintText: 'أدخل الاسم الجديد'),
            controller: TextEditingController(text: currentName),
            onChanged: (value) {
              newName = value;
            },
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('حفظ'),
              onPressed: () {
                if (isLayer) {
                  _editLayerName(id, newName);
                } else {
                  _editMarkerName(id, newName);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Show a context menu for a layer.
  void _showLayerContextMenu(TimelineLayer layer) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(100, 100, 100, 100),
      items: [
        PopupMenuItem(
          value: 'duplicate',
          child: Text('نسخ'),
          onTap: () => _duplicateLayer(layer.id),
        ),
        PopupMenuItem(
          value: 'split',
          child: Text('تقسيم'),
          onTap: () => _splitLayer(layer.id),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Text('حذف'),
          onTap: () => _deleteLayer(layer.id),
        ),
      ],
    );
  }

  // Show a context menu for a marker.
  void _showMarkerContextMenu(TimelineMarker marker) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(100, 100, 100, 100),
      items: [
        PopupMenuItem(
          value: 'edit',
          child: Text('تعديل'),
          onTap: () => _showEditNameDialog(marker.id, marker.name, isLayer: false),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Text('حذف'),
          onTap: () => _deleteMarker(marker.id),
        ),
      ],
    );
  }
}
