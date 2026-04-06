import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_style.dart';


class FilterScreen extends StatefulWidget {
  final VoidCallback onBack;

  const FilterScreen({super.key, required this.onBack});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {

  final List<String> _cities = [
    'Delhi NCR','Mumbai','Goa','Jaipur','Bangalore',
    'Udaipur','Hyderabad','Chandigarh','Bhopal'
  ];

  final List<String> _cultures = [
    'Punjabi','Gujarati','Marwari','Muslim','Tamil'
  ];

  final List<String> _themes = [
    'Destination','Luxury','Minimal','Budget','Modern'
  ];

  final Set<String> _selectedCities = {};
  final Set<String> _selectedCultures = {};
  final Set<String> _selectedThemes = {};

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  void _openSheet(String title, List<String> items, Set<String> selected) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BottomSheetWidget(
        title: title,
        items: items,
        selected: selected,
        onApply: (value) {
          setState(() {
            selected
              ..clear()
              ..addAll(value);
          });
        },
      ),
    );
  }

  String _label(String title, Set<String> data) {
    if (data.isEmpty) return title;
    if (data.length == 1) return data.first;
    return '${data.first} +${data.length - 1}';
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
      body: Column(
        children: [

          /// 🔝 HEADER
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
                    style: GoogleFonts.cormorant(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: dark ? Colors.white : AppStyle.black,
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// 🔲 FILTER OPTIONS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _FilterRow(
                  label: _label('City', _selectedCities),
                  dark: dark,
                  onTap: () => _openSheet(
                      'Select City', _cities, _selectedCities),
                ),
                const SizedBox(height: 10),
                _FilterRow(
                  label: _label('Culture', _selectedCultures),
                  dark: dark,
                  onTap: () => _openSheet(
                      'Select Culture', _cultures, _selectedCultures),
                ),
                const SizedBox(height: 10),
                _FilterRow(
                  label: _label('Theme', _selectedThemes),
                  dark: dark,
                  onTap: () => _openSheet(
                      'Select Theme', _themes, _selectedThemes),
                ),
              ],
            ),
          ),

          const Spacer(),

          /// 🔘 BOTTOM BUTTONS
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF1E1E1E) : AppStyle.white,
              border: Border(
                top: BorderSide(
                  color: dark
                      ? Colors.grey.shade700
                      : const Color(0xFFE0E0E0),
                ),
              ),
            ),
            child: Row(
              children: [

                /// CLEAR
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCities.clear();
                        _selectedCultures.clear();
                        _selectedThemes.clear();
                      });
                    },
                    child: Center(
                      child: Text(
                        'Clear',
                        style: GoogleFonts.cormorant(
                          fontSize: 16,
                          color: AppStyle.primary,
                        ),
                      ),
                    ),
                  ),
                ),

                /// APPLY
                Expanded(
                  child: GestureDetector(
                    onTap: widget.onBack,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: AppStyle.primaryGradient,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Apply',
                        style: GoogleFonts.cormorant(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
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
                style: GoogleFonts.cormorant(
                  fontSize: 16,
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
  final Set<String> selected;
  final ValueChanged<Set<String>> onApply;

  const _BottomSheetWidget({
    required this.title,
    required this.items,
    required this.selected,
    required this.onApply,
  });

  @override
  State<_BottomSheetWidget> createState() =>
      _BottomSheetWidgetState();
}

class _BottomSheetWidgetState extends State<_BottomSheetWidget> {
  late Set<String> tempSelected;
  final TextEditingController search = TextEditingController();

  @override
  void initState() {
    super.initState();
    tempSelected = Set.from(widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E1E1E)
            : AppStyle.white,
        borderRadius:
        const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          /// TITLE
          Text(widget.title,
              style: GoogleFonts.cormorant(
                  fontSize: 18, fontWeight: FontWeight.w600)),

          const SizedBox(height: 10),

          /// LIST
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: widget.items.map((item) {
                final selected = tempSelected.contains(item);
                return ListTile(
                  title: Text(item,
                      style: GoogleFonts.cormorant()),
                  trailing: selected
                      ? const Icon(Icons.check,
                      color: Colors.green)
                      : null,
                  onTap: () {
                    setState(() {
                      selected
                          ? tempSelected.remove(item)
                          : tempSelected.add(item);
                    });
                  },
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 10),

          /// APPLY
          GestureDetector(
            onTap: () {
              widget.onApply(tempSelected);
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: AppStyle.primaryGradient,
              ),
              alignment: Alignment.center,
              child: Text('Apply',
                  style: GoogleFonts.cormorant(
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}