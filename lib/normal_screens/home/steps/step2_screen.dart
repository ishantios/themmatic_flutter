import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';

class Step2Screen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step2Screen({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step2Screen> createState() => _Step2ScreenState();
}

class _Step2ScreenState extends State<Step2Screen> {
  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFFEF7FB);
  static const card = Color(0xFFFEF7FB);
  static const chip = Color(0xFFF5E6EF);

  String selectedTime = "Evening";
  int guest = 250;
  String selectedTheme = "Bollywood";

  final themes = ["Royal", "Bollywood", "Floral", "LED Stage"];

  final Map<String, bool> entertainment = {
    "Anchor": true,
    "Choreographer": true,
    "Singer": false,
    "Dj": false,
  };

  final Map<String, bool> activities = {
    "Couple Entry Performance": true,
    "Family Dance": false,
    "Games": false,
  };

  final List<String> functions = [
    "Haldi",
    "Mehandi",
    "Sangeet",
    "Cocktail",
    "Reception",
    "Ganesh Poojan"
  ];

  final Set<String> selectedFunctions = {};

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
                currentStep: 2,
                onStepTapped: (step) {
                  if (step == 1) widget.onBack();
                },
              ),

              const SizedBox(height: 20),
              SizedBox(
                height: 26,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: functions.map((function) {
                      final isSelected = selectedFunctions.contains(function);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedFunctions.remove(function);
                            } else {
                              selectedFunctions.add(function);
                            }
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFE85C73)
                                : Color(0xffF5E6EF),
                            borderRadius: BorderRadius.circular(25),

                          ),
                          child: Text(
                            function,
                            style: TextStyle(
                              fontSize: 14,
                              color: isSelected
                                  ? Colors.white
                                  : Color(0xff725C64),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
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
                        "Wedding Planning – 60% Complete",
                        style: txt(16,
                            w: FontWeight.w600)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius:
                      BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: 0.6,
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

              const SizedBox(height: 20),

              Text("Select Function",
                  style: txt(24,
                      w: FontWeight.w800)),

              const SizedBox(height: 12),

              /// TIME
              _row("Time", Row(
                children: [
                  SizedBox(width:100,
                      child: _dropdown()),
                ],
              )),

              const SizedBox(height: 12),

              /// GUEST COUNT
              _row("Guest Count", Row(
                children: [
                  SizedBox(
                      width:120,
                      child: _counter()),
                ],
              )),

              const SizedBox(height: 12),

              /// THEME (FIXED)
              _row(
                "Theme Preference",
                Expanded(
                  child: SizedBox(
                    height: 30,
                    child: ListView.separated(
                      scrollDirection:
                      Axis.horizontal,
                      itemCount: themes.length,
                      separatorBuilder:
                          (_, __) =>
                      const SizedBox(
                          width: 6),
                      itemBuilder:
                          (context, index) {
                        final t = themes[index];
                        final selected =
                            t == selectedTheme;

                        return GestureDetector(
                          onTap: () =>
                              setState(() =>
                              selectedTheme =
                                  t),
                          child: Container(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 12),
                            alignment:
                            Alignment.center,
                            decoration:
                            BoxDecoration(
                              color: selected
                                  ? primary
                                  : chip,
                              borderRadius:
                              BorderRadius
                                  .circular(
                                  4),
                            ),
                            child: Text(
                              t,
                              style: txt(12,
                                  w: FontWeight
                                      .w500)
                                  .copyWith(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xff725C64)
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),


              _checkboxCard(
                  "Entertainment", entertainment),

              const SizedBox(height: 12),

              /// ACTIVITIES
              _checkboxCard(
                  "Activities", activities),

              const SizedBox(height: 20),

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
                    "Save & Continue",
                    style: txt(20,
                        w: FontWeight.w800)
                        .copyWith(
                        color: Colors.white),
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

  /// CARD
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

  /// ROW
  Widget _row(String title, Widget child) {
    return SizedBox(height: 66,
      child: _card(
        Row(
          crossAxisAlignment:
          CrossAxisAlignment.center,
          children: [
            SizedBox(
               width: 120,
                child: Text(title, style: txtPrime(16,weight: FontWeight.w600))),
            const SizedBox(width: 10),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  /// DROPDOWN
  Widget _dropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chip,
        borderRadius: BorderRadius.circular(4),

      ),
      child: DropdownButton<String>(
        value: selectedTime,
        underline: const SizedBox(),
        icon:
        const Icon(Icons.keyboard_arrow_down,color: primary,),
        items: ["Morning", "Evening", "Night"]
            .map((e) => DropdownMenuItem(
          value: e,
          child:
          Text(e, style: txtPrime(16,weight: FontWeight.w600)),
        ))
            .toList(),
        onChanged: (v) =>
            setState(() => selectedTime = v!),
      ),
    );
  }

  /// COUNTER
  Widget _counter() {
    return Container(
      decoration: BoxDecoration(
        color: chip,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// ➖ MINUS
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              if (guest > 0) {
                setState(() => guest -= 10);
              }
            },
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.remove, size: 16, color: primary),
            ),
          ),

          /// 🔹 DIVIDER
          Container(
            height: 20,
            width: 1,
            color: Colors.grey.shade300,
          ),

          /// 🔢 VALUE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "$guest",
              style: txtPrime(16, weight: FontWeight.w600),
            ),
          ),

          /// 🔹 DIVIDER
          Container(
            height: 20,
            width: 1,
            color: Colors.grey.shade300,
          ),

          /// ➕ PLUS
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              setState(() => guest += 10);
            },
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.add, size: 16, color: primary),
            ),
          ),
        ],
      ),
    );
  }

  /// CHECKBOX
  Widget _checkboxCard(
      String title, Map<String, bool> data) {
    return _card(
      Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(  width: 120,
            child: Text(title,
                style: txtPrime(16,
                    weight: FontWeight.w500)),
          ),
          const SizedBox(height: 10),
          Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [


              ...data.keys.map((key) {
                final selected = data[key]!;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      data[key] = !selected;
                    });
                  },
                  child: Padding(
                    padding:
                    const EdgeInsets.symmetric(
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
                                : Colors.transparent,
                            border: Border.all(
                                color: primary,
                                width: 1.5),
                            borderRadius:
                            BorderRadius.circular(
                                4),
                          ),
                          child: selected
                              ? const Icon(Icons.check,
                              size: 12,
                              color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Text(key,
                            style: txt(14)),
                      ],
                    ),
                  ),
                );
              }).toList()
            ],
          ),
        ],
      ),
    );
  }
}