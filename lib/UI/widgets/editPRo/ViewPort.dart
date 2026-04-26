import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' as ui;
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../../Model/proEdit/layer.dart';
import '../../../service/AppState.dart';
import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/services.dart';

Future<TextStyle> loadFontFromFile(String? path, double fontSize, Color color) async {
  if (path == null || path.isEmpty || !File(path).existsSync()) {

    return TextStyle(
      fontFamily: 'Arial',
      fontSize: fontSize,
      color: color,
      fontWeight: FontWeight.bold,
    );
  }

  final fontData = await File(path).readAsBytes();
  final fontLoader = ui.FontLoader('CustomFont');
  fontLoader.addFont(Future.value(ByteData.view(fontData.buffer)));
  await fontLoader.load();

  return TextStyle(
    fontFamily: 'CustomFont',
    fontSize: fontSize,
    color: color,
    fontWeight: FontWeight.bold,
  );
}

// A custom clipper to apply a polygon mask to a layer.
class _LayerMaskClipper extends CustomClipper<Path> {
  final List<Offset> maskPoints;

  _LayerMaskClipper(this.maskPoints);

  @override
  Path getClip(Size size) {
    if (maskPoints.isEmpty) {
      return Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    }
    Path path = Path();
    path.moveTo(maskPoints.first.dx, maskPoints.first.dy);
    for (int i = 1; i < maskPoints.length; i++) {
      path.lineTo(maskPoints[i].dx, maskPoints[i].dy);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _LayerMaskClipper oldClipper) {
    return oldClipper.maskPoints != maskPoints;
  }
}

// A custom painter to draw shapes.
class _ShapePainter extends CustomPainter {
  final String shapeName;

  _ShapePainter(this.shapeName);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    switch (shapeName.toLowerCase()) {
      case 'square':
        canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
        break;
      case 'circle':
        canvas.drawCircle(Offset(size.width / 2, size.height / 2), size.width / 2, paint);
        break;
      default:
        canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// The main widget
class ViewportEditPRO extends StatefulWidget {
  const ViewportEditPRO({super.key});

  @override
  State<ViewportEditPRO> createState() => _ViewportEditPROState();
}

class _ViewportEditPROState extends State<ViewportEditPRO> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appState = Provider.of<AppState>(context);

    for (final layer in appState.layers) {
      if (layer.type == TypeLayer.video &&
          !appState.videoControllers.containsKey(layer.id)) {
        _initializeVideoController(layer, appState);
      }
    }
  }

  Future<void> _initializeVideoController(Layer layer, appState) async {
    final controller = VideoPlayerController.file(File(layer.content));
    appState.videoControllers[layer.id] = controller;
    await controller.initialize();
    appState.updateLayer(layer.id, duration: controller.value.duration,
        width: controller.value.size.width / 2,
        height: controller.value.size.height / 2);

    setState(() {});
  }


  @override
  void dispose() {
    final appState = Provider.of<AppState>(context, listen: false);
    appState.videoControllers.forEach((key, controller) {
      controller.dispose();
    });
    appState.audioControllers.forEach((key, controller) {
      controller.dispose();
    });
    super.dispose();
  }

  Widget _buildLayerContent(Layer layer, AppState appState) {
    switch (layer.type) {
      case TypeLayer.ayah:
        if (layer.layers.isEmpty) {
          return const SizedBox.shrink();
        }
        return Stack(
          children: layer.layers.map((subLayer) {
            final isVisible = _isLayerVisible(
                subLayer, appState.currentTimeInSeconds);
            if (!isVisible) {
              return const SizedBox.shrink();
            }
            return Transform.translate(
              offset: Offset(subLayer.positionX, subLayer.positionY),
              child: _buildLayerBody(subLayer, appState, isGroupChild: true),
            );
          }).toList(),
        );
      case TypeLayer.group:
        if (layer.layers.isEmpty) {
          return const SizedBox.shrink();
        }
        return Stack(
          children: layer.layers.map((subLayer) {
            final isVisible = _isLayerVisible(
                subLayer, appState.currentTimeInSeconds);
            if (!isVisible) {
              return const SizedBox.shrink();
            }
            return Transform.translate(
              offset: Offset(subLayer.positionX, subLayer.positionY),
              child: _buildLayerBody(subLayer, appState, isGroupChild: true),
            );
          }).toList(),
        );
      case TypeLayer.text:
        return FutureBuilder<TextStyle>(
          future: loadFontFromFile(
              layer.properties.font.name, layer.properties.font.size,
              layer.properties.font.color),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const CircularProgressIndicator();
            return Text(
              layer.content.toString(),
              style: snapshot.data,
              textAlign: TextAlign.center,
            );
          },
        );

      case TypeLayer.image:
        return Image.file(
          File(layer.content),
          fit: BoxFit.cover,
        );
      case TypeLayer.video:
        final controller = appState.videoControllers[layer.id];
        if (controller != null && controller.value.isInitialized) {
          return VideoPlayer(controller);
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      case TypeLayer.shape:
        return CustomPaint(
          painter: _ShapePainter(layer.content.toString()),
          child: Container(),
        );
      case TypeLayer.audio:
        final controller = appState.audioControllers[layer.id];


        if (controller != null) {
          return const Center(
            child: SizedBox(),
          );
        } else {
          return const Center(child: SizedBox());
        }
    }
  }

  bool _isLayerVisible(Layer layer, double currentTimeInSeconds) {
    final startSeconds = layer.start.inMilliseconds / 1000.0;
    final endSeconds = (layer.start.inMilliseconds +
        layer.duration.inMilliseconds) / 1000.0;
    return currentTimeInSeconds >= startSeconds &&
        currentTimeInSeconds <= endSeconds;
  }


  Widget _buildLayerBody(Layer layer, AppState appState,
      {bool isGroupChild = false}) {
    return Opacity(
      opacity: layer.opacity,
      child: Transform(
        transform: Matrix4.identity()
          ..setEntry(3, 2, layer.is3D ? 0.001 : 0)
          ..translate(0.0, 0.0, layer.positionZ)
          ..rotateX(layer.rotationX)
          ..rotateY(layer.rotationY)
          ..rotateZ(layer.rotation)
          ..scale(
              layer.scaleX * (layer.isFlippedHorizontally ? -1 : 1) / 2,
              layer.scaleY * (layer.isFlippedVertically ? -1 : 1) / 2
          ),
        alignment: Alignment(layer.anchorPoint.dx, layer.anchorPoint.dy),
        child: ClipPath(
          clipper: layer.mask != null && layer.mask!.isNotEmpty
              ? _LayerMaskClipper(layer.mask!)
              : null,
          child: Container(
            width: layer.width,
            height: layer.height,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: isGroupChild
                  ? null
                  : Border.all(color: Theme
                  .of(context)
                  .primaryColor, width: 3),
            ),
            child: Center(child: _buildLayerContent(layer, appState)),
          ),
        ),
      ),
    );
  }

  Widget _buildLayerWidget(Layer layer, AppState appState) {
    final isSelected = appState.selectLayer != -1 ? appState.layers[appState
        .selectLayer]?.id == layer.id : false;
    final isVisible = layer.isVisible;
    final isTimelineVisible = _isLayerVisible(
        layer, appState.currentTimeInSeconds);
    if (!isVisible) {
      return const SizedBox.shrink();
    } else if (!isTimelineVisible) {
      return const SizedBox.shrink();
    } else if (!isVisible && !isTimelineVisible) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: layer.positionX / 3,
      top: layer.positionY / 3,
      child: Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: () {
                appState.selectLayers(layer);
              },
              onPanUpdate: (details) {
                if (isSelected && !layer.isLocked) {
                  appState.updateLayer(
                      layer.id,
                      positionX: layer.positionX + details.delta.dx,
                      positionY: layer.positionY + details.delta.dy,
                      saveHistory: false
                  );
                }
              },
              onPanEnd: (details) {
                if (isSelected && !layer.isLocked) {
                  appState.updateLayer(
                      layer.id,
                      saveHistory: true
                  );
                }
              },
              child: Container(
                width: layer.width,
                height: layer.height,
                decoration: BoxDecoration(
                  border: isSelected
                      ? Border.all(color: Theme
                      .of(context)
                      .primaryColor, width: 3)
                      : null,
                ),
                child: _buildLayerBody(layer, appState),
              ),
            ),

          ]),

    );
  }

  @override
  Widget build(BuildContext context) {
    var appState = Provider.of<AppState>(context);
    final sortedLayers = appState.layers.toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    return Center(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black),
          borderRadius: BorderRadius.circular(20),
        ),
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: sortedLayers.map((layer) {
            return _buildLayerWidget(layer, appState);
          }).toList(),
        ),
      ),
    );
  }



}