import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

Widget card({required Widget child}) {
  return Card(
      color: Colors.transparent,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(0.0),
        child: child,
      ));
}

String truncateText(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  int lastSpaceIndex = text.substring(0, maxLength).lastIndexOf(' ');


  return lastSpaceIndex != -1
      ? text.substring(0, lastSpaceIndex)
      : text.substring(0, maxLength);
}

Widget buildSliderCard({
  required IconData icon,
  required String title,
  required double value,
  required double min,
  required double max,
  required int divisions,
  required Function(double) onChanged,
}) {
  return Card(
    elevation: 0,
    color: Colors.transparent,
    child: Padding(
      padding: const EdgeInsets.all(0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon),
              const SizedBox(width: 4),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          SliderTheme(
            data: const SliderThemeData(
              trackHeight: 4,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              label: value.toStringAsFixed(1),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildColorPickerCard({
  required IconData icon,
  required String title,
  required Color color,
  required Function(Color) onChanged,
}) {
  return Card(
    elevation: 0,
    color: Colors.transparent,
    child: ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      trailing: ColorPickerButton(color: color, onColorChanged: onChanged),
    ),
  );
}

Widget buildVectorControl({
  required IconData icon,
  required String title,
  required double xValue,
  required double yValue,
  double xMax = 10,
  double yMax = 10,
  required Function(double) onXChanged,
  required Function(double) onYChanged,
}) {
  return Column(
    children: [
      Row(
        children: [
          Icon(icon),
          const SizedBox(width: 1),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Column(
              children: [
                const Text('X'),
                Slider(
                  value: xValue,
                  min: 0,
                  max: xMax / 1.15,
                  onChanged: onXChanged,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
            children: [
              const Text('Y'),
              Slider(
                value: yValue,
                min: 0,
                max: yMax / 1.15,
                onChanged: onYChanged,
              ),
            ],
          )),
        ],
      ),
    ],
  );
}

class ColorPickerButton extends StatelessWidget {
  final Color color;
  final ValueChanged<Color> onColorChanged;

  const ColorPickerButton({
    super.key,
    required this.color,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.color_lens, color: color),
              const SizedBox(width: 8),
              const Text('اختر اللون'),
            ],
          ),
          content: SingleChildScrollView(
            child: MaterialPicker(
              pickerColor: color,
              onColorChanged: onColorChanged,
              enableLabel: true,
              portraitOnly: true,
            ),
          ),
          actions: [
            TextButton(
              child: const Text(
                'تم',
              ),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade300, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: const Icon(Icons.colorize, color: Colors.white),
      ),
    );
  }
}
