import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/component_model.dart';
import 'package:thematic_events/data/models/wedding_plan_data.dart';
import 'package:thematic_events/data/models/wedding_plan_response.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';
import 'package:thematic_events/theme/app_style.dart';
import 'package:thematic_events/utils/app_textstyle.dart';

class CreateWeddingPlanScreen extends StatefulWidget {
  final Function(WeddingPlanData data) onNext;
  final VoidCallback onBack;
  final ComponentModel? componentModel;
  final WeddingPlanData? initialData;


  const CreateWeddingPlanScreen({
    super.key,
    required this.onNext,
    required this.onBack,
    this.componentModel,
    this.initialData,
  });

  @override
  State<CreateWeddingPlanScreen> createState() =>
      _CreateWeddingPlanScreenState();
}

class _CreateWeddingPlanScreenState
    extends State<CreateWeddingPlanScreen> {

  final brideController = TextEditingController();
  final groomController = TextEditingController();
  final dateController = TextEditingController();
  final cityController = TextEditingController();

  final Set<String> selectedFunctions = {};

  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFFEF7FB);

  File? selectedImage;
  String? networkImage; // ✅ ADD
  final ImagePicker picker = ImagePicker();

  List<String> get functions {
    return widget.componentModel?.data.functions
        .map((e) => e.name)
        .toList() ??
        [];
  }

  List<String> get cities {
    return widget.componentModel?.data.cities
        .map((e) => e.name)
        .toSet() // ✅ remove duplicates
        .toList() ??
        [];
  }

  @override
  void initState() {
    super.initState();

    final data = widget.initialData;

    if (data != null) {
      brideController.text = data.brideName ?? '';
      groomController.text = data.groomName ?? '';
      cityController.text = data.city ?? '';
      dateController.text = data.date ?? '';

      selectedFunctions.addAll(data.functions);

      /// ✅ FIX IMAGE
      networkImage = data.imageUrl;
      selectedImage = data.image;
    }
  }

  bool isSubmitting = false;


  @override
  void dispose() {
    brideController.dispose();
    groomController.dispose();
    dateController.dispose();
    cityController.dispose();
    super.dispose();
  }



  Future<void> _pickDate() async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: tomorrow,
      firstDate: tomorrow, // ✅ disables today & past dates
      lastDate: DateTime(2100),

      /// 🎨 THEME
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppStyle.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppStyle.primary,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dateController.text =
        "${picked.day}-${picked.month}-${picked.year}";
      });
    }
  }


  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        selectedImage = File(pickedFile.path);
      });
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text("Camera"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void openCityBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SearchableSelectionSheet(
        title: "Select City",
        items: cities,
        selected: cityController.text,
        onSelect: (value) {
          setState(() {
            cityController.text = value; // ✅ update UI
          });
          Navigator.pop(context); // ✅ close instantly
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: bg,
     // backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔝 HEADER
              Row(
                children: [
                  GestureDetector(
                    onTap: widget.onBack,
                    child: const Icon(Icons.arrow_back,
                      color: primary, size: 30,),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Create Your Wedding Plan",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.txt(22, weight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 20),
                ],
              ),
              const SizedBox(height: 10),
              StepIndicator(
                currentStep: 1,
                onStepTapped: (step) {
                  // nothing happens (can't go back)
                },
              ),
              const SizedBox(height: 20),
          GestureDetector(
            onTap: _showImagePicker,
            child: Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white, width: 5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  children: [

                    /// ✅ IMAGE PRIORITY: FILE > NETWORK > EMPTY
                    if (selectedImage != null)
                      Image.file(
                        selectedImage!,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      )
                    else if (networkImage != null)
                      CachedNetworkImage(
                        imageUrl: networkImage!,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,

                        /// 🔄 LOADER
                        placeholder: (context, url) => Container(
                          color: const Color(0xffFFEEF4),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),

                        /// ❌ ERROR
                        errorWidget: (context, url, error) => const Icon(Icons.broken_image),
                      )
                    else
                      Container(
                        color: const Color(0xffFFEEF4),
                      ),

                    /// ✅ PLACEHOLDER TEXT
                    if (selectedImage == null && networkImage == null)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 32,
                              width: 32,
                              decoration: const BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage("assets/images/Camera_icon.png"),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "+ Add Couple Photo",
                              style: AppTextStyles.txt(
                                18,
                                weight: FontWeight.w500,
                                color: const Color(0xff725C64),
                              ),
                            )
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

              const SizedBox(height: 18),
              /// 👰 🤵 NAMES
              Row(
                children: [
                  Expanded(
                    child: _inputBox(
                        controller: brideController,
                        hint: "Bride Name"),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _inputBox(
                        controller: groomController,
                        hint: "Groom Name"),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              /// 📅 DATE
              _inputBox(
                controller: dateController,
                hint: "Wedding Date",
                icon: Icons.calendar_today,
                readOnly: true,
                onTap: _pickDate,
              ),

              const SizedBox(height: 14),

              /// 📍 CITY
              _inputBox(
                controller: cityController,
                hint: "City / Destination",
                readOnly: true, // ✅ important
                onTap: openCityBottomSheet, // ✅ open dropdown
                icon: Icons.keyboard_arrow_down, // optional UI
              ),

              const SizedBox(height: 20),


              /// 🎯 TITLE
              Text("Select Function",
                  style: AppTextStyles.txt(24, weight: FontWeight.w800,color: Color(0xff725C64))),

              const SizedBox(height: 14),

              /// 🎯 CHIPS
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: functions.map((f) {
                  final isSelected =
                  selectedFunctions.contains(f);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        isSelected
                            ? selectedFunctions.remove(f)
                            : selectedFunctions.add(f);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: primary.withOpacity(0.5),
                        ),
                      ),
                      child: Text(
                        f,
                        style: AppTextStyles.txt(16,
                            weight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : Color(0xff725C64)),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),

              /// 🚀 BUTTON
              GestureDetector(
                onTap: _validateAndProceed,
                child: Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFF76482),
                        Color(0xFFFC8AA0),
                        Color(0xFFFC8AA0),
                        Color(0xFFF76482),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text("Generate Plan",
                      style: AppTextStyles.txt(20,
                          weight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _validateAndProceed() async {
    if (selectedImage == null && networkImage == null) {
      _showSnack("Please select a couple photo");
      return;
    }

    if (brideController.text.trim().isEmpty) {
      _showSnack("Please enter bride name");
      return;
    }

    if (groomController.text.trim().isEmpty) {
      _showSnack("Please enter groom name");
      return;
    }

    if (dateController.text.trim().isEmpty) {
      _showSnack("Please select wedding date");
      return;
    }

    if (cityController.text.trim().isEmpty) {
      _showSnack("Please enter city / destination");
      return;
    }

    if (selectedFunctions.isEmpty) {
      _showSnack("Please select at least one function");
      return;
    }

    /// ✅ ALL GOOD → PROCEED
    final data = WeddingPlanData(
      planId: widget.initialData?.planId,
      imageUrl: networkImage,
      image: selectedImage,
      brideName: brideController.text.trim(),
      groomName: groomController.text.trim(),
      date: dateController.text.trim(),
      city: cityController.text.trim(),
      functions: selectedFunctions.toList(),

      functionPlans: widget.initialData?.functionPlans ?? [],
      managementTeam: widget.initialData?.managementTeam ?? [],
      vendors: widget.initialData?.vendors ?? [],
      weddingMaterial: widget.initialData?.weddingMaterial ?? [],
      supportService: widget.initialData?.supportService ?? [],
      pdfUrl: widget.initialData?.pdfUrl,
    );

    if (isSubmitting) return;

    setState(() => isSubmitting = true);
    try {
      final res = await AuthApi().planStep1(data);

      print("✅ RAW RES => $res"); // debug

      if (res['status'] == true) {
        final planId = res['data']?['id']; // ✅ SAFE

        /*widget.onNext(
          WeddingPlanData(
            image: selectedImage,
            brideName: brideController.text.trim(),
            groomName: groomController.text.trim(),
            date: dateController.text.trim(),
            city: cityController.text.trim(),
            functions: selectedFunctions.toList(),
            planId: planId,
          ),
        );*/
        widget.onNext(
          data.copyWith(
            planId: planId, // keep same id if edit
          ),
        );
      } else {
        _showSnack(res['message']);
      }
    } catch (e) {
      print("❌ ERROR => $e"); // 🔥 VERY IMPORTANT
      _showSnack("Step 1 failed");
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// 🔥 FINAL TEXTFIELD (FIXED HEIGHT + COLOR + ALIGNMENT)
  Widget _inputBox({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xffE4C8D6)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              cursorColor: primary,
              style: AppTextStyles.txt(18, color: Color(0xff725C64)),
              readOnly: readOnly,
              onTap: onTap,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.txt(18, color: Color(0xff725C64)),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (icon != null)
            Icon(icon, color: primary, size: 18),
        ],
      ),
    );
  }
}


class _SearchableSelectionSheet extends StatefulWidget {
  final String title;
  final List<String> items;
  final String selected;
  final Function(String) onSelect;

  const _SearchableSelectionSheet({
    required this.title,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<_SearchableSelectionSheet> createState() =>
      _SearchableSelectionSheetState();
}

class _SearchableSelectionSheetState
    extends State<_SearchableSelectionSheet> {
  List<String> filtered = [];
  final TextEditingController search = TextEditingController();

  @override
  void initState() {
    super.initState();
    filtered = widget.items;
  }

  void onSearch(String value) {
    setState(() {
      filtered = widget.items
          .where((e) =>
          e.toLowerCase().contains(value.toLowerCase()))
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

          /// TITLE
          Text(widget.title,
              style: AppTextStyles.txt(18,
                  weight: FontWeight.w800,
                  color: Colors.black)),

          const SizedBox(height: 10),

          /// 🔍 SEARCH
          TextField(
            controller: search,
            onChanged: onSearch,
            style: GoogleFonts.cormorant(color: Colors.white),
            decoration: InputDecoration(
                contentPadding: EdgeInsets.only(top: 5),
                fillColor: AppStyle.primary,
                hintText: "Search...",
                prefixIcon: Icon(Icons.search,color: Colors.white,),
                hintStyle: GoogleFonts.cormorant(color: Colors.white70),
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

          /// LIST
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text("No results"))
                : ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final item = filtered[i];
                final isSelected =
                    widget.selected == item;

                return ListTile(
                  title: Text(item),
                  trailing: isSelected
                      ? const Icon(Icons.check,
                      color: Colors.green)
                      : null,
                  onTap: () {
                    widget.onSelect(item); // ✅ select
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