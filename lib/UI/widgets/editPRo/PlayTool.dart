import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:flutter/cupertino.dart';
import 'package:uuid/uuid.dart';

import 'package:videoquran/Model/proEdit/effects.dart';
import 'package:videoquran/Model/proEdit/layer.dart';
import 'package:videoquran/Model/proEdit/marker.dart';
import 'package:videoquran/Model/proEdit/properties.dart';

class PlayTool extends StatefulWidget {
  const PlayTool({super.key});

  @override
  State<PlayTool> createState() => _PlayToolState();
}

class _PlayToolState extends State<PlayTool> {
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isPlaying = appState.playheadController.isAnimating;
    final isAddMode = appState.modeToolSelect == ModeTools.add;
    final isSelectMode = appState.modeToolSelect == ModeTools.select;
    final isLayersVisible =  appState.modeToolSelect == ModeTools.select;
    final isLayerSelected =
        appState.selectLayer != -1 && appState.selectLayer < appState.layers.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildActionButton(
            icon: isAddMode ? Icons.close : Icons.add_circle_outline_rounded,
            tooltip: isAddMode ? 'إلغاء وضع الإضافة' : 'إضافة طبقة',
            onPressed: () {
              appState.modeToolSelectSwich(
                  isAddMode ? ModeTools.play : ModeTools.add);
            },
            size: 30,
            activeColor: isAddMode ? Colors.red.shade500 : Colors.blue.shade500,
          ),

          Expanded(
            child: AnimatedSwitcher(
              switchInCurve: Curves.easeIn,
              switchOutCurve: Curves.easeOut,
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (Widget child, Animation<double> animation) {
                final offsetAnimation = Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation);
                return SlideTransition(position: offsetAnimation, child: child);
              },
              child: isAddMode
                  ? _buildAddButtons(appState)
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // تم تغليف هذا الصف الآن بـ SingleChildScrollView
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _buildPlaybackAndZoomButtons(appState, isPlaying),
                  ),

                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    crossFadeState: isSelectMode && isLayersVisible
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: const SizedBox.shrink(),
                    secondChild: _buildLayerSettingsButtons(
                        appState, appState.currentTimeInSeconds, isLayerSelected),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButtons(AppState appState) {
    return SingleChildScrollView(
      key: const ValueKey('add_buttons'),
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.video_file_rounded,
            tooltip: 'إضافة فيديو',
            onPressed: () => appState.piker(FileType.video, appState),
            activeColor: Colors.blue.shade400,
          ),
          _buildActionButton(
            icon: Icons.photo_rounded,
            tooltip: 'إضافة صورة',
            onPressed: () => appState.piker(FileType.image, appState),
            activeColor: Colors.purple.shade400,
          ),
          _buildActionButton(
            icon: Icons.audio_file_rounded,
            tooltip: 'إضافة صوت',
            onPressed: () => appState.piker(FileType.audio, appState),
            activeColor: Colors.orange.shade400,
          ),
          _buildActionButton(
            icon: CupertinoIcons.textformat_abc,
            tooltip: 'إضافة نص',
            onPressed: appState.addText,
            activeColor: Colors.green.shade400,
          ),
          _buildActionButton(
            icon: Icons.shape_line_rounded,
            tooltip: 'إضافة شكل',
            onPressed: appState.addShape,
            activeColor: Colors.brown.shade400,
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackAndZoomButtons(
      AppState appState,
      bool isPlaying,
      ) {
    return Row(
      key: const ValueKey('playback_buttons'),
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(
          icon: Icons.undo,
          tooltip: 'تراجع',
          onPressed: appState.pointer > 0 ? appState.undoHistory : null,
        ),
        _buildActionButton(
          icon: Icons.redo,
          tooltip: 'إعادة',
          onPressed: appState.pointer < appState.history.length - 1 ? appState.redoHistory : null,
        ),
        _buildActionButton(
          icon: Icons.skip_previous_rounded,
          tooltip: 'انتقال إلى البداية',
          onPressed: appState.goToStart,
        ),
        _buildActionButton(
          icon: isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
          tooltip: isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
          onPressed: () => appState.playPause(appState),
          activeColor: Colors.blue.shade400,
          size: 48.0,
        ),
        _buildActionButton(
          icon: Icons.skip_next_rounded,
          tooltip: 'انتقال إلى النهاية',
          onPressed: appState.goToEnd,
        ),
        _buildActionButton(
          icon: Icons.zoom_out_rounded,
          tooltip: 'تصغير',
          onPressed: appState.zoomLevel > 0.2 ? appState.zoomOut : null,
        ),
        _buildActionButton(
          icon: Icons.zoom_in_rounded,
          tooltip: 'تكبير',
          onPressed: appState.zoomLevel < 1.0 ? appState.zoomIn : null,
        ),
      ],
    );
  }

  Widget _buildLayerSettingsButtons(
      AppState appState, double currentTime, bool isLayerSelected) {
    return Row(
      key: const ValueKey('layer_settings_buttons'),
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
      if(appState.selectLayer != -1)
      if(appState.layers[appState.selectLayer].type==TypeLayer.ayah
          ||appState.layers[appState.selectLayer].type==TypeLayer.group)
        _buildActionButton(
          icon: Icons.menu_open_rounded,
          tooltip: 'فتح المجموعة المحددة',
          onPressed: () {
            appState.modeToolSelectSwich(ModeTools.timelineIn);
          },
        ),


        _buildActionButton(
          icon: Icons.menu_rounded,
          tooltip: 'اعدادا الطبقة المحددة',
          onPressed: () {
            appState.modeToolSelectSwich(ModeTools.menu);
          },
        ),
        _buildActionButton(
          icon: Icons.content_cut_rounded,
          tooltip: 'تقسيم الطبقة المحددة',
          onPressed: isLayerSelected ? () => appState.splitSelectedLayer(currentTime) : null,
        ),
        _buildActionButton(
          icon: Icons.delete_rounded,
          tooltip: 'حذف الطبقة المحددة',
          onPressed: isLayerSelected ? () => appState.deleteLayer(appState.layers[appState.selectLayer]) : null,
        ),
        _buildActionButton(
          icon: Icons.copy_rounded,
          tooltip: 'تكرار الطبقة المحددة',
          onPressed: isLayerSelected ? () => appState.duplicateSelectedLayer() : null,
        ),
        _buildActionButton(
          icon: Icons.keyboard_arrow_up_rounded,
          tooltip: 'إخفاء الإعدادات',
          onPressed: () => appState.modeToolSelectSwich(ModeTools.play),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    Color? activeColor,
    double size = 20.0,
  }) {
    final isEnabled = onPressed != null;

    final Color color = activeColor ?? Theme.of(context).iconTheme.color!;
    final Color disabledColor = color.withOpacity(0.3);

    return Material(
      color: Colors.transparent,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: TweenAnimationBuilder<Color?>(
          tween: ColorTween(
            begin: isEnabled ? disabledColor : color,
            end: isEnabled ? color : disabledColor,
          ),
          duration: const Duration(milliseconds: 200),
          builder: (BuildContext context, Color? value, Widget? child) {
            return Icon(
              icon,
              color: value,
              size: size,
            );
          },
        ),
      ),
    );
  }
}