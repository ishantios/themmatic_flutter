// import 'dart:async';
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:http/http.dart' as http;
// import 'package:get/get.dart';
//
// import '../../../../core/constant/styles.dart';
// import '../controllers/home_controller.dart';
// bool _showHint = true;
// class SelectLocationScreen extends StatefulWidget {
//   const SelectLocationScreen({super.key});
//
//   @override
//   State<SelectLocationScreen> createState() => _SelectLocationScreenState();
// }
//
// class _SelectLocationScreenState extends State<SelectLocationScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   final HomeController _homeController = Get.find<HomeController>();
//
//   bool _isDetecting = false;
//   bool _isSearching = false;
//   List<Map<String, String>> _searchResults = [];
//   Timer? _debounce;
//
//   // ── Popular cities shown when search is empty ─────────────────
//   final List<Map<String, String>> _popularCities = [
//     {"city": "Mumbai",    "state": "Maharashtra, India"},
//     {"city": "Delhi",     "state": "Delhi, India"},
//     {"city": "Bangalore", "state": "Karnataka, India"},
//     {"city": "Hyderabad", "state": "Telangana, India"},
//     {"city": "Chennai",   "state": "Tamil Nadu, India"},
//     {"city": "Kolkata",   "state": "West Bengal, India"},
//     {"city": "Pune",      "state": "Maharashtra, India"},
//     {"city": "Jaipur",    "state": "Rajasthan, India"},
//     {"city": "Ahmedabad", "state": "Gujarat, India"},
//     {"city": "Indore",    "state": "Madhya Pradesh, India"},
//     {"city": "Goa",       "state": "Goa, India"},
//     {"city": "Lucknow",   "state": "Uttar Pradesh, India"},
//   ];
//
//   List<Map<String, String>> get _recentLocations =>
//       _homeController.recentLocations;
//
//   bool get _isQueryEmpty => _searchController.text.trim().isEmpty;
//
//   // ── Nominatim API — no key needed ─────────────────────────────
//   Future<void> _searchPlaces(String query) async {
//     if (query.trim().isEmpty) {
//       setState(() { _searchResults = []; _isSearching = false; });
//       return;
//     }
//
//     setState(() => _isSearching = true);
//
//     try {
//       final uri = Uri.parse(
//         'https://nominatim.openstreetmap.org/search'
//             '?q=${Uri.encodeComponent(query)}'
//             '&format=json'
//             '&addressdetails=1'
//             '&limit=12',
//       );
//
//       final response = await http.get(uri, headers: {
//         'Accept-Language': 'en',
//         'User-Agent': 'PopOut-App/1.0',
//       }).timeout(const Duration(seconds: 8));
//
//       if (response.statusCode == 200) {
//         final List data = json.decode(response.body);
//         final results = <Map<String, String>>[];
//
//         for (final item in data) {
//           final address = item['address'] ?? {};
//           final city = address['city'] ??
//               address['town'] ??
//               address['village'] ??
//               address['county'] ??
//               address['state'] ??
//               item['display_name']?.toString().split(',').first ??
//               '';
//           final state   = address['state']   ?? '';
//           final country = address['country'] ?? '';
//
//           if (city.isNotEmpty) {
//             final stateStr =
//             [state, country].where((s) => s.isNotEmpty).join(', ');
//             if (!results.any((r) => r['city'] == city && r['state'] == stateStr)) {
//               results.add({'city': city, 'state': stateStr});
//             }
//           }
//         }
//
//         setState(() { _searchResults = results; _isSearching = false; });
//       } else {
//         setState(() => _isSearching = false);
//       }
//     } catch (e) {
//       debugPrint('Search error: $e');
//       setState(() => _isSearching = false);
//     }
//   }
//
//   void _onSearchChanged(String value) {
//     _debounce?.cancel();
//     if (value.trim().isEmpty) {
//       setState(() { _searchResults = []; _isSearching = false; });
//       return;
//     }
//     setState(() => _isSearching = true);
//     // 600ms debounce so we don't fire on every keystroke
//     _debounce = Timer(const Duration(milliseconds: 600), () {
//       _searchPlaces(value.trim());
//     });
//   }
//
//   // ── Select city ────────────────────────────────────────────────
//   void _selectCity(String city, String state) {
//     final country = state.split(',').last.trim();
//     _homeController.changeLocationManually('$city, $country');
//     _homeController.addRecentLocation(city, state);
//     Navigator.pop(context);
//   }
//
//   // ── GPS detect ─────────────────────────────────────────────────
//   Future<void> _detectCurrentLocation() async {
//     setState(() => _isDetecting = true);
//     try {
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) { _showSnack('Please enable location services'); return; }
//
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           _showSnack('Location permission denied'); return;
//         }
//       }
//       if (permission == LocationPermission.deniedForever) {
//         _showSnack('Location permission permanently denied'); return;
//       }
//
//       Position? pos = await Geolocator.getLastKnownPosition();
//       pos ??= await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.low,
//       ).timeout(const Duration(seconds: 10));
//
//       final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
//       if (placemarks.isNotEmpty) {
//         final place   = placemarks.first;
//         final city    = place.locality ?? place.subAdministrativeArea ?? '';
//         final state   = place.administrativeArea ?? '';
//         final country = place.country ?? '';
//         _homeController.changeLocationManually(
//             city.isNotEmpty ? '$city, $country' : country);
//         _homeController.addRecentLocation(
//             city.isNotEmpty ? city : country, '$state, $country');
//         if (mounted) Navigator.pop(context);
//       }
//     } catch (e) {
//       _showSnack('Could not detect location');
//       debugPrint('GPS error: $e');
//     } finally {
//       if (mounted) setState(() => _isDetecting = false);
//     }
//   }
//
//   void _showSnack(String msg) =>
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
//
//   @override
//   void dispose() {
//     _debounce?.cancel();
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         backgroundColor: Colors.white,
//         surfaceTintColor: Colors.transparent,
//         automaticallyImplyLeading: false,
//         titleSpacing: 0,
//         title: Padding(
//           padding: EdgeInsets.only(left: 16.w),
//           child: Row(
//             children: [
//               GestureDetector(
//                 onTap: () => Get.back(),
//                 child: Icon(Icons.arrow_back_ios_new, size: 18.sp, color: Colors.black),
//               ),
//               SizedBox(width: 10.w),
//               Text('Select Location', style: PopSemiBol.copyWith(color: Colors.black)),
//             ],
//           ),
//         ),
//       ),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(height: 4.h),
//
//           // ── Search bar ──────────────────────────────────────────
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Container(
//               height: 48.h,
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF2F2F7),
//                 borderRadius: BorderRadius.circular(12.r),
//               ),
//               child: TextField(
//                 controller: _searchController,
//                 onChanged: _onSearchChanged,
//                 decoration: InputDecoration(
//                   hintText: 'Search city, area or country...',
//                   hintStyle: TextStyle(color: Colors.grey, fontSize: 14.sp),
//                   prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20.sp),
//                   suffixIcon: _searchController.text.isNotEmpty
//                       ? IconButton(
//                     icon: Icon(Icons.close, color: Colors.grey, size: 18.sp),
//                     onPressed: () {
//                       _searchController.clear();
//                       setState(() { _searchResults = []; _isSearching = false; });
//                     },
//                   )
//                       : null,
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(vertical: 14.h),
//                 ),
//               ),
//             ),
//           ),
//
//           SizedBox(height: 16.h),
//
//           // ── Use current location ────────────────────────────────
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: GestureDetector(
//               onTap: _isDetecting ? null : _detectCurrentLocation,
//               child: Container(
//                 padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF0F4FF),
//                   borderRadius: BorderRadius.circular(12.r),
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 36.w,
//                       height: 36.h,
//                       decoration: const BoxDecoration(
//                           color: Color(0xFFDDE8FF), shape: BoxShape.circle),
//                       child: _isDetecting
//                           ? Padding(
//                         padding: EdgeInsets.all(8.r),
//                         child: const CircularProgressIndicator(
//                             strokeWidth: 2, color: Color(0xFF2563EB)),
//                       )
//                           : Icon(Icons.my_location,
//                           color: const Color(0xFF2563EB), size: 18.sp),
//                     ),
//                     SizedBox(width: 12.w),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text('Use current location',
//                               style: TextStyle(
//                                   fontSize: 15.sp,
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.black)),
//                           Text('Detect my location via GPS',
//                               style: TextStyle(
//                                   fontSize: 12.sp, color: Colors.grey)),
//                         ],
//                       ),
//                     ),
//                     Icon(Icons.chevron_right,
//                         color: const Color(0xFF2563EB), size: 20.sp),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//
//           SizedBox(height: 20.h),
//
//           // ── Body: search results / loader / default ─────────────
//           Expanded(
//             child: _isSearching
//                 ? const Center(
//                 child: CircularProgressIndicator(color: Color(0xFF2563EB)))
//                 : !_isQueryEmpty && _searchResults.isEmpty
//                 ? _buildNoResults()
//                 : !_isQueryEmpty
//                 ? _buildSearchResults()
//                 : _buildDefaultContent(),
//           ),
//
//           _buildBottomHint(),
//         ],
//       ),
//     );
//   }
//
//   // ── Live search results ────────────────────────────────────────
//   Widget _buildSearchResults() {
//     return ListView.separated(
//       padding: EdgeInsets.symmetric(horizontal: 16.w),
//       itemCount: _searchResults.length,
//       separatorBuilder: (_, __) =>
//           Divider(height: 1, color: const Color(0xFFEEEEEE), indent: 52.w),
//       itemBuilder: (_, index) {
//         final item = _searchResults[index];
//         return _LocationTile(
//           icon: Icons.location_on_outlined,
//           iconColor: const Color(0xFF2563EB),
//           iconBg: const Color(0xFFEEF2FF),
//           city: item['city']!,
//           state: item['state']!,
//           onTap: () => _selectCity(item['city']!, item['state']!),
//         );
//       },
//     );
//   }
//
//   // ── Default: recents + popular ─────────────────────────────────
//   Widget _buildDefaultContent() {
//     return SingleChildScrollView(
//       physics: const BouncingScrollPhysics(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (_recentLocations.isNotEmpty) ...[
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16.w),
//               child: Text('Recent Locations',
//                   style: TextStyle(
//                       fontSize: 16.sp,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.black)),
//             ),
//             SizedBox(height: 10.h),
//             _buildTileList(_recentLocations, Icons.access_time,
//                 const Color(0xFF2563EB), const Color(0xFFEEF2FF)),
//             SizedBox(height: 24.h),
//           ],
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             child: Text('Popular Cities',
//                 style: TextStyle(
//                     fontSize: 16.sp,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black)),
//           ),
//           SizedBox(height: 10.h),
//           _buildTileList(_popularCities, Icons.location_city,
//               Colors.black54, const Color(0xFFF2F2F7)),
//           SizedBox(height: 100.h),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTileList(List<Map<String, String>> items, IconData icon,
//       Color iconColor, Color iconBg) {
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 16.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12.r),
//         border: Border.all(color: const Color(0xFFEEEEEE)),
//       ),
//       child: Column(
//         children: List.generate(items.length, (index) {
//           final item = items[index];
//           final isLast = index == items.length - 1;
//           return Column(
//             children: [
//               _LocationTile(
//                 icon: icon,
//                 iconColor: iconColor,
//                 iconBg: iconBg,
//                 city: item['city']!,
//                 state: item['state']!,
//                 onTap: () => _selectCity(item['city']!, item['state']!),
//               ),
//               if (!isLast)
//                 Divider(height: 1, indent: 64.w, color: const Color(0xFFEEEEEE)),
//             ],
//           );
//         }),
//       ),
//     );
//   }
//
//   // ── No results ─────────────────────────────────────────────────
//   Widget _buildNoResults() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.search_off, size: 56.sp, color: Colors.grey.shade300),
//           SizedBox(height: 12.h),
//           Text('No results for "${_searchController.text}"',
//               style: TextStyle(fontSize: 14.sp, color: Colors.grey)),
//           SizedBox(height: 6.h),
//           Text('Try a different city or country name',
//               style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade400)),
//         ],
//       ),
//     );
//   }
//
//   // ── Bottom hint ─────────────────────────────────────────────────
//   Widget _buildBottomHint() {
//     if (!_showHint) return const SizedBox.shrink();
//
//     return Container(
//       margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
//       padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF0F4FF),
//         borderRadius: BorderRadius.circular(12.r),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 32.w,
//             height: 32.h,
//             decoration: const BoxDecoration(
//                 color: Color(0xFFDDE8FF), shape: BoxShape.circle),
//             child: Icon(Icons.location_on,
//                 color: const Color(0xFF2563EB), size: 16.sp),
//           ),
//           SizedBox(width: 10.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('You can change your location anytime',
//                     style: TextStyle(
//                         fontSize: 12.sp,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black)),
//                 Text('This helps us show better places and offers near you.',
//                     style: TextStyle(fontSize: 11.sp, color: Colors.grey)),
//               ],
//             ),
//           ),
//           // ✅ Tapping X now hides the hint
//           GestureDetector(
//             onTap: () => setState(() => _showHint = false),
//             child: Icon(Icons.close, size: 16.sp, color: Colors.grey),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ── Reusable tile ─────────────────────────────────────────────────────────────
// class _LocationTile extends StatelessWidget {
//   final IconData icon;
//   final Color iconColor;
//   final Color iconBg;
//   final String city;
//   final String state;
//   final VoidCallback onTap;
//
//   const _LocationTile({
//     required this.icon,
//     required this.iconColor,
//     required this.iconBg,
//     required this.city,
//     required this.state,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return ListTile(
//       onTap: onTap,
//       leading: Container(
//         width: 36.w,
//         height: 36.h,
//         decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
//         child: Icon(icon, color: iconColor, size: 18.sp),
//       ),
//       title: Text(city,
//           style: TextStyle(
//               fontSize: 15.sp,
//               fontWeight: FontWeight.w600,
//               color: Colors.black)),
//       subtitle: Text(state,
//           style: TextStyle(fontSize: 12.sp, color: Colors.grey)),
//       trailing: Icon(Icons.chevron_right, color: Colors.grey, size: 18.sp),
//     );
//   }
// }