import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/component_model.dart';
import 'package:thematic_events/data/models/inspire_model.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/normal_screens/home/active/weddingdetail_vc.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:thematic_events/utils/snakebar_messenger.dart';
import '../../../theme/app_style.dart';
import 'filter_screen.dart';
 // ✅ ADD THIS

class InspireScreen extends StatefulWidget {
  final VoidCallback onSearch;
  final VoidCallback onSelectPlan;
  const InspireScreen({super.key, required this.onSearch,required this.onSelectPlan});

  @override
  State<InspireScreen> createState() => _InspireScreenState();
}

class _InspireScreenState extends State<InspireScreen> {
  InspireModel? inspireModel;
  bool isLoading = true;

  String keyword = "";
  String city = "";
  String culture = "";
  String decorType = "";

  ComponentModel? componentModel;
  bool isComponentLoading = true;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    await fetchComponents();   // ✅ FIRST load filters
    await fetchInspire();      // ✅ THEN load list
  }

  Future<void> fetchComponents() async {
    try {
      final res = await AuthApi().componetList();
      setState(() {
        componentModel = res;
        isComponentLoading = false;
      });
    } catch (e) {
      setState(() => isComponentLoading = false);
    }
  }
  Future<void> fetchInspire({
    String? keywordVal,
    String? cityVal,
    String? cultureVal,
    String? decorTypeVal,
  }) async {
    setState(() {
      isLoading = true;

      /// ✅ UPDATE STATE FIRST
      if (keywordVal != null) keyword = keywordVal;
      if (cityVal != null) city = cityVal;
      if (cultureVal != null) culture = cultureVal;
      if (decorTypeVal != null) decorType = decorTypeVal;
    });

    try {
      final res = await AuthApi().inspire(
        keyword: keyword,
        city: city,
        culture: culture,
        decorType: decorType,
      );

      setState(() {
        inspireModel = res;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }


  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;



  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
      body: SafeArea(
        child: Column(
          children: [

            /// 🔝 HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const SizedBox(width: 36),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Inspire',
                        style: AppTextStyles.txt(22,
                            weight: FontWeight.w600,
                            color: dark ? Colors.white : AppStyle.black),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      // const Icon(
                      //   Icons.search,
                      //   size: 24,
                      //   color: AppStyle.primary,
                      // ),
                      // const SizedBox(width: 12),
                      InkWell(
                        onTap: () async {
                          final token = await PrefService.getToken();

                          if (token == null || token.isEmpty) {
                            AppSnackbar.show("Please login first");
                            return; // ✅ better than throw
                          } else {
                            widget.onSelectPlan(); // ✅ CALL the function
                          }
                        },
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppStyle.primary, width: 1.5),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Icon(Icons.add,
                              size: 18, color: AppStyle.primary),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            /// 🔍 SEARCH + FILTER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [

                  /// SEARCH
                  Expanded(
                    child:   SizedBox(height: 40,
                      child: TextField(
                        onChanged: (value) {
                          fetchInspire(keywordVal: value);
                        },
                        style: AppTextStyles.txt(16,color: Colors.white),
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
                    ),
                  ),
                  const SizedBox(width: 10),

                  /// FILTER
                  GestureDetector(
                    onTap: () {
                      if (componentModel == null) return;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FilterScreen(
                            onBack: () => Navigator.pop(context),

                            cities: componentModel!.data.cities.map((e) => e.name).toList(),
                            cultures: componentModel!.data.cultures.map((e) => e.name).toList(),
                            themes: componentModel!.data.themes.map((e) => e.name).toList(),

                            onApplyFilter: (c, cul, theme) {
                              fetchInspire(
                                cityVal: c,
                                cultureVal: cul,
                                decorTypeVal: theme,
                              );
                            },
                          ),
                        ),
                      );
                    },
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/Filter.png',
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Filter',
                            style: AppTextStyles.txt(14,
                                color: AppStyle.black),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// 📸 CARDS
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : inspireModel == null || inspireModel!.data.isEmpty
                  ? const Center(child: Text("No Data"))
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: inspireModel!.data.length,
                itemBuilder: (context, index) {
                  final inspire = inspireModel!.data[index];

                  return
                    _buildCard(inspire, index);
                },
              ),

            ),

          ],
        ),
      ),
    );
  }

  /// 🔥 CARD WITH NAVIGATION
  Widget _buildCard(Inspire item, int index) {
    final imageUrl = item.images.isNotEmpty
        ? item.images.first
        : (item.image ?? '');
    return GestureDetector(
      onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailScreen(
                item: item, // ✅ PASS FULL OBJECT
                onBack: () => Navigator.pop(context),
              ),
            ),
          );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: Column(
          children: [

            /// IMAGE + OVERLAY
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 260,
                    placeholder: (context, url) => Container(
                      height: 260,
                      color: Colors.grey.shade300,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 260,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.broken_image),
                    ),
                  )
                      : Image.asset(
                    "assets/images/placeholder.png",
                    height: 260,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.25),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),

                /// TEXT OVERLAY
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.88),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// TITLE + BUTTON
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: AppTextStyles.txt(
                                   20,
                                  weight: FontWeight.w600,
                                  color: AppStyle.listtextColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 4),

                        Text(
                          '• ${item.description}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.txt(
                                11,
                            color: AppStyle.listtextColor,
                          ),
                        ),

                        const SizedBox(height: 10),

                        /// FEATURES
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Row(
                            //  mainAxisAlignment:
                            //  MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: _feature( Icons.location_on_outlined,  item.location,)),
                              Expanded(child: _feature(Icons.people_alt_outlined, item.guestCount.toString(),)),
                              Expanded(child: _feature(  Icons.celebration_outlined, item.decorType)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Positioned(
                //   bottom: 0,
                //   left: 0,
                //   right: 0,
                //   child: Container(
                //     padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                //     decoration: BoxDecoration(
                //       color: Colors.white.withOpacity(0.8),
                //     //  borderRadius: BorderRadius.only(topRight: Radius.circular(20),topLeft: Radius.circular(20)),
                //     ),
                //     child: Column(
                //       crossAxisAlignment: CrossAxisAlignment.start,
                //       children: [
                //
                //         Text(
                //           item.title,
                //           style: txt(16, weight: FontWeight.w600),
                //         ),
                //
                //         const SizedBox(height: 4),
                //
                //         Text(
                //           item.description,
                //           maxLines: 1,
                //           overflow: TextOverflow.ellipsis,
                //           style: txt(13),
                //         ),
                //
                //         const SizedBox(height: 6),
                //
                //         Row(
                //           children: [
                //             const Icon(Icons.location_on,
                //                 size: 14, color: AppStyle.primary),
                //             const SizedBox(width: 4),
                //             Text(
                //               item.location,
                //               style: txt(13),
                //             ),
                //           ],
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            ),

            /// FEATURE STRIP
            // Container(
            //   width: double.infinity,
            //   padding: const EdgeInsets.symmetric(vertical: 10),
            //   decoration: BoxDecoration(
            //     color: Colors.white,
            //     borderRadius: const BorderRadius.vertical(
            //       bottom: Radius.circular(20),
            //     ),
            //     boxShadow: [
            //       BoxShadow(
            //         color: Colors.black.withOpacity(0.05),
            //         blurRadius: 6,
            //       )
            //     ],
            //   ),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //     children: [
            //       _feature(Icons.home_outlined, item.location),
            //       _feature(Icons.people_alt_outlined, "${item.guestCount} Guests"),
            //       _feature(Icons.music_note_outlined, item.decorType),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.pinkAccent),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cormorant(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}