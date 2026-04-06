import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';

class CreateWeddingPlanScreen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const CreateWeddingPlanScreen({
    super.key,
    required this.onNext,
    required this.onBack,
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

  final List<String> functions = [
    "Haldi",
    "Mehandi",
    "Sangeet",
    "Cocktail",
    "Reception",
    "Ganesh Poojan"
  ];

  final Set<String> selectedFunctions = {};

  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFFEF7FB);

  @override
  void dispose() {
    brideController.dispose();
    groomController.dispose();
    dateController.dispose();
    cityController.dispose();
    super.dispose();
  }

  TextStyle txt(double size,
      {FontWeight weight = FontWeight.w400,
        Color color = Colors.black}) {
    return GoogleFonts.cormorant(
      fontSize: size,
      fontWeight: weight,
      color: color,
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
                      style: txt(22, weight: FontWeight.w600),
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

              /// 📸 IMAGE BOX
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white, width: 5),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xffFFEEF4),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white, width: 5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 32,width: 32,
                        decoration: BoxDecoration(
                          image: DecorationImage(image: AssetImage("assets/images/Camera_icon.png")),
                        ),
                      ),

                      const SizedBox(height: 6),
                      Text("+ Add Couple Photo",
                          style: txt(18, weight: FontWeight.w500,color: Color(0xff725C64)))
                    ],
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
              ),

              const SizedBox(height: 14),

              /// 📍 CITY
              _inputBox(
                controller: cityController,
                hint: "City / Destination",
              ),

              const SizedBox(height: 20),
              //
              // Divider(color: Colors.grey.withOpacity(0.3)),

              //const SizedBox(height: 10),

              /// 🎯 TITLE
              Text("Select Function",
                  style: txt(24, weight: FontWeight.w800,color: Color(0xff725C64))),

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
                        style: txt(16,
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
                onTap: widget.onNext,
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
                      style: txt(20,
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

  /// 🔥 FINAL TEXTFIELD (FIXED HEIGHT + COLOR + ALIGNMENT)
  Widget _inputBox({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
  }) {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white, // ✅ FINAL BG
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Color(0xffE4C8D6),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              cursorColor: primary,
              style: txt(18, color: Color(0xff725C64)),

              decoration: InputDecoration(
                hintText: hint,
                hintStyle: txt(18, color: Color(0xff725C64)),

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


// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// class CreateWeddingPlanScreen extends StatefulWidget {
//   final VoidCallback onNext;
//   final VoidCallback onBack;
//
//   const CreateWeddingPlanScreen({
//     super.key,
//     required this.onNext,
//     required this.onBack,
//   });
//
//   @override
//   State<CreateWeddingPlanScreen> createState() =>
//       _CreateWeddingPlanScreenState();
// }
//
// class _CreateWeddingPlanScreenState
//     extends State<CreateWeddingPlanScreen> {
//
//   final brideController = TextEditingController();
//   final groomController = TextEditingController();
//   final dateController = TextEditingController();
//   final cityController = TextEditingController();
//
//   final List<String> functions = [
//     "Haldi",
//     "Mehandi",
//     "Sangeet",
//     "Cocktail",
//     "Reception",
//     "Ganesh Poojan"
//   ];
//
//   final Set<String> selectedFunctions = {};
//
//   static const primary = Color(0xFFE85C73);
//   static const bg = Color(0xFFF6F0F1);
//
//   @override
//   void dispose() {
//     brideController.dispose();
//     groomController.dispose();
//     dateController.dispose();
//     cityController.dispose();
//     super.dispose();
//   }
//
//   TextStyle txt(double size,
//       {FontWeight weight = FontWeight.w400,
//         Color color = Colors.black}) {
//     return GoogleFonts.cormorant(
//       fontSize: size,
//       fontWeight: weight,
//       color: color,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: bg,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding:
//           const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//
//               /// 🔝 HEADER
//               Row(
//                 children: [
//                   GestureDetector(
//                     onTap: widget.onBack,
//                     child: const Icon(Icons.arrow_back_ios_new,
//                         color: primary, size: 20),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Text(
//                       "Create Your Wedding Plan",
//                       textAlign: TextAlign.center,
//                       style: txt(22, weight: FontWeight.w600),
//                     ),
//                   ),
//                   const SizedBox(width: 20),
//                 ],
//               ),
//
//               const SizedBox(height: 20),
//
//               /// 📸 IMAGE BOX
//               Container(
//                 height: 160,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEAD9DC),
//                   borderRadius: BorderRadius.circular(18),
//                   border: Border.all(color: Colors.white, width: 5),
//                 ),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(Icons.camera_alt_outlined,
//                         color: primary, size: 30),
//                     const SizedBox(height: 6),
//                     Text("+ Add Couple Photo",
//                         style: txt(16, weight: FontWeight.w500))
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 18),
//
//               /// 👰 🤵 NAMES
//               Row(
//                 children: [
//                   Expanded(
//                     child: _inputBox(
//                         controller: brideController,
//                         hint: "Bride Name"),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: _inputBox(
//                         controller: groomController,
//                         hint: "Groom Name"),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 14),
//
//               /// 📅 DATE
//               _inputBox(
//                 controller: dateController,
//                 hint: "Wedding Date",
//                 icon: Icons.calendar_today,
//               ),
//
//               const SizedBox(height: 14),
//
//               /// 📍 CITY
//               _inputBox(
//                 controller: cityController,
//                 hint: "City / Destination",
//               ),
//
//               const SizedBox(height: 20),
//
//               Divider(color: Colors.grey.withOpacity(0.3)),
//
//               const SizedBox(height: 10),
//
//               /// 🎯 TITLE
//               Text("Select Function",
//                   style: txt(20, weight: FontWeight.w600)),
//
//               const SizedBox(height: 14),
//
//               /// 🎯 CHIPS
//               Wrap(
//                 spacing: 10,
//                 runSpacing: 10,
//                 children: functions.map((f) {
//                   final isSelected =
//                   selectedFunctions.contains(f);
//
//                   return GestureDetector(
//                     onTap: () {
//                       setState(() {
//                         isSelected
//                             ? selectedFunctions.remove(f)
//                             : selectedFunctions.add(f);
//                       });
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 18, vertical: 8),
//                       decoration: BoxDecoration(
//                         color: isSelected
//                             ? primary
//                             : Colors.transparent,
//                         borderRadius: BorderRadius.circular(30),
//                         border: Border.all(
//                           color: primary.withOpacity(0.5),
//                         ),
//                       ),
//                       child: Text(
//                         f,
//                         style: txt(14,
//                             weight: FontWeight.w500,
//                             color: isSelected
//                                 ? Colors.white
//                                 : Colors.black87),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//
//               const SizedBox(height: 30),
//
//               /// 🚀 BUTTON
//               GestureDetector(
//                 onTap: widget.onNext,
//                 child: Container(
//                   height: 55,
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(14),
//                     gradient: const LinearGradient(
//                       colors: [
//                         Color(0xFFE85C73),
//                         Color(0xFFF07C8E),
//                       ],
//                     ),
//                   ),
//                   alignment: Alignment.center,
//                   child: Text("Generate Plan",
//                       style: txt(18,
//                           weight: FontWeight.w600,
//                           color: Colors.white)),
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// 🔥 FINAL TEXTFIELD (FIXED HEIGHT + COLOR + ALIGNMENT)
//   Widget _inputBox({
//     required TextEditingController controller,
//     required String hint,
//     IconData? icon,
//   }) {
//     return Container(
//       height: 52,
//       padding: const EdgeInsets.symmetric(horizontal: 14),
//       alignment: Alignment.center,
//       decoration: BoxDecoration(
//         color: const Color(0xFFFCF4F0), // ✅ FINAL BG
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: primary.withOpacity(0.3),
//         ),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: controller,
//               cursorColor: primary,
//               style: txt(16),
//
//               decoration: InputDecoration(
//                 hintText: hint,
//                 hintStyle: txt(16, color: Colors.black45),
//
//                 border: InputBorder.none,
//                 enabledBorder: InputBorder.none,
//                 focusedBorder: InputBorder.none,
//
//                 isDense: true,
//                 contentPadding: EdgeInsets.zero,
//               ),
//             ),
//           ),
//
//           if (icon != null)
//             Icon(icon, color: primary, size: 18),
//         ],
//       ),
//     );
//   }
// }