import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:videoquran/UI/widgets/glassyContainer.dart';
import 'package:videoquran/service/AppState.dart';
import 'package:provider/provider.dart';

import '../../../service/apis.dart';

const double _kItemSpacing = 16.0;

class VideoEditWidget extends StatefulWidget {
  final Map<String, Size> platformSpecs;
  final Map<String, Size> qualityYouTube;
  final Map<String, Size> qualityTikTok;
  final Map<String, Size> qualityInstagram;
  final Map<String, Size> qualityFacebook;

  final Map<String, Size> qualityCustom;
  const VideoEditWidget({
    super.key,
    this.platformSpecs = const {
      'يوتيوب': Size(1920, 1080),
      'تيك توك': Size(1080, 1920),
      'انستغرام': Size(1080, 1080),
      'فيسبوك': Size(1280, 720),
      'مخصص': Size(1280, 720),
    },
    this.qualityYouTube = const {
      'FHD': Size(1920, 1080),
      'HD': Size(1280, 720),
      'SD': Size(854, 480),
    },
    this.qualityTikTok = const {'FHD': Size(1080, 1920), 'HD': Size(720, 1280)},
    this.qualityInstagram = const {
      'HD': Size(1080, 1080),
      'Post': Size(1080, 1350),
    },
    this.qualityFacebook = const {
      'HD': Size(1280, 720),},

    this.qualityCustom = const {
      'FHD': Size(1920, 1080),}

  });

  @override
  State<VideoEditWidget> createState() => _VideoEditWidgetState();
}

class _VideoEditWidgetState extends State<VideoEditWidget> {
  String? selectedPlatform;
  String? selectedQuality;
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }


  void _updateCustomResolution(AppState appState) {
    double width = double.tryParse(_widthController.text) ?? 1280;
    double height = double.tryParse(_heightController.text) ?? 720;
    appState.videoConfig.resolution = Size(width, height);
    appState.updateVideoConfigSettings(appState.videoConfig);
  }
  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section for Resolution and Aspect Ratio
          if (appState.mySelectPRO != TypeProject.audio)  GlassyContainer(
          blur: appState.blurUIS,
            child: Column(
              children: [
                _buildSectionHeader(
                  context,
                  "الدقة والأبعاد",
                  CupertinoIcons.fullscreen,
                ),
                const SizedBox(height: 8),
                _buildPlatformChips(appState),
                if (selectedPlatform != null) ...[
                  const SizedBox(height: 12),
                  if (selectedPlatform != 'مخصص') _buildQualityChips(appState),
                  if (selectedPlatform == 'مخصص') _buildCustomInputFields(appState, theme),
                ],
              ],
            ),
          ),
          const SizedBox(height: _kItemSpacing),
          // Section for Bitrate
          if (appState.mySelectPRO == TypeProject.video ||
              appState.mySelectPRO == TypeProject.edit ||
              appState.mySelectPRO == TypeProject.myAudio)
            GlassyContainer(
          blur: appState.blurUIS,child: _buildBitrateSlider(appState, theme)),

          // Placeholder for Audio/Photo projects with no settings
          if (appState.mySelectPRO == TypeProject.audio)
            GlassyContainer(
          blur: appState.blurUIS,
              child: _EmptyState(
                icon: CupertinoIcons.speaker_slash_fill,
                message: "لا توجد إعدادات إضافية للصوت حاليًا",
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCustomInputFields(AppState appState, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: _buildTextField(_widthController, "العرض"),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text("×", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),

          Expanded(
            child: _buildTextField(_heightController, "الطول"),
          ),
          const SizedBox(width: 10),

          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(

              icon: const Icon(Icons.check, color: Colors.white),
              tooltip: "حفظ القياس المخصص",
              onPressed: (_widthController.text.isNotEmpty && _heightController.text.isNotEmpty)? () {

                _updateCustomResolution(appState);

                // تنبيه بسيط للمستخدم
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("تم تطبيق الأبعاد"),
                    duration: Duration(seconds: 1),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }:null,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8, right: 12, left: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformChips(AppState appState) {
    return _buildChipRow(
      items: widget.platformSpecs.entries.map((entry) {
        return _PlatformChip(
          label: entry.key,
          isSelected: selectedPlatform == entry.key,
          onTap: () {
            setState(() {
              selectedPlatform = entry.key;
              // Set a default quality when platform changes
              final qualities = _getQualityOptions();
              selectedQuality = qualities.keys.first;
              appState.videoConfig.resolution = qualities.values.first;
              appState.updateVideoConfigSettings(appState.videoConfig);
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildQualityChips(AppState appState) {
    final qualityOptions = _getQualityOptions();
    return _buildChipRow(
      items: qualityOptions.entries.map((entry) {
        var isCustom=entry.key=="مخصص";
        return isCustom?
        TextFormField(
          decoration: const InputDecoration(),
          onChanged: (value) {
            if (value.isNotEmpty) {}

          }
        ):

        _PlatformChip(
          label: entry.key,
          isSelected: selectedQuality == entry.key,
          onTap: () {
            setState(() {
              selectedQuality = entry.key;
              appState.videoConfig.resolution = entry.value;
              appState.updateVideoConfigSettings(appState.videoConfig);
            });
          },
        );
      }).toList(),
    );
  }

  Map<String, Size> _getQualityOptions() {
    switch (selectedPlatform) {
      case 'يوتيوب':
        return widget.qualityYouTube;
      case 'تيك توك':
        return widget.qualityTikTok;
      case 'انستغرام':
        return widget.qualityInstagram;
      case 'فيسبوك':
        return widget.qualityFacebook;
      case 'مخصص' :
        return widget.qualityCustom;
      default:
        return {};
    }
  }

  Widget _buildChipRow({required List<Widget> items}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(children: items),
    );
  }

  Widget _buildBitrateSlider(AppState appState, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    CupertinoIcons.speedometer,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'معدل البت',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                '${appState.videoConfig.biteVideo.toStringAsFixed(1)} Mbps',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          Slider(
            value: appState.videoConfig.biteVideo,
            min: 1,
            max: 10,
            divisions: 10,
            onChanged: (value) {
              appState.videoConfig.biteVideo = value;
              appState.updateVideoConfigSettings(appState.videoConfig);
            },
          ),
        ],
      ),
    );
  }
}

// ignore: unused_element
class _DurationSlider extends StatelessWidget {
  final String label;
  final double value;
  final double max;
  final ValueChanged<double> onChanged;

  const _DurationSlider({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${(value / 1000).toStringAsFixed(2)} ثانية'),
        Slider(
          value: value,
          min: 0,
          max: max,
          divisions: 20,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _PlatformChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _PlatformChip({
    required this.label,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (onTap != null) onTap!();
        },
        selectedColor: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.onSurface.withOpacity(0.05),
        labelStyle: TextStyle(
          color: isSelected
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(
          color: isSelected
              ? Colors.transparent
              : theme.colorScheme.onSurface.withOpacity(0.2),
        ),
        pressElevation: 0,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Icon(
            icon,
            size: 40,
            color: theme.colorScheme.onSurface.withOpacity(0.4),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}
