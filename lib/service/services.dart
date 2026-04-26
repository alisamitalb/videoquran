import 'dart:io';

import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:videoquran/Model/SurahModel.dart';
import 'package:videoquran/service/apis.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:ui' as ui;

Future<Ayah?> fetchAyah(int targetSurah, int targetAyah) async {
  final String data = await rootBundle.loadString('assets/quran_v2.json');
  final List<dynamic> jsonList = json.decode(data);

  for (var item in jsonList) {
    if (item['surah'] == targetSurah && item['ayah'] == targetAyah) {
      return Ayah.fromJson(item);
    }
  }
  return null;
}


String convertToHindiNumbers(String input) {
  const arabicNumbers = '0123456789';
  const hindiNumbers = '٠١٢٣٤٥٦٧٨٩';

  return input.split('').map((char) {
    int index = arabicNumbers.indexOf(char);
    return index != -1 ? hindiNumbers[index] : char;
  }).join('');
}


Future<List<Map<String, dynamic>>> fetchRecitersData() async {
  final String data = await rootBundle.loadString('assets/readers.json');
  final Map<String, dynamic> jsonData = json.decode(data);

  List<dynamic> reciters = jsonData['reciters'];
  List<Map<String, dynamic>> recitersData = [];

  for (var reciter in reciters) {
    String reciterName = reciter['name'];
    List<Map<String, dynamic>> moshafList = [];

    for (var moshaf in reciter['moshaf']) {
      List<String> surahList = moshaf['surah_list'].split(',');
      String baseUrl = moshaf['server'];

      moshafList.add({
        "surah_numbers": surahList.map(int.parse).toList(),
        "audio_base_url": baseUrl,
      });
    }

    recitersData.add({
      "reciter_name": reciterName,
      "moshaf_data": moshafList,
    });
  }

  return recitersData;
}

Map<String, dynamic>? getReciterById(String identifier) {
  try {
    return reciters.firstWhere(
      (reciter) => reciter['identifier'] == identifier,
    );
  } catch (e) {
    return null;
  }
}

Future<String> getExternalStoragePath() async {
  Directory? directory = await getExternalStorageDirectory();
   return directory!.path;
}


Future<String> getAppStoragePath() async {
  final downloadPath = await getExternalStoragePath();

  return "$downloadPath/QuranVideo";
}

Future<void> createAppFolders() async {
  final basePath = await getAppStoragePath();

  await Directory('$basePath/data/downloadedAudio').create(recursive: true);
  await Directory('$basePath/data/audio').create(recursive: true);
  await Directory('$basePath/data/video').create(recursive: true);
  await Directory('$basePath/data/image').create(recursive: true);
  await Directory('$basePath/data/update').create(recursive: true);
  await Directory('$basePath/data/fonts').create(recursive: true);
  await Directory('$basePath/final').create(recursive: true);
}

Map<String, String> extractFileInfo(String fileName) {
  if(fileName.endsWith(".mp4")) {
    RegExp regExp = RegExp(r"videoEdited_(\d+)_(\d+)_(\d+)_(\d+)\.mp4");
    final match = regExp.firstMatch(fileName);

    if (match != null) {
      return {
        'surah': match.group(1) ?? '',
        'fromAyah': match.group(2) ?? '',
        'toAyah': match.group(3) ?? '',
        'reciter':  'فيديو معدل',
        'randomNumber': match.group(4) ?? '',
      };
    }
  }

  if(fileName.endsWith(".mp4")) {
    RegExp regExp = RegExp(r"Quranvideo_(\d+)_(\d+)_(\d+)_([^_]+)_(\d+)\.mp4");
    final match = regExp.firstMatch(fileName);

    if (match != null) {
      return {
        'surah': match.group(1) ?? '',
        'fromAyah': match.group(2) ?? '',
        'toAyah': match.group(3) ?? '',
        'reciter': match.group(4) ?? '',
        'randomNumber': match.group(5) ?? '',
      };
    }
  }else if(fileName.endsWith(".mp3")){
    RegExp regExp = RegExp(r"audio_(\d+)_(\d+)_(\d+)_([^_]+)_(\d+)\.mp3");
    final match = regExp.firstMatch(fileName);

    if (match != null) {
      return {
        'surah': match.group(1) ?? '',
        'fromAyah': match.group(2) ?? '',
        'toAyah': match.group(3) ?? '',
        'reciter': match.group(4) ?? '',
        'randomNumber': match.group(5) ?? '',
      };
  }
  }else if(fileName.split("/").last.startsWith("images")){
    RegExp regExp = RegExp(r"images_(\d+)_(\d+)_(\d+)_(\d+)");
    final match = regExp.firstMatch(fileName);

    if (match != null) {
      return {
        'surah': match.group(1) ?? '',
        'fromAyah': match.group(2) ?? '',
        'toAyah': match.group(3) ?? '',
        'reciter':'مجلد صور',
        'randomNumber': match.group(4) ?? '',
      };
    }
  }else if(fileName.endsWith(".png")){
    RegExp regExp = RegExp(r"quran_image_(\d+)_(\d+)_(\d+)\.png");
    final match = regExp.firstMatch(fileName);

    if (match != null) {
      return {
        'surah': match.group(1) ?? '',
        'fromAyah': match.group(2) ?? '',
        'toAyah':  '',
        'reciter':  'صورة',
        'randomNumber': match.group(3) ?? '',
      };
    }

  }

  return {};
}


Future<List<FileSystemEntity>> getVideoFiles() async {
  final basePath = await getAppStoragePath();
  final videoDir = Directory('$basePath/final');
  if (!await videoDir.exists()) return [];

  List<FileSystemEntity> files = await videoDir.list().toList();

  return files;
}



Future<ui.Image> loadImageFromPath(String path) async {
  try {
    Uint8List bytes;

    if (path.startsWith('/')) {
      // تحميل الصورة من المسار المحلي
      bytes = await File(path).readAsBytes();
    } else {
      // تحميل الصورة من مجلد الـ assets
      ByteData data = await rootBundle.load(path);
      bytes = data.buffer.asUint8List();
    }

    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    return frameInfo.image;
  } catch (e) {
    throw Exception("فشل تحميل الصورة: $e");
  }
}
String convertToArabicNumbers(String input) {
  const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const arabic  = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  for (int i = 0; i < english.length; i++) {
    input = input.replaceAll(english[i], arabic[i]);
  }
  return input;
}

String formatTime(double seconds) {
  final int h = (seconds / 3600).floor();
  final int m = ((seconds % 3600) / 60).floor();
  final int s = (seconds % 60).floor();
  final int ms = ((seconds - s) * 1000).round();
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s
      .toString()
      .padLeft(2, '0')}.${ms.toString().padLeft(3, '0')}';
}
