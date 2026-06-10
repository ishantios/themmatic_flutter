// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:thematic_events/api_services.dart';
// import '../theme/app_input_field.dart';
// import '../theme/app_style.dart';
//
// import 'login_screen.dart';
//
// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});
//
//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }
//
// class _SignupScreenState extends State<SignupScreen>
//     with SingleTickerProviderStateMixin {
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _mobileController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//
//   bool _obscurePassword = true;
//   bool _obscureConfirm = true;
//
//   late AnimationController _controller;
//   late Animation<double> _fadeAnim;
//   late Animation<Offset> _slideAnim;
//
//   bool _isLoading = false;
//
//   final AuthApi _api = AuthApi();
//
//   String? _validateInputs() {
//     if (_nameController.text.trim().isEmpty) {
//       return "Name is required";
//     }
//
//     if (_emailController.text.trim().isEmpty) {
//       return "Email is required";
//     }
//
//     if (!_emailController.text.contains("@")) {
//       return "Enter valid email";
//     }
//
//     if (_mobileController.text.trim().isEmpty) {
//       return "Mobile number is required";
//     }
//
//     if (_mobileController.text.length < 10) {
//       return "Enter valid mobile number";
//     }
//
//     if (_passwordController.text.isEmpty) {
//       return "Password is required";
//     }
//
//     if (_passwordController.text.length < 6) {
//       return "Password must be at least 6 characters";
//     }
//
//     if (_confirmPasswordController.text.isEmpty) {
//       return "Confirm password is required";
//     }
//
//     if (_passwordController.text != _confirmPasswordController.text) {
//       return "Passwords do not match";
//     }
//
//     return null;
//   }
//
//
//
//   Future<void> _onSignup() async {
//     final error = _validateInputs();
//
//     if (error != null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(error)),
//       );
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       final response = await _api.registerUser(
//         name: _nameController.text.trim(),
//         email: _emailController.text.trim(),
//         mobile: _mobileController.text.trim(),
//         password: _passwordController.text,
//         confirmPassword: _confirmPasswordController.text,
//       );
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Registration successful")),
//       );
//
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => const LoginScreen()),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString())),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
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
//     _nameController.dispose();
//     _emailController.dispose();
//     _mobileController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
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
//                         const SizedBox(height: 70),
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
//                         const SizedBox(height: 32),
//
//                         /// 🔤 Inputs (GLOBAL)
//                         AppInputField(
//                           controller: _nameController,
//                           hint: 'Full Name',
//                           prefixIcon: Icons.person,
//                         ),
//                         const SizedBox(height: 14),
//
//                         AppInputField(
//                           controller: _emailController,
//                           hint: 'Email Address',
//                           prefixIcon: Icons.mail_outline,
//                           keyboardType: TextInputType.emailAddress,
//                         ),
//                         const SizedBox(height: 14),
//
//                         AppInputField(
//                           controller: _mobileController,
//                           hint: 'Mobile Number',
//                           prefixIcon: Icons.phone,
//                           keyboardType: TextInputType.phone,
//                         ),
//                         const SizedBox(height: 14),
//
//                         /// 🔒 Password with Toggle
//                         AppInputField(
//                           controller: _passwordController,
//                           hint: 'Password',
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
//                                 _obscurePassword = !_obscurePassword;
//                               });
//                             },
//                           ),
//                         ),
//                         const SizedBox(height: 14),
//
//                         /// 🔒 Confirm Password
//                         AppInputField(
//                           controller: _confirmPasswordController,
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
//                                 _obscureConfirm = !_obscureConfirm;
//                               });
//                             },
//                           ),
//                         ),
//
//                         const SizedBox(height: 28),
//
//                         /// 🔥 Signup Button
//                         GestureDetector(
//                           onTap: _onSignup,
//                           child: Container(
//                             width: double.infinity,
//                             height: 50,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(16),
//                               gradient: AppStyle.primaryGradient,
//                             ),
//                             alignment: Alignment.center,
//                             child: Text(
//                               'Signup',
//                               style: GoogleFonts.cormorant(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.w700,
//                                 color: Colors.white,
//                                 letterSpacing: 1.2,
//                               ),
//                             ),
//                           ),
//                         ),
//
//                         const SizedBox(height: 20),
//
//                         /// 🔗 Login Link
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text(
//                               "Already have an account? ",
//                               style: GoogleFonts.cormorant(
//                                 color: AppStyle.black,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             GestureDetector(
//                               onTap: () => Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (_) => const SignupScreen(),
//                                 ),
//                               ),
//                               child: Text(
//                                 'Login',
//                                 style: GoogleFonts.cormorant(
//                                   color: AppStyle.primary,
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                   decoration: TextDecoration.underline, // ✅ underline
//                                   decorationColor: AppStyle.primary,     // ✅ same color
//                                   decorationThickness: 1.5,              // optional (bold line)
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//
//                         const SizedBox(height: 32),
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
//
// }