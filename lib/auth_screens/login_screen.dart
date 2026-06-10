// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:thematic_events/api_services.dart';
// import '../normal_screens/home/active/home_screen.dart';
// import '../theme/app_input_field.dart';
// import '../theme/app_style.dart';
//
// import 'forget_password_screen.dart';
// import 'signup_screen.dart';
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen>
//     with SingleTickerProviderStateMixin {
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//
//   bool _obscurePassword = true;
//
//   late AnimationController _controller;
//   late Animation<double> _fadeAnim;
//   late Animation<Offset> _slideAnim;
//
//   final _formKey = GlobalKey<FormState>();
//   final AuthApi _authApi = AuthApi();
//
//   bool _isLoading = false;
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
//   Future<void> _onLogin() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _isLoading = true);
//
//     try {
//       final res = await _authApi.login(
//         email: _emailController.text.trim(),
//         password: _passwordController.text.trim(),
//       );
//
//       print("✅ LOGIN SUCCESS: $res");
//
//       if (!mounted) return;
//
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (_) => const HomeScreen()),
//             (route) => false,
//       );
//     } catch (e) {
//       print("❌ LOGIN ERROR: $e");
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString())),
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
//
//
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
//             child: Form(
//             key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   /// 🔙 Back
//                   Padding(
//                     padding: const EdgeInsets.only(left: 8, top: 4),
//                     child: IconButton(
//                       icon: const Icon(Icons.arrow_back_ios, size: 20),
//                       color: AppStyle.brownDark,
//                       onPressed: () => Navigator.pop(context),
//                     ),
//                   ),
//
//                   Expanded(
//                     child: SingleChildScrollView(
//                       padding: const EdgeInsets.symmetric(horizontal: 20),
//                       child: Column(
//                         children: [
//                           const SizedBox(height: 40),
//
//                           /// 🖼 LOGO (NEW)
//                           Image.asset(
//                             'assets/images/logo.png',
//                             height: 60,
//                           ),
//
//                           const SizedBox(height: 20),
//
//                           /// 🏷 Title
//                           Text(
//                             'Plan Your',
//                             style: AppStyle.titleStyle(
//                               color: AppStyle.black,
//                               fontSize: 30,
//                               fontWeight: FontWeight.w600, // semi bold
//                             ),
//                           ),
//
//                           Text(
//                             'Fairy Tale Wedding',
//                             style: AppStyle.titleStyle(
//                               color: AppStyle.black,
//                               fontSize: 30,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//
//                           const SizedBox(height: 40),
//
//                           /// 📧 Email
//                           AppInputField(
//                             controller: _emailController,
//                             hint: 'Email Address',
//                             prefixIcon: Icons.mail_outline_rounded,
//                             keyboardType: TextInputType.emailAddress,
//                             validator: (value) {
//                               if (value == null || value.trim().isEmpty) {
//                                 return "Email is required";
//                               }
//                               if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
//                                 return "Enter valid email";
//                               }
//                               return null;
//                             },
//                           ),
//
//                           const SizedBox(height: 16),
//
//                           /// 🔒 Password
//                           // AppInputField(
//                           //   controller: _passwordController,
//                           //   hint: 'Password',
//                           //   prefixIcon: Icons.lock_outline,
//                           //   obscure: _obscurePassword,
//                           //   suffixIcon: IconButton(
//                           //     icon: Icon(
//                           //       _obscurePassword
//                           //           ? Icons.visibility_off
//                           //           : Icons.visibility,
//                           //       color: AppStyle.primary,
//                           //     ),
//                           //     onPressed: () {
//                           //       setState(() {
//                           //         _obscurePassword =
//                           //         !_obscurePassword;
//                           //       });
//                           //     },
//                           //   ),
//                           // ),
//                           AppInputField(
//                             controller: _passwordController,
//                             hint: 'Password',
//                             prefixIcon: Icons.lock_outline,
//                             obscure: _obscurePassword,
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return "Password is required";
//                               }
//                               if (value.length < 6) {
//                                 return "Min 6 characters required";
//                               }
//                               return null;
//                             },
//                           ),
//
//                           /// 🔑 Forgot
//                           Align(
//                             alignment: Alignment.centerRight,
//                             child: TextButton(
//                               onPressed: () {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (_) => const ForgotPasswordScreen(),
//                                   ),
//                                 );
//                               },
//                               child: Text(
//                                 'Forgot Password?',
//                                 style: GoogleFonts.cormorant(
//                                   color: AppStyle.primary,
//                                   fontSize: 20,
//                                   fontWeight: FontWeight.w600, // semi-bold
//                                 ),
//                               ),
//                             ),
//                           ),
//
//                           const SizedBox(height: 2),
//
//                           /// 🔥 Login Button
//                           GestureDetector(
//                             onTap: _isLoading ? null : _onLogin,
//                             child: Container(
//                               width: double.infinity,
//                               height: 50,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(16),
//                                 gradient: AppStyle.primaryGradient,
//                               ),
//                               alignment: Alignment.center,
//                               child: _isLoading
//                                   ? const CircularProgressIndicator(color: Colors.white)
//                                   : Text(
//                                 'Login',
//                                 style: GoogleFonts.cormorant(
//                                   fontSize: 20,
//                                   fontWeight: FontWeight.w700,
//                                   color: Colors.white,
//                                   letterSpacing: 1.2,
//                                 ),
//                               ),
//                             ),
//                           ),
//
//                           const SizedBox(height: 20),
//
//                           /// OR
//                           Text(
//                             'OR',
//                             style: GoogleFonts.cormorant(
//                               color: AppStyle.black,
//                               fontSize: 20,
//                               fontWeight: FontWeight.w600, // semi-bold
//                             ),
//                           ),
//
//                           const SizedBox(height: 20),
//
//                           /// 🔵 Google Button
//                           SizedBox(
//                             width: double.infinity,
//                             height: 56,
//                             child: ElevatedButton(
//                               onPressed: () {},
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AppStyle.white,
//                                 elevation: 0,
//                                 shadowColor: Colors.transparent,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(16),
//                                   side: const BorderSide(
//                                     color: Color(0xFFE0E0E0),
//                                     width: 1,
//                                   ),
//                                 ),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                 MainAxisAlignment.center,
//                                 children: [
//                                   Image.asset(
//                                     'assets/images/Google1.png',
//                                     width: 24,
//                                     height: 24,
//                                   ),
//                                   const SizedBox(width: 12),
//                                   Text(
//                                     'Login with Google',
//                                     style: GoogleFonts.cormorant(
//                                       color: AppStyle.black,
//                                       fontSize: 20,
//                                       fontWeight: FontWeight.w600, // semi-bold
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//
//                           const SizedBox(height: 24),
//
//                           /// 🔗 Signup
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Text(
//                                 "Don't have an account? ",
//                                 style: GoogleFonts.cormorant(
//                                   color: AppStyle.black,
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                               GestureDetector(
//                                 onTap: () => Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (_) => const SignupScreen(),
//                                   ),
//                                 ),
//                                 child: Text(
//                                   'Create Account',
//                                   style: GoogleFonts.cormorant(
//                                     color: AppStyle.primary,
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     decoration: TextDecoration.underline, // ✅ underline
//                                     decorationColor: AppStyle.primary,     // ✅ same color
//                                     decorationThickness: 1.5,              // optional (bold line)
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//
//                           const SizedBox(height: 40),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }