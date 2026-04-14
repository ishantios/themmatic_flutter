import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/appcolors.dart';
import '../../../../core/constant/styles.dart';

class DobPickerScreen extends StatefulWidget {
  final DateTime? initialDate; // ✅ accept existing date

  const DobPickerScreen({super.key, this.initialDate});

  @override
  State<DobPickerScreen> createState() => _DobPickerScreenState();
}

class _DobPickerScreenState extends State<DobPickerScreen> {
  late int selectedMonth;
  late int selectedDay;
  late int selectedYear;

  final List<String> months = [
    'Jan', 'Feb', 'March', 'April', 'May', 'June',
    'July', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  List<int> get years => List.generate(2026 - 1950 + 1, (i) => 1950 + i);

  List<int> get days {
    return List.generate(
      DateUtils.getDaysInMonth(selectedYear, selectedMonth),
          (i) => i + 1,
    );
  }

  @override
  void initState() {
    super.initState();
    // ✅ Use passed date if available, else default
    final date = widget.initialDate;
    selectedMonth = date?.month ?? 1;
    selectedDay   = date?.day   ?? 1;
    selectedYear  = date?.year  ?? 2008;
  }

  int getAge() {
    final today = DateTime.now();
    int age = today.year - selectedYear;
    if (today.month < selectedMonth ||
        (today.month == selectedMonth && today.day < selectedDay)) {
      age--;
    }
    return age;
  }

  TextStyle itemStyle(bool isSelected) {
    return PopSemiBol.copyWith(
      fontSize: isSelected ? 22.sp : 18.sp,
      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      color: isSelected ? Colors.black : Colors.grey.shade400,
    );
  }

  Widget buildPicker({
    required int itemCount,
    required int selectedIndex,
    required Function(int) onChanged,
    required Widget Function(int, bool) builder,
  }) {
    return CupertinoPicker(
      itemExtent: 40.h,
      diameterRatio: 10,
      squeeze: 1.2,
      selectionOverlay: const CupertinoPickerDefaultSelectionOverlay(
        background: Colors.transparent,
      ),
      onSelectedItemChanged: onChanged,
      scrollController:
      FixedExtentScrollController(initialItem: selectedIndex),
      children: List.generate(
        itemCount,
            (i) => Center(child: builder(i, i == selectedIndex)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.colorWhite,

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10.h),

              /// Back Button
              GestureDetector(
                onTap: () => Get.back(),
                child: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.black,
                  size: 28.sp,
                ),
              ),

              SizedBox(height: 10.h),

              /// Title
              Text(
                "Select your Date of Birth",
                style: PopSemiBol.copyWith(
                  fontSize: 26.sp,
                  color: Colors.black,
                ),
              ),

              SizedBox(height: 90.h),

              /// Picker
              SizedBox(
                height: 200.h,
                child: Row(
                  children: [
                    /// Month
                    Expanded(
                      child: buildPicker(
                        itemCount: months.length,
                        selectedIndex: selectedMonth - 1,
                        onChanged: (i) {
                          setState(() => selectedMonth = i + 1);
                        },
                        builder: (i, isSelected) =>
                            Text(months[i], style: itemStyle(isSelected)),
                      ),
                    ),

                    /// Day
                    Expanded(
                      child: buildPicker(
                        itemCount: days.length,
                        selectedIndex: selectedDay - 1,
                        onChanged: (i) {
                          setState(() => selectedDay = days[i]);
                        },
                        builder: (i, isSelected) =>
                            Text("${days[i]}", style: itemStyle(isSelected)),
                      ),
                    ),

                    /// Year
                    Expanded(
                      child: buildPicker(
                        itemCount: years.length,
                        selectedIndex: years.indexOf(selectedYear),
                        onChanged: (i) {
                          setState(() => selectedYear = years[i]);
                        },
                        builder: (i, isSelected) =>
                            Text("${years[i]}", style: itemStyle(isSelected)),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30.h),

              /// Age
              Center(
                child: Text(
                  "Age ${getAge()}",
                  style: PopSemiBol.copyWith(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),

      /// Bottom Button
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 25.h),
          child: SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: () {
                final date = DateTime(selectedYear, selectedMonth, selectedDay);
                Get.back(result: date);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0XFFE07A5F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                "Update",
                style: PopMediu.copyWith(
                  color: Colors.white,
                  fontSize: 18.sp,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}