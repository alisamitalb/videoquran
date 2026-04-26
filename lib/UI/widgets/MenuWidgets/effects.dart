import 'dart:math';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:videoquran/UI/widgets/glassyContainer.dart';
import 'package:videoquran/service/AppState.dart';

import 'package:provider/provider.dart';
import '../../../service/apis.dart';
import 'EditsTexts/heWidgets.dart';

const double _kItemSpacing = 16.0;

// ignore: must_be_immutable
class Effects extends StatefulWidget {
  Effects({super.key, required this.appState});
  AppState appState;

  @override
  State<Effects> createState() => _EffectsState();
}

class _EffectsState extends State<Effects> {
  @override
  Widget build(BuildContext context) {
    AppState appState = widget.appState;
    final index = appState.ayahsNum.indexOf(appState.selectAyah);
    if (index == -1) return const Center(child: Text("الرجاء تحديد آية أولاً"));

    final settings = appState.applyAllTextSettings
        ? appState.textSettings
        : appState.ayahsModel[index];
    final hasImage = settings.backgroundImagePath.isNotEmpty;
    final hasVideo =
        settings.backgroundVideoPath.isNotEmpty ||
        appState.videoEditFile.path.isNotEmpty;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            SizedBox(height: 16),

            if (hasImage && appState.mySelectPRO == TypeProject.video ||
                appState.mySelectPRO == TypeProject.photos && hasImage ||
                appState.mySelectPRO == TypeProject.myAudio && hasImage) ...[
              GlassyContainer(
          blur: appState.blurUIS,child: _buildEffectControls()),
            ],
            if (hasVideo && appState.mySelectPRO == TypeProject.video ||
                appState.mySelectPRO == TypeProject.edit && hasVideo ||
                appState.mySelectPRO == TypeProject.myAudio && hasVideo) ...[
              const SizedBox(height: _kItemSpacing),
              _buildEffectsControls(appState),
            ],
            SizedBox(height: 16),
            if (appState.mySelectPRO == TypeProject.video ||
                appState.mySelectPRO == TypeProject.edit ||
                appState.mySelectPRO == TypeProject.myAudio)
              GlassyContainer(
          blur: appState.blurUIS,
                child: Column(
                  children: [
                    _buildSectionHeader(
                      context,
                      "الحركات",
                      CupertinoIcons.wand_stars,
                    ),
                    _buildFadeSwitch(appState),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: appState.videoConfig.fadeEnabled
                          ? _buildFadeControls(appState)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            SizedBox(height: 16),
    if( appState.mySelectPRO != TypeProject.photos) GradientOptions(appState: appState),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildFadeSwitch(AppState appState) {
    return SwitchListTile(
      title: const Text(
        "تفعيل التلاشي",
        style: TextStyle(fontWeight: FontWeight.w500),
      ),
      value: appState.videoConfig.fadeEnabled,
      onChanged: (value) {
        appState.videoConfig.fadeEnabled = value;
        appState.updateVideoConfigSettings(appState.videoConfig);
      },
      activeColor: Theme.of(context).colorScheme.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      dense: true,
    );
  }

  Widget _buildFadeControls(AppState appState) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: _DurationSlider(
            label: 'مدة التلاشي',
            value: appState.videoConfig.fadeDuration.inMilliseconds.toDouble(),
            max: 2000,
            onChanged: (value) {
              appState.videoConfig.fadeDuration = Duration(
                milliseconds: value.toInt(),
              );
              appState.updateVideoConfigSettings(appState.videoConfig);
            },
          ),
        ),
        SwitchListTile(
          title: const Text(
            "تفعيل التلاشي بين النصوص",
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          value: appState.videoConfig.fadeEnabledText,
          onChanged: (value) {
            appState.videoConfig.fadeEnabledText = value;
            appState.updateVideoConfigSettings(appState.videoConfig);
          },
          activeColor: Theme.of(context).colorScheme.primary,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          dense: true,
        ),
      ],
    );
  }
  Widget _gradient(AppState appState) {
    return  Container(
 //     padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "خيارات التدرج اللوني",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text("تدرج لوني من الأعلى"),
            value: appState.videoConfig.gradienttop,
            onChanged: (v) {
              appState.videoConfig.gradienttop = v!;
              appState.updateVideoConfigSettings(appState.videoConfig);
            },
          ),
          if (appState.videoConfig.gradienttop) ...[
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('من الأعلى إلى الوسط'),
                    value: appState.videoConfig.gradienttopCenter,
                    onChanged: (v) {
                      appState.videoConfig.gradienttopCenter = v;
                      appState.updateVideoConfigSettings(appState.videoConfig);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('لون أبيض من الأعلى'),
                    value: appState.videoConfig.gradienttopwhite,
                    onChanged: (v) {
                      appState.videoConfig.gradienttopwhite = v;
                      appState.updateVideoConfigSettings(appState.videoConfig);
                    },
                  ),
                ],
              ),
            ),
          ],
          Divider(),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text("تدرج لوني من الأسفل"),
            value: appState.videoConfig.gradientbottom,
            onChanged: (v) {
              appState.videoConfig.gradientbottom = v!;
              appState.updateVideoConfigSettings(appState.videoConfig);
            },
          ),
          if (appState.videoConfig.gradientbottom) ...[
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('من الأسفل إلى الوسط'),
                    value: appState.videoConfig.gradientbottomCenter,
                    onChanged: (v) {
                      appState.videoConfig.gradientbottomCenter = v;
                      appState.updateVideoConfigSettings(appState.videoConfig);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('لون أبيض من الأسفل'),
                    value: appState.videoConfig.gradientbottomwhite,
                    onChanged: (v) {
                      appState.videoConfig.gradientbottomwhite = v;
                      appState.updateVideoConfigSettings(appState.videoConfig);
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEffectControls() {
    final appState = Provider.of<AppState>(context);
    var index = widget.appState.ayahsNum.indexOf(widget.appState.selectAyah);
    final settings = appState.applyAllTextSettings
        ? appState.textSettings
        : appState.ayahsModel[index];

    return SingleChildScrollView(
      child: settings.backgroundImagePath != ""
          ? Column(
              children: [
                _buildSectionHeader(
                  context,
                  'التعديل على الصورة',
                  CupertinoIcons.wand_stars,
                ),
                card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text("تفعيل فلتر اللون"),
                        value: settings.enableColorFilter,
                        onChanged: (value) {
                          settings.enableColorFilter = value;
                          appState.updateTextSettings(settings);
                        },
                      ),
                      if (settings.enableColorFilter)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // السطر الأول: اختيار اللون ونمط الدمج
                              Row(
                                children: [
                                  // زر اختيار اللون مع تسمية بسيطة
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ColorPickerButton(
                                        color: settings.imageColor,
                                        onColorChanged: (color) {
                                          settings.imageColor = color;
                                          appState.updateTextSettings(settings);
                                        },
                                      ),
                                      const Text("اللون", style: TextStyle(fontSize: 10)),
                                    ],
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<BlendMode>(
                                          value: settings.imageBlendModeColor,
                                          isExpanded: true,

                                          items: BlendMode.values.map((mode) {
                                            return DropdownMenuItem<BlendMode>(
                                              value: mode,
                                              child: Text(mode.toString().split('.').last),
                                            );
                                          }).toList(),
                                          onChanged: (newMode) {
                                            if (newMode != null) {
                                              setState(() {
                                                settings.imageBlendModeColor = newMode;
                                              });
                                              appState.updateTextSettings(settings);
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),


                              Row(
                                children: [
                                  Icon(Icons.opacity, size: 18, ),
                                  Expanded(
                                    child:
                                       Slider(
                                        value: settings.imageColor.opacity,
                                        min: 0.0,
                                        max: 1.0,
                                        onChanged: (value) {
                                          setState(() {
                                            settings.imageColor = settings.imageColor.withOpacity(value);
                                          });
                                          appState.updateTextSettings(settings);
                                        },
                                      ),
                                    ),


                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text("تفعيل التمويه"),
                        value: settings.enableBlur,
                        onChanged: (value) {
                          settings.enableBlur = value;
                          appState.updateTextSettings(settings);
                        },
                      ),
                      if (settings.enableBlur)
                        Column(
                          children: [
                            Slider(
                              value: settings.blurSigmaX,
                              min: 0,
                              max: 100,
                              divisions: 100,
                              label:
                                  'تمويه المحور X: ${settings.blurSigmaX.toStringAsFixed(1)}',
                              onChanged: (value) {
                                settings.blurSigmaX = value;
                                appState.updateTextSettings(settings);
                              },
                            ),
                            Slider(
                              value: settings.blurSigmaY,
                              min: 0,
                              max: 100,
                              divisions: 100,
                              label:
                                  'تمويه المحور Y: ${settings.blurSigmaY.toStringAsFixed(1)}',
                              onChanged: (value) {
                                settings.blurSigmaY = value;
                                appState.updateTextSettings(settings);
                              },
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text("تفعيل تأثير التمويه 2"),
                        value: settings.enableGlow,
                        onChanged: (value) {
                          settings.enableGlow = value;
                          appState.updateTextSettings(settings);
                        },
                      ),
                      if (settings.enableGlow)
                        Slider(
                          value: settings.glowIntensity,
                          min: 0,
                          max: 100,
                          divisions: 100,
                          label:
                              'شدة التأثير المتوهج: ${settings.glowIntensity.toStringAsFixed(1)}',
                          onChanged: (value) {
                            settings.glowIntensity = value;
                            appState.updateTextSettings(settings);
                          },
                        ),
                    ],
                  ),
                ),
                card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text("تفعيل وضع المزج"),
                        value: settings.enableBlendMode,
                        onChanged: (value) {
                          settings.enableBlendMode = value;
                          appState.updateTextSettings(settings);
                        },
                      ),
                      if (settings.enableBlendMode)
                        DropdownMenu<BlendMode>(
                          initialSelection: settings.imageBlendMode,
                          dropdownMenuEntries: BlendMode.values.map((mode) {
                            return DropdownMenuEntry<BlendMode>(
                              value: mode,
                              label: mode
                                  .toString()
                                  .split('.')
                                  .last, // عرض اسم الوضع فقط
                            );
                          }).toList(),
                          onSelected: (BlendMode? newMode) {
                            if (newMode != null) {
                              // تأكد من تحديث الحالة إذا كنت تستخدم StatefulWidget
                              setState(() {
                                settings.imageBlendMode = newMode;
                              });
                            }
                          },
                        ),
                    ],
                  ),
                ),
                card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text("تفعيل AntiAlias"),
                        value: settings.enableAntiAlias,
                        onChanged: (value) {
                          settings.enableAntiAlias = value;
                          appState.updateTextSettings(settings);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            )
          : settings.backgroundVideoPath != ""
          ? const Column(children: [Divider()])
          : const SizedBox(),
    );
  }

  Widget _buildEffectsControls(AppState appState) {
    return GlassyContainer(
          blur: appState.blurUIS,
      child: Column(
        children: [
          _buildSectionHeader(context, 'المؤثرات', CupertinoIcons.wand_stars),
          _buildAnimationSwitch(
            appState,
            "تظليل الفيديو",
            appState.videoConfig.enableColorVideo,
            (s) {
              appState.videoConfig.enableColorVideo = s;
              appState.updateVideoConfigSettings(appState.videoConfig);
            },
          ),

          if (appState.videoConfig.enableColorVideo) ...[
            Slider(
              value: appState.videoConfig.valueColorVideo,
              min: 0.0,
              max: 1.0,
              label:
                  'شدة التأثير : ${appState.videoConfig.valueColorVideo.toStringAsFixed(1)}',
              onChanged: (value) {
                appState.videoConfig.valueColorVideo = value;
                appState.updateVideoConfigSettings(appState.videoConfig);
              },
            ),
            ColorPickerButton(
              color: appState.videoConfig.videoColor,
              onColorChanged: (color) {
                appState.videoConfig.videoColor = color;
                appState.updateVideoConfigSettings(appState.videoConfig);
              },
            ),
            SizedBox(height: 10),
          ],

          // _buildAnimationSwitch(
          //   appState, 'تكبير الفيديو', appState.videoConfig.zoomEnabledVideo,
          //       (v) => appState.videoConfig.zoomEnabledVideo = v,
          // ),
          // _buildAnimationSwitch(
          //   appState, 'انزلاق تلقائي', appState.videoConfig.slideAnimationEnabled,
          //       (v) => appState.videoConfig.slideAnimationEnabled = v,
          // ),
          const _DividerGlassy(),
          _buildAnimationSwitch(
            appState,
            'تأثير ضبابي',
            appState.videoConfig.blurEffectEnabled,
            (v) => appState.videoConfig.blurEffectEnabled = v,
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: appState.videoConfig.blurEffectEnabled
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Slider(
                      max: 20,
                      min: 0,
                      divisions: 20,
                      label: appState.videoConfig.blurEffectValue
                          .toStringAsFixed(1),
                      value: appState.videoConfig.blurEffectValue,
                      onChanged: (v) {
                        appState.videoConfig.blurEffectValue = v;
                        appState.updateVideoConfigSettings(
                          appState.videoConfig,
                        );
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimationSwitch(
    AppState appState,
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      value: value,
      onChanged: (v) {
        onChanged(v);
        appState.updateVideoConfigSettings(appState.videoConfig);
      },
      activeColor: Theme.of(context).colorScheme.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      dense: true,
    );
  }
}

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

Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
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

class _DividerGlassy extends StatelessWidget {
  const _DividerGlassy();
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: Colors.white.withOpacity(0.12),
    );
  }
}


class GradientOptions extends StatelessWidget {
  final AppState appState;
  const GradientOptions({Key? key, required this.appState}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'خيارات التدرج اللوني',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 16),

        // قسم Top Gradient
        LiquidGlassPanelCustom(
          blurSigma: 20,
          tintOpacity: 0.15,
          borderOpacity: 0.25,
          child: _GradientSection(
            title: 'تدرج لوني من الأعلى',
            enabled: appState.videoConfig.gradienttop,
            onToggled: (v) {
              appState.videoConfig.gradienttop = v!;
              appState.updateVideoConfigSettings(appState.videoConfig);
            },
            children: [
              _AnimatedOption(
                label: 'من الأعلى إلى الوسط',
                value: appState.videoConfig.gradienttopCenter,
                onChanged: (v) {
                  appState.videoConfig.gradienttopCenter = v;
                  appState.updateVideoConfigSettings(appState.videoConfig);
                },
                visible: appState.videoConfig.gradienttop,
              ),
              _AnimatedOption(
                label: 'لون أبيض من الأعلى',
                value: appState.videoConfig.gradienttopwhite,
                onChanged: (v) {
                  appState.videoConfig.gradienttopwhite = v;
                  appState.updateVideoConfigSettings(appState.videoConfig);
                },
                visible: appState.videoConfig.gradienttop,
              ),
            ],
          ),
        ),

        SizedBox(height: 12),

        // قسم Bottom Gradient
        LiquidGlassPanelCustom(
          blurSigma: 24,
          tintOpacity: 0.15,
          borderOpacity: 0.25,
          child: _GradientSection(
            title: 'تدرج لوني من الأسفل',
            enabled: appState.videoConfig.gradientbottom,
            onToggled: (v) {
              appState.videoConfig.gradientbottom = v!;
              appState.updateVideoConfigSettings(appState.videoConfig);
            },
            children: [
              _AnimatedOption(
                label: 'من الأسفل إلى الوسط',
                value: appState.videoConfig.gradientbottomCenter,
                onChanged: (v) {
                  appState.videoConfig.gradientbottomCenter = v;
                  appState.updateVideoConfigSettings(appState.videoConfig);
                },
                visible: appState.videoConfig.gradientbottom,
              ),
              _AnimatedOption(
                label: 'لون أبيض من الأسفل',
                value: appState.videoConfig.gradientbottomwhite,
                onChanged: (v) {
                  appState.videoConfig.gradientbottomwhite = v;
                  appState.updateVideoConfigSettings(appState.videoConfig);
                },
                visible: appState.videoConfig.gradientbottom,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class LiquidGlassPanelCustom extends StatelessWidget {
  final Widget child;
  final double blurSigma;        // قوة الضبابية الأساسية
  final double offsetBlurSigma;  // ضبابية مصغّرة ومحاكية للانكسار
  final Offset offset;           // إزاحة الطبقة المصغّرة
  final double tintOpacity;      // شفافية الملء
  final double borderOpacity;    // شفافية الحدود
  final double borderWidth;      // سماكة الحدود
  final double borderRadius;     // حواف مستديرة
  final Alignment highlightBegin; // بداية تدرّج الهايلايت
  final Alignment highlightEnd;   // نهاية تدرّج الهايلايت

  const LiquidGlassPanelCustom({
    Key? key,
    required this.child,
    this.blurSigma = 24.0,
    this.offsetBlurSigma = 10.0,
    this.offset = const Offset(-4, -4),
    this.tintOpacity = 0.15,
    this.borderOpacity = 0.25,
    this.borderWidth = 1.2,
    this.borderRadius = 24.0,
    this.highlightBegin = Alignment.topLeft,
    this.highlightEnd = Alignment.bottomRight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: [
          // الطبقة الأساسية للبلور
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
            child: Container(color: Colors.transparent),
          ),
          // طبقة ثانوية مع إزاحة لتقليد الانكسار الخفيف
          Transform.translate(
            offset: offset,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                  sigmaX: offsetBlurSigma, sigmaY: offsetBlurSigma),
              child: Container(color: Colors.transparent),
            ),
          ),
          // حشوة زجاجية
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(tintOpacity),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: Colors.white.withOpacity(borderOpacity),
                width: borderWidth,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ],
              // طبقة الهايلايت العلوية
              gradient: RadialGradient(
                center: Alignment.topLeft,
                radius: 1.5,
                colors: [
                  Colors.white.withOpacity(0.2),
                  Colors.white.withOpacity(0.0),
                ],
                stops: [0.0, 1.0],
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: child,
          ),
        ],
      ),
    );
  }
}
class LiquidGlassPanel extends StatelessWidget {
  final Widget child;
  final double blurSigma;
  final double tintOpacity;
  final double borderOpacity;
  final double borderWidth;
  final double borderRadius;

  const LiquidGlassPanel({
    Key? key,
    required this.child,
    this.blurSigma = 20.0,
    this.tintOpacity = 0.2,
    this.borderOpacity = 0.3,
    this.borderWidth = 1.2,
    this.borderRadius = 24.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(tintOpacity),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: Colors.white.withOpacity(borderOpacity),
              width: borderWidth,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: child,
        ),
      ),
    );
  }
}

class _GradientSection extends StatelessWidget {
  final String title;
  final bool enabled;
  final ValueChanged<bool?> onToggled;
  final List<Widget> children;

  const _GradientSection({
    Key? key,
    required this.title,
    required this.enabled,
    required this.onToggled,
    required this.children,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          value: enabled,
          onChanged: onToggled,
        ),
        ...children,
      ],
    );
  }
}

class _AnimatedOption extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool visible;

  const _AnimatedOption({
    Key? key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.visible,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 300),
      transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
      child: visible
          ? SwitchListTile(
        key: ValueKey(label),
        contentPadding: EdgeInsets.only(right: 16),
        title: Text(label),
        value: value,
        onChanged: onChanged,
      )
          : SizedBox.shrink(key: ValueKey('$label-hidden')),
    );
  }
}