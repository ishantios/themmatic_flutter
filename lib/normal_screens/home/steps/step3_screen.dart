import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';

class Step3Screen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step3Screen({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step3Screen> createState() => _Step3ScreenState();
}

class _Step3ScreenState extends State<Step3Screen> {
  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFFEF7FB);
  static const card = Color(0xFFFEF7FB);
  static const chip = Color(0xFFF5E6EF);

  final Map<String, bool> expanded = {
    "Management Team": true,
    "Vendors": true,
    "Wedding Material": true,
    "Support Service": true,
  };

  final Map<String, List<String>> data = {
    "Management Team": [
      "Hospitality Team",
      "Event Coordinator",
      "Security Staff"
    ],
    "Vendors": [
      "Photographer",
      "Caterer",
      "Dj & Entertainment"
    ],
    "Wedding Material": [
      "Varmala & Garland",
      "Manadap Decor",
      "Invitation"
    ],
    "Support Service": [
      "Makeup Artist",
      "Transportation",
      "Iron Man"
    ],
  };

  final Set<String> selectedItems = {
    "Hospitality Team",
    "Event Coordinator",
    "Security Staff",
    "Photographer",
    "Caterer",
    "Dj & Entertainment",
    "Varmala & Garland",
    "Manadap Decor",
    "Invitation",
    "Makeup Artist",
    "Transportation",
    "Iron Man",
  };

  TextStyle txt(double s,
      {FontWeight w = FontWeight.w400}) =>
      GoogleFonts.cormorant(
        fontSize: s,
        fontWeight: w,
        color: const Color(0xff725C64),
      );

  TextStyle txtPrime(double size,
      {FontWeight weight = FontWeight.w400,
        Color color = Colors.black}) {
    return GoogleFonts.cormorant(
      fontSize: size,
      fontWeight: weight,
      color: primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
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
                      style: txt(22, w: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 20),
                ],
              ),
              const SizedBox(height: 10),
              StepIndicator(
                currentStep: 3,
                onStepTapped: (step) {
                  if (step == 2) widget.onBack();
                  if (step == 1) {
                    widget.onBack(); // step3 → step2
                    widget.onBack(); // step2 → step1
                  }
                },
              ),
              /// TITLE


              const SizedBox(height: 20),

              /// COUPLE CARD
              _card(
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage(
                          "assets/images/profile_couple.png"),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text("Ashish & Riya",
                            style: txt(18,
                              w: FontWeight.w600,)),
                        Text(
                            "Wedding , Jaipur 25 , May 2025",
                            style: txt(16, w: FontWeight.w500,)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              /// PROGRESS
              _card(
                Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                        "Wedding Planning – 80% Complete",
                        style: txt(16,
                            w: FontWeight.w600)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius:
                      BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: 0.8,
                        minHeight: 6,
                        backgroundColor:
                        Colors.grey.shade300,
                        valueColor:
                        const AlwaysStoppedAnimation(
                            primary),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// SECTIONS
              ...data.keys.map((title) {
                final isOpen =
                    expanded[title] ?? true;

                return Padding(
                  padding:
                  const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [

                        /// HEADER
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              expanded[title] =
                              !isOpen;
                            });
                          },
                          child: Padding(
                            padding:
                            const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                const Icon(
                                    Icons.groups,
                                    color: primary,
                                    size: 24),
                                const SizedBox(width: 8),
                                Text(title,
                                    style: txt(16,
                                        w: FontWeight.w800)),
                                const Spacer(),
                                Icon(
                                  isOpen
                                      ? Icons
                                      .keyboard_arrow_up
                                      : Icons
                                      .keyboard_arrow_down,
                                  color: primary,
                                )
                              ],
                            ),
                          ),
                        ),

                        /// DIVIDER
                        if (isOpen)
                          Container(
                            height: 1,
                            color: Color(0xff725C64)
                                .withOpacity(0.2),
                          ),

                        /// ITEMS
                        if (isOpen)
                          Padding(
                            padding:
                            const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10),
                            child: Column(
                              children: data[title]!
                                  .map((item) {
                                final selected =
                                selectedItems
                                    .contains(item);

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selected
                                          ? selectedItems
                                          .remove(item)
                                          : selectedItems
                                          .add(item);
                                    });
                                  },
                                  child: Padding(
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                        vertical: 6),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 18,
                                          height: 18,
                                          decoration:
                                          BoxDecoration(
                                            color: selected
                                                ? primary
                                                : Colors
                                                .transparent,
                                            border: Border.all(
                                                color:
                                                primary,
                                                width:
                                                1.5),
                                            borderRadius:
                                            BorderRadius
                                                .circular(
                                                4),
                                          ),
                                          child: selected
                                              ? const Icon(
                                            Icons.check,
                                            size: 12,
                                            color:
                                            Colors.white,
                                          )
                                              : null,
                                        ),
                                        const SizedBox(
                                            width: 10),
                                        Text(item,
                                            style:
                                            txtPrime(14,weight: FontWeight.w500)),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),

              const SizedBox(height: 10),

              GestureDetector(
                onTap: widget.onNext,
                child: Container(
                  height: 55,
                  decoration: BoxDecoration(
                    borderRadius:
                    BorderRadius.circular(14),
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
                  child: Text(
                    "Generate Wedding Plan",
                    style: txt(20,
                        w: FontWeight.w800)
                        .copyWith(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// COMMON CARD
  Widget _card(Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10), // 👈 IMPORTANT
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            offset: const Offset(0, 8),
            blurRadius: 16,
          ),
        ],
      ),
      child: child,
    );
  }
}