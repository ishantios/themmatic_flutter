import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/discover_controller.dart';

class DiscoverFilterSheet extends StatefulWidget {
  const DiscoverFilterSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DiscoverFilterSheet(),
    );
  }

  @override
  State<DiscoverFilterSheet> createState() => _DiscoverFilterSheetState();
}

class _DiscoverFilterSheetState extends State<DiscoverFilterSheet> {
  late DiscoverController _controller;

  // Local state — pre-filled from controller
  late RangeValues _ageRange;
  late String _selectedGender;
  late String _selectedVibe;
  late String _selectedHabit;
  late String _selectedLanguage;

  final List<String> _genders   = ['All', 'Male', 'Female', 'Other'];
  final List<String> _vibes     = ['', 'Chill', 'Adventurous', 'Romantic', 'Funny', 'Serious', 'Calm', 'Party', 'Deep Talks'];
  final List<String> _habits    = ['None', 'Smoking', 'Drinking', 'Fitness', 'Reading'];
  final List<String> _languages = ['', 'English', 'Hindi', 'Spanish', 'French', 'German', 'Japanese', 'Korean'];

  @override
  void initState() {
    super.initState();
    _controller = Get.find<DiscoverController>();

    // Pre-fill from controller current filter state
    _ageRange = RangeValues(
      _controller.filterMinAge.value.toDouble(),
      _controller.filterMaxAge.value.toDouble(),
    );
    _selectedGender   = _controller.filterGender.value;
    _selectedVibe     = _controller.filterVibe.value;
    _selectedHabit    = _controller.filterHabit.value;
    _selectedLanguage = _controller.filterLanguage.value;

    // Ensure selected values exist in lists (fallback to default)
    if (!_genders.contains(_selectedGender))   _selectedGender   = 'All';
    if (!_vibes.contains(_selectedVibe))        _selectedVibe     = '';
    if (!_habits.contains(_selectedHabit))      _selectedHabit    = 'None';
    if (!_languages.contains(_selectedLanguage)) _selectedLanguage = '';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 30.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Handle ─────────────────────────────────────────────
            Center(
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),

            // ── Header ─────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Filter",
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                GestureDetector(
                  onTap: _resetFilters,
                  child: Text(
                    "Reset",
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0XFF2F5D62),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 20.h),

            // ── Age Range ──────────────────────────────────────────
            _sectionLabel("Age Range"),
            SizedBox(height: 4.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("${_ageRange.start.round()} yrs",
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600)),
                Text("${_ageRange.end.round()} yrs",
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600)),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0XFF2F5D62),
                inactiveTrackColor: Colors.grey.shade200,
                thumbColor: const Color(0XFF2F5D62),
                overlayColor: const Color(0XFF2F5D62).withOpacity(0.15),
                rangeThumbShape:
                const RoundRangeSliderThumbShape(enabledThumbRadius: 8),
              ),
              child: RangeSlider(
                values: _ageRange,
                min: 18,
                max: 60,
                divisions: 42,
                onChanged: (v) => setState(() => _ageRange = v),
              ),
            ),

            SizedBox(height: 16.h),

            // ── Gender ─────────────────────────────────────────────
            _sectionLabel("Gender"),
            SizedBox(height: 10.h),
            _chipRow(
              items: _genders,
              selected: _selectedGender,
              onSelect: (v) => setState(() => _selectedGender = v),
            ),

            SizedBox(height: 16.h),

            // ── Vibe ───────────────────────────────────────────────
            _sectionLabel("Vibe"),
            SizedBox(height: 10.h),
            _chipRow(
              items: _vibes,
              displayItems: ['Any', 'Chill', 'Adventurous', 'Romantic', 'Funny', 'Serious', 'Calm', 'Party', 'Deep Talks'],
              selected: _selectedVibe,
              onSelect: (v) => setState(() => _selectedVibe = v == 'Any' ? '' : v),
            ),

            SizedBox(height: 16.h),

            // ── Habit ──────────────────────────────────────────────
            _sectionLabel("Habit"),
            SizedBox(height: 10.h),
            _chipRow(
              items: _habits,
              selected: _selectedHabit,
              onSelect: (v) => setState(() => _selectedHabit = v),
            ),

            SizedBox(height: 16.h),

            // ── Language ───────────────────────────────────────────
            _sectionLabel("Language"),
            SizedBox(height: 10.h),
            _chipRow(
              items: _languages,
              displayItems: ['Any', 'English', 'Hindi', 'Spanish', 'French', 'German', 'Japanese', 'Korean'],
              selected: _selectedLanguage,
              onSelect: (v) => setState(() => _selectedLanguage = v == 'Any' ? '' : v),
            ),

            SizedBox(height: 28.h),

            // ── Apply Button ───────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0XFF2F5D62),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                onPressed: _applyFilters,
                child: Text(
                  "Apply Filters",
                  style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
          fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.black),
    );
  }

  Widget _chipRow({
    required List<String> items,
    List<String>? displayItems,
    required String selected,
    required ValueChanged<String> onSelect,
  }) {
    final display = displayItems ?? items;
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: List.generate(items.length, (i) {
        final item    = items[i];
        final label   = display[i];
        final isSelected = item == selected;
        return GestureDetector(
          onTap: () => onSelect(label == 'Any' ? '' : item),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0XFF2F5D62) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(
                color: isSelected ? const Color(0XFF2F5D62) : Colors.grey.shade300,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ),
        );
      }),
    );
  }

  void _resetFilters() {
    _controller.resetFilters();
    setState(() {
      _ageRange         = RangeValues(
        _controller.filterMinAge.value.toDouble(),
        _controller.filterMaxAge.value.toDouble(),
      );
      _selectedGender   = _controller.filterGender.value;
      _selectedVibe     = _controller.filterVibe.value;
      _selectedHabit    = _controller.filterHabit.value;
      _selectedLanguage = _controller.filterLanguage.value;
    });
    Navigator.pop(context);
  }

  void _applyFilters() {
    _controller.applyFilters(
      gender:   _selectedGender,
      habit:    _selectedHabit,
      vibe:     _selectedVibe,
      language: _selectedLanguage,
      minAge:   _ageRange.start.round(),
      maxAge:   _ageRange.end.round(),
    );
    Navigator.pop(context);
  }
}