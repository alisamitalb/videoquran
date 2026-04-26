class Ayah {
  final int surah;
  final int ayah;
  final String text;
  final Duration? timeStart;
  final Duration? timeEnd;
  final int? segmentStart;
  final int? segmentEnd;
  final int? part;
  final List<AyahSegment>? segments;

  const Ayah({
    required this.surah,
    required this.ayah,
    required this.text,
    this.timeStart,
    this.timeEnd,
    this.segmentStart,
    this.segmentEnd,
    this.part,
    this.segments,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      surah: json['surah'],
      ayah: json['ayah'],
      text: json['text'],
      timeStart: json['timeStart'] != null ? Duration(milliseconds: json['timeStart']) : null,
      timeEnd: json['timeEnd'] != null ? Duration(milliseconds: json['timeEnd']) : null,
      segmentStart: json['segmentStart'],
      segmentEnd: json['segmentEnd'],
      part: json['part'],
      segments: json['segments'] != null
          ? (json['segments'] as List).map((s) => AyahSegment.fromJson(s)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'surah': surah,
    'ayah': ayah,
    'text': text,
    'timeStart': timeStart?.inMilliseconds,
    'timeEnd': timeEnd?.inMilliseconds,
    'segmentStart': segmentStart,
    'segmentEnd': segmentEnd,
    'part': part,
    'segments': segments?.map((s) => s.toJson()).toList(),
  };
}

class AyahSegment {
  final String text;
  final Duration timeStart;
  final Duration? timeEnd;
  final int startIndex; // موقعه داخل النص الأصلي
  final int endIndex;

  AyahSegment({
    required this.text,
    required this.timeStart,
    this.timeEnd,
    required this.startIndex,
    required this.endIndex,
  });

  factory AyahSegment.fromJson(Map<String, dynamic> json) {
    return AyahSegment(
      text: json['text'],
      timeStart: Duration(milliseconds: json['timeStart']),
      timeEnd: json['timeEnd'] != null ? Duration(milliseconds: json['timeEnd']) : null,
      startIndex: json['startIndex'],
      endIndex: json['endIndex'],
    );
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'timeStart': timeStart.inMilliseconds,
    'timeEnd': timeEnd?.inMilliseconds,
    'startIndex': startIndex,
    'endIndex': endIndex,
  };
}
