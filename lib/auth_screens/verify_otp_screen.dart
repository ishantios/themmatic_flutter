// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../theme/app_style.dart';
// import 'update_password_screen.dart';
//
// class VerifyOtpScreen extends StatefulWidget {
//   const VerifyOtpScreen({super.key});
//
//   @override
//   State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
// }
//
// class _VerifyOtpScreenState extends State<VerifyOtpScreen>
//     with SingleTickerProviderStateMixin {
//   final List<TextEditingController> _controllers =
//   List.generate(6, (_) => TextEditingController());
//   final List<FocusNode> _focusNodes =
//   List.generate(6, (_) => FocusNode());
//
//   int _secondsLeft = 60;
//   Timer? _timer;
//   bool _canResend = false;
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
//
//     _startTimer();
//   }
//
//   void _startTimer() {
//     _canResend = false;
//     _secondsLeft = 60;
//     _timer?.cancel();
//
//     _timer = Timer.periodic(const Duration(seconds: 1), (t) {
//       if (_secondsLeft == 0) {
//         t.cancel();
//         setState(() => _canResend = true);
//       } else {
//         setState(() => _secondsLeft--);
//       }
//     });
//   }
//
//   void _resend() {
//     if (!_canResend) return;
//     for (var c in _controllers) c.clear();
//     _focusNodes[0].requestFocus();
//     _startTimer();
//   }
//
//   String get _timerText {
//     final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
//     final s = (_secondsLeft % 60).toString().padLeft(2, '0');
//     return '$m:$s';
//   }
//
//   void _verifyOtp() {
//     final otp = _controllers.map((c) => c.text).join();
//     if (otp.length == 6) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => const UpdatePasswordScreen(),
//         ),
//       );
//     }
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     _controller.dispose();
//     for (var c in _controllers) c.dispose();
//     for (var f in _focusNodes) f.dispose();
//     super.dispose();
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
//                           'Verify OTP',
//                             style: AppStyle.titleStyle(
//                               color: AppStyle.black,
//                               fontSize: 30,
//                               fontWeight: FontWeight.w600, // semi bold
//                             ),
//                         ),
//
//                         const SizedBox(height: 8),
//
//                         Text(
//                           'Enter the 6-digit code sent to your email',
//                           style: AppStyle.subtitleStyle(
//                             color: AppStyle.subtitleBrown,
//                           ).copyWith(fontSize: 14),
//                           textAlign: TextAlign.center,
//                         ),
//
//                         const SizedBox(height: 40),
//
//                         /// 🔢 OTP BOXES
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           children: List.generate(
//                             6,
//                                 (i) => _OtpBox(
//                               controller: _controllers[i],
//                               focusNode: _focusNodes[i],
//                               onChanged: (val) {
//                                 if (val.isNotEmpty && i < 5) {
//                                   _focusNodes[i + 1].requestFocus();
//                                 } else if (val.isEmpty && i > 0) {
//                                   _focusNodes[i - 1].requestFocus();
//                                 }
//
//                                 if (i == 5 && val.isNotEmpty) {
//                                   _verifyOtp();
//                                 }
//                               },
//                             ),
//                           ),
//                         ),
//
//                         const SizedBox(height: 24),
//
//                         /// 🔁 Resend + Timer
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             GestureDetector(
//                               onTap: _resend,
//                               child: Text(
//                                 'Resend OTP',
//                                 style: AppStyle.subtitleStyle(
//                                   color: _canResend
//                                       ? AppStyle.primary
//                                       : AppStyle.primaryLight,
//                                 ).copyWith(fontSize: 14),
//                               ),
//                             ),
//                             Row(
//                               children: [
//                                 Icon(
//                                   Icons.timer_outlined,
//                                   size: 16,
//                                   color: AppStyle.brownDark,
//                                 ),
//                                 const SizedBox(width: 4),
//                                 Text(
//                                   _timerText,
//                                   style: AppStyle.subtitleStyle(
//                                     color: AppStyle.brownDark,
//                                   ).copyWith(fontSize: 14),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//
//                         const SizedBox(height: 40),
//
//                         /// 🔥 Verify Button
//                         GestureDetector(
//                           onTap: _verifyOtp,
//                           child: Container(
//                             width: double.infinity,
//                             height: 50,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(16),
//                               gradient: AppStyle.primaryGradient,
//                             ),
//                             alignment: Alignment.center,
//                             child: Text(
//                               'Verify',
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
//
// /// 🔢 OTP BOX
// class _OtpBox extends StatelessWidget {
//   final TextEditingController controller;
//   final FocusNode focusNode;
//   final ValueChanged<String> onChanged;
//
//   const _OtpBox({
//     required this.controller,
//     required this.focusNode,
//     required this.onChanged,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: 48,
//       height: 56,
//       child: TextField(
//         controller: controller,
//         focusNode: focusNode,
//         onChanged: onChanged,
//         textAlign: TextAlign.center,
//         keyboardType: TextInputType.number,
//         maxLength: 1,
//         inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//
//         style: AppStyle.titleStyle(
//           color: AppStyle.primary,
//         ).copyWith(fontSize: 20),
//
//         decoration: InputDecoration(
//           counterText: '',
//           filled: true,
//           fillColor: AppStyle.white,
//
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(
//               color: Color(0xFFE0E0E0),
//               width: 1,
//             ),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(
//               color: Color(0xFFE0E0E0),
//               width: 1,
//             ),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(
//               color: AppStyle.primary,
//               width: 1.5,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }