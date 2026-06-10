// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// import '../../../theme/app_style.dart';
//
//
// class EditProfileScreen extends StatefulWidget {
//   const EditProfileScreen({super.key});
//
//   @override
//   State<EditProfileScreen> createState() => _EditProfileScreenState();
// }
//
// class _EditProfileScreenState extends State<EditProfileScreen> {
//   final TextEditingController _nameController =
//   TextEditingController(text: 'Riya & Ashish');
//   final TextEditingController _emailController =
//   TextEditingController(text: 'riya.ashish@email.com');
//   final TextEditingController _mobileController =
//   TextEditingController(text: '9123456789');
//
//   bool _isEditing = false;
//
//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _mobileController.dispose();
//     super.dispose();
//   }
//
//   bool isDark(BuildContext context) =>
//       Theme.of(context).brightness == Brightness.dark;
//
//   @override
//   Widget build(BuildContext context) {
//     final bool dark = isDark(context);
//
//     return Scaffold(
//       backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
//       body: SafeArea(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//
//             /// 🔝 TOP BAR
//             Padding(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//               child: Row(
//                 children: [
//                   IconButton(
//                     icon: Icon(
//                       Icons.arrow_back_ios,
//                       color: dark ? Colors.white : AppStyle.brownDark,
//                     ),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                   Text(
//                     'Edit Profile',
//                     style: GoogleFonts.cormorant(
//                       fontSize: 24,
//                       fontWeight: FontWeight.w600,
//                       color: dark ? Colors.white : AppStyle.black,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 20),
//
//             /// 👤 PROFILE IMAGE
//             Center(
//               child: Container(
//                 width: 160,
//                 height: 160,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(
//                     color: dark
//                         ? Colors.grey.shade700
//                         : AppStyle.primaryLight,
//                     width: 2,
//                   ),
//                 ),
//                 child: ClipOval(
//                   child: Image.asset(
//                     'assets/images/profile_couple.png',
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 24),
//
//             /// ✏️ INPUT FIELDS
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Column(
//                 children: [
//                   _EditField(
//                     controller: _nameController,
//                     label: 'Full Name',
//                     iconWidget: Image.asset(
//                       'assets/images/User.png',
//                       width: 22,
//                       height: 22,
//                     ),
//                     enabled: _isEditing,
//                     dark: dark,
//                   ),
//                   const SizedBox(height: 14),
//
//                   _EditField(
//                     controller: _emailController,
//                     label: 'Email Address',
//                     iconWidget: Icon(
//                       Icons.mail_outline,
//                       color: dark
//                           ? Colors.white70
//                           : AppStyle.primary,
//                     ),
//                     enabled: _isEditing,
//                     keyboardType: TextInputType.emailAddress,
//                     dark: dark,
//                   ),
//                   const SizedBox(height: 14),
//
//                   _EditField(
//                     controller: _mobileController,
//                     label: 'Mobile Number',
//                     iconWidget: Icon(
//                       Icons.phone,
//                       color: dark
//                           ? Colors.white70
//                           : AppStyle.primary,
//                     ),
//                     enabled: _isEditing,
//                     keyboardType: TextInputType.phone,
//                     dark: dark,
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 30),
//
//             /// 🔥 BUTTON
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: GestureDetector(
//                 onTap: () {
//                   setState(() => _isEditing = !_isEditing);
//                 },
//                 child: Container(
//                   width: double.infinity,
//                   height: 54,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(16),
//                     gradient: AppStyle.primaryGradient,
//                   ),
//                   alignment: Alignment.center,
//                   child: Text(
//                     _isEditing ? 'Save' : 'Edit',
//                     style: GoogleFonts.cormorant(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// /// 🔤 EDIT FIELD (UPDATED)
// class _EditField extends StatelessWidget {
//   final TextEditingController controller;
//   final String label;
//   final Widget iconWidget;
//   final bool enabled;
//   final bool dark;
//   final TextInputType keyboardType;
//
//   const _EditField({
//     required this.controller,
//     required this.label,
//     required this.iconWidget,
//     required this.enabled,
//     required this.dark,
//     this.keyboardType = TextInputType.text,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 90,
//       decoration: BoxDecoration(
//         color: dark ? const Color(0xFF1E1E1E) : AppStyle.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: dark
//               ? Colors.grey.shade700
//               : const Color(0xFFE0E0E0),
//           width: 1,
//         ),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 14),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//
//             /// LABEL
//             Row(
//               children: [
//                 iconWidget,
//                 const SizedBox(width: 8),
//                 Text(
//                   label,
//                   style: GoogleFonts.cormorant(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: dark
//                         ? Colors.white70
//                         : AppStyle.primary,
//                   ),
//                 ),
//               ],
//             ),
//
//             const SizedBox(height: 4),
//
//             /// VALUE
//             Padding(
//               padding: const EdgeInsets.only(left: 30),
//               child: enabled
//                   ? TextField(
//                 controller: controller,
//                 keyboardType: keyboardType,
//                 style: GoogleFonts.cormorant(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w600,
//                   color:
//                   dark ? Colors.white : AppStyle.black,
//                 ),
//                 decoration: const InputDecoration(
//                   border: InputBorder.none,
//                   isDense: true,
//                 ),
//               )
//                   : Text(
//                 controller.text,
//                 style: GoogleFonts.cormorant(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w600,
//                   color:
//                   dark ? Colors.white : AppStyle.black,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }