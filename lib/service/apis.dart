
library;

import 'dart:convert';
import 'package:http/http.dart' as http;

enum TypeProject{photos,video,audio,myAudio,edit,pro}
enum Resolution {youtube,tiktok,instagram}


Future<String?> getUrlAudio(int s, int ayah, String idReader) async {
  String url;

  https://everyayah.com/data/warsh/warsh_Abdul_Basit_128kbps/
  if(idReader == "ar.warshyassinaljazaery"){
    url = "https://everyayah.com/data/warsh_yassin_al_jazaery_64kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else

    if(idReader == "ar.warshAbdulBasit"){
    url = "https://everyayah.com/data/warsh_Abdul_Basit_128kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else

    if(idReader == "ar.warshibrahimaldosary"){
    url = "https://everyayah.com/data/warsh_ibrahim_aldosary_128kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else

    if(idReader == "ar.KhaalidAbdullaahalQahtaanee"){
    url = "https://everyayah.com/data/Khaalid_Abdullaah_al-Qahtaanee_192kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else





  if(idReader == "ar.ahmedneana"){
    url = "https://everyayah.com/data/Ahmed_Neana_128kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else
  if(idReader == "ar.muhsinalqasim"){
    url = "https://everyayah.com/data/Muhsin_Al_Qasim_192kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else
  if(idReader == "ar.salahaludair"){
    url = "https://everyayah.com/data/Salah_Al_Budair_128kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else
  if(idReader == "ar.abdullahmatroud"){
    url = "https://everyayah.com/data/Abdullah_Matroud_128kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else
  if(idReader == "ar.mahmoudbanna"){
    url = "https://everyayah.com/data/mahmoud_ali_al_banna_32kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else
  if(idReader == "ar.alijaber"){
    url = "https://everyayah.com/data/Ali_Jaber_64kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  }else
  if (idReader == "ar.yasser") {
    url =
        "https://the-quran-project.github.io/Quran-Audio/Data/4/${s}_$ayah.mp3";
  } else if (idReader == "ar.ghamadi") {
    url =
        "https://www.everyayah.com/data/Ghamadi_40kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  } else if (idReader == "ar.fares") {
    url =
        "https://www.everyayah.com/data/Fares_Abbad_64kbps/${padNumber(s)}${padNumber(ayah)}.mp3";
  } else if (idReader == "ar.nasser") {
    url =
        "https://the-quran-project.github.io/Quran-Audio/Data/3/${s}_$ayah.mp3";
  } else {
    url = "https://api.alquran.cloud/v1/ayah/$s:$ayah/$idReader";
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      Map<String, dynamic> data = json.decode(response.body);
      return data["data"]["audio"]; // إرجاع رابط الصوت الصحيح
    } else {

      return null; // في حالة الفشل
    }
  }

  return url; // إرجاع الرابط
}

Future<String> getTafser(int s, int ayah, String idTafser) async {
  if(idTafser != ""){
  var url = "https://api.alquran.cloud/v1/ayah/$s:$ayah/$idTafser";
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    Map<String, dynamic> data = json.decode(response.body);
    return data["data"]["text"].toString();
  } else {


    return "فشل في التحميل";
  }
  }else{
    return "اختر تفسيرا بالاول";
  }
}

String padNumber(int number) {
  return number.toString().padLeft(3, '0');
}

final List<Map<String, dynamic>> surahs = [
  {"number": 1, "name": "الفاتحة", "ayahs": 7},
  {"number": 2, "name": "البقرة", "ayahs": 286},
  {"number": 3, "name": "آل عمران", "ayahs": 200},
  {"number": 4, "name": "النساء", "ayahs": 176},
  {"number": 5, "name": "المائدة", "ayahs": 120},
  {"number": 6, "name": "الأنعام", "ayahs": 165},
  {"number": 7, "name": "الأعراف", "ayahs": 206},
  {"number": 8, "name": "الأنفال", "ayahs": 75},
  {"number": 9, "name": "التوبة", "ayahs": 129},
  {"number": 10, "name": "يونس", "ayahs": 109},
  {"number": 11, "name": "هود", "ayahs": 123},
  {"number": 12, "name": "يوسف", "ayahs": 111},
  {"number": 13, "name": "الرعد", "ayahs": 43},
  {"number": 14, "name": "إبراهيم", "ayahs": 52},
  {"number": 15, "name": "الحجر", "ayahs": 99},
  {"number": 16, "name": "النحل", "ayahs": 128},
  {"number": 17, "name": "الإسراء", "ayahs": 111},
  {"number": 18, "name": "الكهف", "ayahs": 110},
  {"number": 19, "name": "مريم", "ayahs": 98},
  {"number": 20, "name": "طه", "ayahs": 135},
  {"number": 21, "name": "الأنبياء", "ayahs": 112},
  {"number": 22, "name": "الحج", "ayahs": 78},
  {"number": 23, "name": "المؤمنون", "ayahs": 118},
  {"number": 24, "name": "النور", "ayahs": 64},
  {"number": 25, "name": "الفرقان", "ayahs": 77},
  {"number": 26, "name": "الشعراء", "ayahs": 227},
  {"number": 27, "name": "النمل", "ayahs": 93},
  {"number": 28, "name": "القصص", "ayahs": 88},
  {"number": 29, "name": "العنكبوت", "ayahs": 69},
  {"number": 30, "name": "الروم", "ayahs": 60},
  {"number": 31, "name": "لقمان", "ayahs": 34},
  {"number": 32, "name": "السجدة", "ayahs": 30},
  {"number": 33, "name": "الأحزاب", "ayahs": 73},
  {"number": 34, "name": "سبأ", "ayahs": 54},
  {"number": 35, "name": "فاطر", "ayahs": 45},
  {"number": 36, "name": "يس", "ayahs": 83},
  {"number": 37, "name": "الصافات", "ayahs": 182},
  {"number": 38, "name": "ص", "ayahs": 88},
  {"number": 39, "name": "الزمر", "ayahs": 75},
  {"number": 40, "name": "غافر", "ayahs": 85},
  {"number": 41, "name": "فصلت", "ayahs": 54},
  {"number": 42, "name": "الشورى", "ayahs": 53},
  {"number": 43, "name": "الزخرف", "ayahs": 89},
  {"number": 44, "name": "الدخان", "ayahs": 59},
  {"number": 45, "name": "الجاثية", "ayahs": 37},
  {"number": 46, "name": "الأحقاف", "ayahs": 35},
  {"number": 47, "name": "محمد", "ayahs": 38},
  {"number": 48, "name": "الفتح", "ayahs": 29},
  {"number": 49, "name": "الحجرات", "ayahs": 18},
  {"number": 50, "name": "ق", "ayahs": 45},
  {"number": 51, "name": "الذاريات", "ayahs": 60},
  {"number": 52, "name": "الطور", "ayahs": 49},
  {"number": 53, "name": "النجم", "ayahs": 62},
  {"number": 54, "name": "القمر", "ayahs": 55},
  {"number": 55, "name": "الرحمن", "ayahs": 78},
  {"number": 56, "name": "الواقعة", "ayahs": 96},
  {"number": 57, "name": "الحديد", "ayahs": 29},
  {"number": 58, "name": "المجادلة", "ayahs": 22},
  {"number": 59, "name": "الحشر", "ayahs": 24},
  {"number": 60, "name": "الممتحنة", "ayahs": 13},
  {"number": 61, "name": "الصف", "ayahs": 14},
  {"number": 62, "name": "الجمعة", "ayahs": 11},
  {"number": 63, "name": "المنافقون", "ayahs": 11},
  {"number": 64, "name": "التغابن", "ayahs": 18},
  {"number": 65, "name": "الطلاق", "ayahs": 12},
  {"number": 66, "name": "التحريم", "ayahs": 12},
  {"number": 67, "name": "الملك", "ayahs": 30},
  {"number": 68, "name": "القلم", "ayahs": 52},
  {"number": 69, "name": "الحاقة", "ayahs": 52},
  {"number": 70, "name": "المعارج", "ayahs": 44},
  {"number": 71, "name": "نوح", "ayahs": 28},
  {"number": 72, "name": "الجن", "ayahs": 28},
  {"number": 73, "name": "المزمل", "ayahs": 20},
  {"number": 74, "name": "المدثر", "ayahs": 56},
  {"number": 75, "name": "القيامة", "ayahs": 40},
  {"number": 76, "name": "الإنسان", "ayahs": 31},
  {"number": 77, "name": "المرسلات", "ayahs": 50},
  {"number": 78, "name": "النبأ", "ayahs": 40},
  {"number": 79, "name": "النازعات", "ayahs": 46},
  {"number": 80, "name": "عبس", "ayahs": 42},
  {"number": 81, "name": "التكوير", "ayahs": 29},
  {"number": 82, "name": "الانفطار", "ayahs": 19},
  {"number": 83, "name": "المطففين", "ayahs": 36},
  {"number": 84, "name": "الانشقاق", "ayahs": 25},
  {"number": 85, "name": "البروج", "ayahs": 22},
  {"number": 86, "name": "الطارق", "ayahs": 17},
  {"number": 87, "name": "الأعلى", "ayahs": 19},
  {"number": 88, "name": "الغاشية", "ayahs": 26},
  {"number": 89, "name": "الفجر", "ayahs": 30},
  {"number": 90, "name": "البلد", "ayahs": 20},
  {"number": 91, "name": "الشمس", "ayahs": 15},
  {"number": 92, "name": "الليل", "ayahs": 21},
  {"number": 93, "name": "الضحى", "ayahs": 11},
  {"number": 94, "name": "الشرح", "ayahs": 8},
  {"number": 95, "name": "التين", "ayahs": 8},
  {"number": 96, "name": "العلق", "ayahs": 19},
  {"number": 97, "name": "القدر", "ayahs": 5},
  {"number": 98, "name": "البينة", "ayahs": 8},
  {"number": 99, "name": "الزلزلة", "ayahs": 8},
  {"number": 100, "name": "العاديات", "ayahs": 11},
  {"number": 101, "name": "القارعة", "ayahs": 11},
  {"number": 102, "name": "التكاثر", "ayahs": 8},
  {"number": 103, "name": "العصر", "ayahs": 3},
  {"number": 104, "name": "الهمزة", "ayahs": 9},
  {"number": 105, "name": "الفيل", "ayahs": 5},
  {"number": 106, "name": "قريش", "ayahs": 4},
  {"number": 107, "name": "الماعون", "ayahs": 7},
  {"number": 108, "name": "الكوثر", "ayahs": 3},
  {"number": 109, "name": "الكافرون", "ayahs": 6},
  {"number": 110, "name": "النصر", "ayahs": 3},
  {"number": 111, "name": "المسد", "ayahs": 5},
  {"number": 112, "name": "الإخلاص", "ayahs": 4},
  {"number": 113, "name": "الفلق", "ayahs": 5},
  {"number": 114, "name": "الناس", "ayahs": 6},
];
final List<Map<String, dynamic>> reciters = [
  {
    "identifier": "ar.you",
    "language": "ar",
    "name": "بصوت تم تسجيله",
    "englishName": "You",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.ahmedajamy",
    "language": "ar",
    "name": "أحمد بن علي العجمي",
    "englishName": "Ahmed ibn Ali al-Ajamy",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.aymanswoaid",
    "language": "ar",
    "name": "أيمن سويد",
    "englishName": "Ayman Sowaid",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.abdullahbasfar",
    "language": "ar",
    "name": "عبد الله بصفر",
    "englishName": "Abdullah Basfar",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.abdulbasitmurattal",
    "language": "ar",
    "name": "عبد الباسط عبد الصمد المرتل",
    "englishName": "Abdul Basit",
    "format": "audio",
    "type": "translation"
  },
  {
    "identifier": "ar.abdulsamad",
    "language": "ar",
    "name": "عبدالباسط عبدالصمد",
    "englishName": "Abdul Samad",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.abdurrahmaansudais",
    "language": "ar",
    "name": "عبدالرحمن السديس",
    "englishName": "Abdurrahmaan As-Sudais",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.hudhaify",
    "language": "ar",
    "name": "علي بن عبدالرحمن الحذيفي",
    "englishName": "Hudhaify",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.fares",
    "language": "ar",
    "name": "فارس عباد",
    "englishName": "Fares",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.ghamadi",
    "language": "ar",
    "name": "سعد الغامدي",
    "englishName": "Saad G",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.saoodshuraym",
    "language": "ar",
    "name": "سعود الشريم",
    "englishName": "Saood bin Ibraaheem Ash-Shuraym",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.shaatree",
    "language": "ar",
    "name": "أبو بكر الشاطري",
    "englishName": "Abu Bakr Ash-Shaatree",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.ibrahimakhbar",
    "language": "ar",
    "name": "إبراهيم الأخضر",
    "englishName": "Ibrahim Akhdar",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.husary",
    "language": "ar",
    "name": "محمود خليل الحصري",
    "englishName": "Husary",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.husarymujawwad",
    "language": "ar",
    "name": "محمود خليل الحصري (المجود)",
    "englishName": "Husary (Mujawwad)",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.mahermuaiqly",
    "language": "ar",
    "name": "ماهر المعيقلي",
    "englishName": "Maher Al Muaiqly",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.minshawi",
    "language": "ar",
    "name": "محمد صديق المنشاوي",
    "englishName": "Minshawi",
    "format": "audio",
    "type": "translation"
  },
  {
    "identifier": "ar.minshawimujawwad",
    "language": "ar",
    "name": "محمد صديق المنشاوي (المجود)",
    "englishName": "Minshawy (Mujawwad)",
    "format": "audio",
    "type": "translation"
  },
  {
    "identifier": "ar.muhammadayyoub",
    "language": "ar",
    "name": "محمد أيوب",
    "englishName": "Muhammad Ayyoub",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.muhammadjibreel",
    "language": "ar",
    "name": "محمد جبريل",
    "englishName": "Muhammad Jibreel",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.nasser",
    "language": "ar",
    "name": "ناصر القطامي",
    "englishName": "Nasser",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.parhizgar",
    "language": "ar",
    "name": "شهریار پرهیزگار",
    "englishName": "Parhizgar",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.alafasy",
    "language": "ar",
    "name": "مشاري العفاسي",
    "englishName": "Alafasy",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.hanirifai",
    "language": "ar",
    "name": "هاني الرفاعي",
    "englishName": "Hani Rifai",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.yasser",
    "language": "ar",
    "name": "ياسر الدوسري",
    "englishName": "Yasser",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.alijaber",
    "language": "ar",
    "name": "علي جابر",
    "englishName": "Ali Jaber",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.mahmoudbanna",
    "language": "ar",
    "name": "محمود علي البنا",
    "englishName": "mahmoud_ali_al_banna",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.mahmoudbanna",
    "language": "ar",
    "name": "محمود علي البنا",
    "englishName": "mahmoud_ali_al_banna",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.abdullahmatroud",
    "language": "ar",
    "name": "عبدالله مطرود",
    "englishName": "Abdullah Matroud",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.salahaludair",
    "language": "ar",
    "name": "صلاح البدير",
    "englishName": "Abdullah Matroud",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.muhsinalqasim",
    "language": "ar",
    "name": "عبدالمحسن قاسم",
    "englishName": "Abdullah Matroud",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.ahmedneana",
    "language": "ar",
    "name": "أحمد نعينع ",
    "englishName": "Ahmed_Neana",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.KhaalidAbdullaahalQahtaanee",
    "language": "ar",
    "name": "خالد عبدالله القحطاني",
    "englishName": "KhaalidAbdullaahalQahtaanee",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.warshyassinaljazaery",
    "language": "ar",
    "name": "ياسين الجزائري (برواية ورش)",
    "englishName": "warsh_yassin_al_jazaery",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.warshAbdulBasit",
    "language": "ar",
    "name": "عبداباسط (برواية ورش)",
    "englishName": "warsh_yassin_al_jazaery",
    "format": "audio",
    "type": "versebyverse"
  },
  {
    "identifier": "ar.warshibrahimaldosary",
    "language": "ar",
    "name": "ابراهيم الدوسري (برواية ورش)",
    "englishName": "warshibrahimaldosary",
    "format": "audio",
    "type": "versebyverse"
  },



];
final List<Map<String, dynamic>> tafser = [
  {
    "identifier": "ar.muyassar",
    "language": "ar",
    "name": "تفسير المیسر",
    "englishName": "King Fahad Quran Complex",
    "format": "text",
    "type": "tafsir",
    "direction": "rtl"
  },
  {
    "identifier": "ar.qurtubi",
    "language": "ar",
    "name": "تفسير القرطبي",
    "englishName": "Tafseer Al Qurtubi",
    "format": "text",
    "type": "tafsir",
    "direction": "rtl"
  },
  {
    "identifier": "ar.miqbas",
    "language": "ar",
    "name": "تنوير المقباس من تفسير بن عباس",
    "englishName": "Tafseer Tanwir al-Miqbas",
    "format": "text",
    "type": "tafsir",
    "direction": "rtl"
  },
  {
    "identifier": "ar.waseet",
    "language": "ar",
    "name": "الـتـفـسـيـر الـوسـيـط",
    "englishName": "Tafseer Al-Waseet",
    "format": "text",
    "type": "tafsir",
    "direction": "rtl"
  },
  {
    "identifier": "ar.baghawi",
    "language": "ar",
    "name": "تفسير البغوي",
    "englishName": "Tafseer Al-Baghawi",
    "format": "text",
    "type": "tafsir",
    "direction": "rtl"
  },
  {
    "identifier": "quran-wordbyword",
    "language": "ar",
    "name": "معاني مفردات القرآن",
    "englishName": "Word By Word",
    "format": "text",
    "type": "quran",
    "direction": "rtl"
  },
  {
    "identifier": "ar.jalalayn",
    "language": "ar",
    "name": "تفسير الجلالين",
    "englishName": "Jalal ad-Din al-Mahalli and Jalal ad-Din as-Suyuti",
    "format": "text",
    "type": "tafsir",
    "direction": "rtl"
  },
  {
    "identifier": "en.transliteration",
    "language": "en",
    "name": "(الانجليزية)Transliteration",
    "englishName": "English Transliteration",
    "format": "text",
    "type": "transliteration",
    "direction": "ltr"
  },
  {
    "identifier": "tr.vakfi",
    "language": "tr",
    "name": "(التركية)Diyanet Vakfı",
    "englishName": "Diyanet Vakfi",
    "format": "text",
    "type": "translation",
    "direction": "ltr"
  },
  {
    "identifier": "ru.kuliev",
    "language": "ru",
    "name": "(روسية)Кулиев",
    "englishName": "Elmir Kuliev",
    "format": "text",
    "type": "translation",
    "direction": "ltr"
  },
  {
    "identifier": "fa.ghomshei",
    "language": "fa",
    "name": "(fa)الهی قمشه‌ای",
    "englishName": "(فا)Mahdi Elahi Ghomshei",
    "format": "text",
    "type": "translation",
    "direction": "rtl"
  },
  {
    "identifier": "fr.hamidullah",
    "language": "fr",
    "name": "(فارسية)Hamidullah",
    "englishName": "Muhammad Hamidullah",
    "format": "text",
    "type": "translation",
    "direction": "ltr"
  },
  {
    "identifier": "ku.asan",
    "language": "ku",
    "name": "ته‌فسیری ئاسان(كردية)",
    "englishName": "Burhan Muhammad-Amin",
    "format": "text",
    "type": "translation",
    "direction": "ltr"
  },
  {
    "identifier": "ur.kanzuliman",
    "language": "ur",
    "name": "(اردو)احمد رضا خان",
    "englishName": "Ahmed Raza Khan",
    "format": "text",
    "type": "translation",
    "direction": "rtl"
  },
];
List<String> fontListTsfser = [
  'uth',
  'alilato',
  'amri',
  'arabicui',
  'bolton',
  'cairo',
  'effra',
  'gesstow',
  'madani',
  'madaniquran',
  'meral',
  'zahara',
  "elgreep"
];
List<String> fontList = [
  'uth',
  'amri',
  'madaniquran',
];
List<String> fontListNames = [
  'عثماني',
  'اميري',
  'مصحف المدينة',
];
