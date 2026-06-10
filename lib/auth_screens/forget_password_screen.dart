// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../theme/app_input_field.dart';
// import '../theme/app_style.dart';
// import 'verify_otp_screen.dart';
//
// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});
//
//   @override
//   State<ForgotPasswordScreen> createState() =>
//       _ForgotPasswordScreenState();
// }
//
// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
//     with SingleTickerProviderStateMixin {
//   final _emailController = TextEditingController();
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
//     _emailController.dispose();
//     super.dispose();
//   }
//
//   void _onSendOtp() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => const VerifyOtpScreen(),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white, // ✅ clean bg
//       body: SafeArea(
//         child: FadeTransition(
//           opacity: _fadeAnim,
//           child: SlideTransition(
//             position: _slideAnim,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 /// 🔙 Back
//                 Padding(
//                   padding: const EdgeInsets.only(left: 8, top: 4),
//                   child: IconButton(
//                     icon: const Icon(Icons.arrow_back_ios, size: 20),
//                     color: AppStyle.brownDark,
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ),
//
//                 Expanded(
//                   child: SingleChildScrollView(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: Column(
//                       children: [
//                         const SizedBox(height: 100),
//
//                         Image.asset(
//                           'assets/images/logo.png',
//                           height: 60,
//                         ),
//
//                         const SizedBox(height: 20),
//
//                         /// 🏷 Title
//                         Text(
//                           'Plan Your',
//                           style: AppStyle.titleStyle(
//                             color: AppStyle.black,
//                             fontSize: 30,
//                             fontWeight: FontWeight.w600, // semi bold
//                           ),
//                         ),
//
//                         Text(
//                           'Fairy Tale Wedding',
//                           style: AppStyle.titleStyle(
//                             color: AppStyle.black,
//                             fontSize: 30,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//
//                         const SizedBox(height: 40),
//
//                         /// 📧 Email Field (GLOBAL)
//                         AppInputField(
//                           controller: _emailController,
//                           hint: 'Email Address',
//                           prefixIcon: Icons.mail_outline,
//                           keyboardType: TextInputType.emailAddress,
//                         ),
//
//                         const SizedBox(height: 30),
//
//                         /// 🔥 Send OTP Button
//                         GestureDetector(
//                           onTap: _onSendOtp,
//                           child: Container(
//                             width: double.infinity,
//                             height: 50,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(16),
//                               gradient: AppStyle.primaryGradient,
//                             ),
//                             alignment: Alignment.center,
//                             child: Text(
//                               'Send OTP',
//                               style: GoogleFonts.cormorant(
//                                 color: AppStyle.white,
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.w600, // semi-bold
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