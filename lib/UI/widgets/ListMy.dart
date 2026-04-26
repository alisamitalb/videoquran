import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:videoquran/service/AppState.dart';
class ListMy extends StatefulWidget {
  const ListMy({super.key, required this.getlist, required this.appState});
  final List<Map<String, dynamic>> getlist;
  final AppState appState;

  @override
  State<ListMy> createState() => _ListMyState();
}

class _ListMyState extends State<ListMy> {
  final TextEditingController _searchController = TextEditingController();
  late List<Map<String, dynamic>> surahs;
  late List<Map<String, dynamic>> filteredSurahs;

  @override
  void initState() {
    super.initState();
    surahs = widget.getlist;
    filteredSurahs = surahs;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterSurahs(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredSurahs = surahs;
      } else {
        filteredSurahs = surahs.where((surah) {
          final name = surah['name'].toString().toLowerCase();
          final number = surah['number'].toString();
          final ayahs = surah['ayahs'].toString();
          return name.contains(query.toLowerCase()) || number.contains(query) || ayahs.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: appState.blurUIS, sigmaY: appState.blurUIS),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            constraints: const BoxConstraints(maxHeight: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // العنوان
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'بحث في السور',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // حقل البحث
                TextField(
                  controller: _searchController,
                  onChanged: _filterSurahs,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.07),
                    labelText: 'ابحث باسم السورة أو رقمها أو عدد آياتها',
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.search, color: Colors.white),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.4)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // القائمة
                Expanded(
                  child: ListView.separated(
                    itemCount: filteredSurahs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final surah = filteredSurahs[index];
                      final bool isSelected = surah["number"] == appState.selectSurah;

                      return ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        tileColor: isSelected
                            ? Colors.white.withOpacity(0.25)
                            : Colors.white.withOpacity(0.06),
                        title: Text(
                          "${surah["number"]}. ${surah["name"]}",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(
                          "عدد الآيات: ${surah["ayahs"]}",
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        onTap: () {
                          appState.selectSurah_click(surah["number"]);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
