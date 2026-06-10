import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/utils/app_textstyle.dart';

import '../../../theme/app_style.dart';

class FilterScreen extends StatefulWidget {
  final VoidCallback onBack;

  /// ✅ ADD THESE (dynamic data)
  final List<String> cities;
  final List<String> cultures;
  final List<String> themes;

  /// ✅ RETURN SELECTED VALUES
  final Function(String city, String culture, String theme) onApplyFilter;

  const FilterScreen({
    super.key,
    required this.onBack,
    required this.cities,
    required this.cultures,
    required this.themes,
    required this.onApplyFilter,
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  String selectedCity = "";
  String selectedCulture = "";
  String selectedTheme = "";

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  void _openSheet(
      String title,
      List<String> items,
      String selected,
      Function(String) onApply,
      ) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _BottomSheetWidget(
        title: title,
        items: items,
        selected: selected,
        onApply: (value) {
          onApply(value);
          Navigator.pop(context); // ✅ CLOSE IMMEDIATELY
        },
      ),
    );
  }

  String _label(String title, String value) {
    return value.isEmpty ? title : value;
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
      body: Column(
        children: [

          /// HEADER
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios,
                        color: dark ? Colors.white : AppStyle.black),
                    onPressed: widget.onBack,
                  ),
                  Text(
                    'Filter',
                    style: AppTextStyles.txt(
                      22,
                      weight: FontWeight.w600,
                      color: dark ? Colors.white : AppStyle.black,
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// FILTER OPTIONS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [

                /// CITY
                _FilterRow(
                  label: _label('City', selectedCity),
                  dark: dark,
                  onTap: () => _openSheet(
                    'Select City',
                    widget.cities, // ✅ FIXED
                    selectedCity,
                        (val) => setState(() => selectedCity = val),
                  ),
                ),

                const SizedBox(height: 10),

                /// CULTURE
                _FilterRow(
                  label: _label('Culture', selectedCulture),
                  dark: dark,
                  onTap: () => _openSheet(
                    'Select Culture',
                    widget.cultures, // ✅ FIXED
                    selectedCulture,
                        (val) => setState(() => selectedCulture = val),
                  ),
                ),

                const SizedBox(height: 10),

                /// THEME
                _FilterRow(
                  label: _label('Theme', selectedTheme),
                  dark: dark,
                  onTap: () => _openSheet(
                    'Select Theme',
                    widget.themes, // ✅ FIXED
                    selectedTheme,
                        (val) => setState(() => selectedTheme = val),
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          /// BUTTONS
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [

                /// CLEAR
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCity = "";       // ✅ FIXED
                        selectedCulture = "";   // ✅ FIXED
                        selectedTheme = "";     // ✅ FIXED
                      });
                    },
                    child: Center(
                      child: Text(
                        'Clear',
                        style: AppTextStyles.txt(
                          16,
                          color: AppStyle.primary,
                        ),
                      ),
                    ),
                  ),
                ),

                /// APPLY
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      widget.onApplyFilter(
                        selectedCity,
                        selectedCulture,
                        selectedTheme,
                      );
                      widget.onBack();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: AppStyle.primaryGradient,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Apply',
                        style: AppTextStyles.txt(16,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 🔲 FILTER ROW
class _FilterRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool dark;

  const _FilterRow({
    required this.label,
    required this.onTap,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1E1E1E) : AppStyle.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: dark
                ? Colors.grey.shade700
                : const Color(0xFFE0E0E0),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.txt(
               16,
                  color:
                  dark ? Colors.white : AppStyle.black,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down,
                color: AppStyle.primary),
          ],
        ),
      ),
    );
  }
}

/// 📦 BOTTOM SHEET
class _BottomSheetWidget extends StatefulWidget {
  final String title;
  final List<String> items;
  final String selected;
  final Function(String) onApply;

  const _BottomSheetWidget({
    required this.title,
    required this.items,
    required this.selected,
    required this.onApply,
  });

  @override
  State<_BottomSheetWidget> createState() => _BottomSheetWidgetState();
}

class _BottomSheetWidgetState extends State<_BottomSheetWidget> {
  List<String> filteredItems = [];
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredItems = widget.items;
  }

  void onSearch(String value) {
    setState(() {
      filteredItems = widget.items
          .where((e) => e.toLowerCase().contains(value.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [

          Text(widget.title, style:  AppTextStyles.txt( 18)),

          const SizedBox(height: 10),

          /// 🔍 SEARCH
          TextField(
            controller: searchController,
            onChanged: onSearch,
            style: AppTextStyles.txt(16,color: Colors.white),
            decoration: InputDecoration(
                contentPadding: EdgeInsets.only(top: 5),
                fillColor: AppStyle.primary,
                hintText: "Search...",
                prefixIcon: Icon(Icons.search,color: Colors.white,),
                hintStyle: AppTextStyles.txt(16, color: Colors.white70),
                border: InputBorder.none,
                errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40),
                    borderSide: BorderSide(color: Colors.transparent)
                ),
                focusedBorder:OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40),
                    borderSide: BorderSide(color: Colors.transparent)
                ),
                focusedErrorBorder:OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40),
                    borderSide: BorderSide(color: Colors.transparent)
                ),
                disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40),
                    borderSide: BorderSide(color: Colors.transparent)
                ),
                isDense: false,
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40),
                    borderSide: BorderSide(color: Colors.transparent)
                )
            ),
          ),

          const SizedBox(height: 10),

          /// 📜 LIST
          Expanded(
            child: ListView.builder(
              itemCount: filteredItems.length,
              itemBuilder: (_, index) {
                final item = filteredItems[index];
                final isSelected = widget.selected == item;

                return ListTile(
                  title: Text(item),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () {
                    widget.onApply(item); // ✅ send value + close handled above
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}