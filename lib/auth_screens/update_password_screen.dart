// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
//
//
// import '../theme/app_input_field.dart';
// import '../theme/app_style.dart';
// import 'login_screen.dart';
//
// class UpdatePasswordScreen extends StatefulWidget {
//   const UpdatePasswordScreen({super.key});
//
//   @override
//   State<UpdatePasswordScreen> createState() =>
//       _UpdatePasswordScreenState();
// }
//
// class _UpdatePasswordScreenState extends State<UpdatePasswordScreen>
//     with SingleTickerProviderStateMixin {
//   final _passwordController = TextEditingController();
//   final _confirmController = TextEditingController();
//
//   bool _obscurePassword = true;
//   bool _obscureConfirm = true;
//
//   late AnimationController _controller;
//   late Animation<double> _fadeAnim;
//   late Animation<Offset> _slideAnim;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _controller = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     )..forward();
//
//     _fadeAnim =
//         CurvedAnimation(parent: _controller, curve: Curves.easeIn);
//
//     _slideAnim = Tween<Offset>(
//       begin: const Offset(0, 0.1),
//       end: Offset.zero,
//     ).animate(
//         CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _passwordController.dispose();
//     _confirmController.dispose();
//     super.dispose();
//   }
//
//   void _onUpdatePassword() {
//     final pass = _passwordController.text;
//     final confirm = _confirmController.text;
//
//     if (pass.isEmpty || confirm.isEmpty) {
//       _showSnack('Please fill in both fields');
//       return;
//     }
//
//     if (pass != confirm) {
//       _showSnack('Passwords do not match');
//       return;
//     }
//
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) => const LoginScreen()),
//           (route) => false,
//     );
//   }
//
//   void _showSnack(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           msg,
//           style: AppStyle.subtitleStyle(color: Colors.white),
//         ),
//         backgroundColor: AppStyle.primary,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: FadeTransition(
//           opacity: _fadeAnim,
//           child: SlideTransition(
//             position: _slideAnim,
//             child: Column(
//               children: [
//                 /// 🔙 Back
//                 Align(
//                   alignment: Alignment.centerLeft,
//                   child: IconButton(
//                     icon: const Icon(Icons.arrow_back_ios, size: 20),
//                     color: AppStyle.brownDark,
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ),
//
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         /// 🏷 Title
//                         Text(
//                           'Update Password',
//                             style: AppStyle.titleStyle(
//                               color: AppStyle.black,
//                               fontSize: 30,
//                               fontWeight: FontWeight.w600, // semi bold
//                             ),
//                         ),
//
//                         const SizedBox(height: 10),
//
//                         Text(
//                           'Create a new secure password',
//                           style: AppStyle.subtitleStyle(
//                             color: AppStyle.subtitleBrown,
//                           ).copyWith(fontSize: 14),
//                         ),
//
//                         const SizedBox(height: 40),
//
//                         /// 🔒 Password
//                         AppInputField(
//                           controller: _passwordController,
//                           hint: 'Enter Password',
//                           prefixIcon: Icons.lock_outline,
//                           obscure: _obscurePassword,
//                           suffixIcon: IconButton(
//                             icon: Icon(
//                               _obscurePassword
//                                   ? Icons.visibility_off
//                                   : Icons.visibility,
//                               color: AppStyle.primary,
//                             ),
//                             onPressed: () {
//                               setState(() {
//                                 _obscurePassword =
//                                 !_obscurePassword;
//                               });
//                             },
//                           ),
//                         ),
//
//                         const SizedBox(height: 16),
//
//                         /// 🔒 Confirm Password
//                         AppInputField(
//                           controller: _confirmController,
//                           hint: 'Confirm Password',
//                           prefixIcon: Icons.lock_outline,
//                           obscure: _obscureConfirm,
//                           suffixIcon: IconButton(
//                             icon: Icon(
//                               _obscureConfirm
//                                   ? Icons.visibility_off
//                                   : Icons.visibility,
//                               color: AppStyle.primary,
//                             ),
//                             onPressed: () {
//                               setState(() {
//                                 _obscureConfirm =
//                                 !_obscureConfirm;
//                               });
//                             },
//                           ),
//                         ),
//
//                         const SizedBox(height: 32),
//
//                         /// 🔥 Update Button
//                         GestureDetector(
//                           onTap: _onUpdatePassword,
//                           child: Container(
//                             width: double.infinity,
//                             height: 54,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(16),
//                               gradient: AppStyle.primaryGradient,
//                             ),
//                             alignment: Alignment.center,
//                             child: Text(
//                               'Update Password',
//                               style: GoogleFonts.cormorant(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.w700,
//                                 color: Colors.white,
//                                 letterSpacing: 1.2,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }