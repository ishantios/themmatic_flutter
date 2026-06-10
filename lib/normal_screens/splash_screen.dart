import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/data/pref_services.dart';
import '../theme/app_style.dart';
import 'home/active/home_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _dividerAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _dividerAnimation = CurvedAnimation(
      parent: _slideController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );

    _fadeController.forward();

    Future.delayed(const Duration(milliseconds: 300), () {
      _slideController.forward();
    });

    /// ✅ HANDLE NAVIGATION
    _handleNavigation();
  }
  Future<void> _handleNavigation() async {
    await Future.delayed(const Duration(seconds: 3));

    final token = await PrefService.getToken();

    if (!mounted) return;

    final nextScreen =
    (token == null || token.isEmpty)
        ? const WelcomeScreen()
        : const HomeScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => nextScreen,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  // @override
  // void initState() {
  //   super.initState();
  //
  //   _fadeController = AnimationController(
  //     duration: const Duration(milliseconds: 1200),
  //     vsync: this,
  //   );
  //   _slideController = AnimationController(
  //     duration: const Duration(milliseconds: 900),
  //     vsync: this,
  //   );
  //
  //   _fadeAnimation =
  //       CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
  //
  //   _slideAnimation = Tween<Offset>(
  //     begin: const Offset(0, 0.3),
  //     end: Offset.zero,
  //   ).animate(
  //       CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
  //
  //   _dividerAnimation = CurvedAnimation(
  //     parent: _slideController,
  //     curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
  //   );
  //
  //   _fadeController.forward();
  //   Future.delayed(const Duration(milliseconds: 300), () {
  //     _slideController.forward();
  //   });
  //
  //   Timer(const Duration(seconds: 3), () {
  //     if (mounted) {
  //       Navigator.of(context).pushReplacement(
  //         PageRouteBuilder(
  //           pageBuilder: (_, animation, __) => const WelcomeScreen(),
  //           transitionsBuilder: (_, animation, __, child) =>
  //               FadeTransition(opacity: animation, child: child),
  //           transitionDuration: const Duration(milliseconds: 600),
  //         ),
  //       );
  //     }
  //   });
  // }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ✅ WHITE BACKGROUND
      body: Stack(
        children: [
          /// Content
          Positioned.fill(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                      height:
                      MediaQuery.of(context).size.height * 0.30),

                  /// Logo
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _slideController,
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 80,
                        height: 80,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Brand Name
                  SlideTransition(
                    position: _slideAnimation,
                    child: Text(
                      'THEMATIC EVENTS',
                      style: GoogleFonts.ebGaramond(
                        fontSize: 36,
                        letterSpacing: 5,
                        fontWeight: FontWeight.w400,
                        color: AppStyle.primary, // ✅ dark text
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// Divider
                  ScaleTransition(
                    scale: _dividerAnimation,
                    child: const _GoldDivider(),
                  ),

                  const SizedBox(height: 12),

                  /// Tagline
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _dividerAnimation,
                      child: Text(
                        'Plan Smart, Celebrate Grand',
                        style: GoogleFonts.ebGaramond(
                          fontSize: 26,
                          color:  AppStyle.primary,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldDivider extends StatelessWidget {
  const _GoldDivider();

  @override
  Widget build(BuildContext context) {
    const Color goldColor = AppStyle.primary;

    Widget diamond = Transform.rotate(
      angle: 0.785398,
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: goldColor,
          border: Border.all(color: goldColor, width: 2),
        ),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(width: 140, height: 2, color: goldColor),
        diamond,
        const SizedBox(width: 20),
        diamond,
        Container(width: 140, height: 2, color: goldColor),
      ],
    );
  }
}