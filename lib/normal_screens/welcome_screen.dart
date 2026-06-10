import 'package:flutter/material.dart';
import '../auth_screens/login_screen.dart';
import '../theme/app_style.dart';
import 'home/active/home_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..forward();

    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < 2) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppStyle.white, // ✅ custom bg
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [
                /// 📱 Pages
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (i) =>
                        setState(() => _currentPage = i),
                    children: [
                      _OnboardingPage(
                        title: 'Welcome\nTo Thematic Events',
                        imagePath: 'assets/images/wedding_couple.png',
                        subtitle: 'Plan your entire wedding in a structured, smart way ',

                        size: size,

                        titleColor: AppStyle.primary,
                        subtitleColor: AppStyle.primary,

                        fontFamily: 'Playfair Display',
                        subtitleFontFamily: 'Playfair Display',

                        titleFontSize: 32,
                        subtitleFontSize: 20,
                        titleFontWeight: FontWeight.w600,     // 🔥 bold title
                        subtitleFontWeight: FontWeight.w500,

                      ),
                      _OnboardingPage(
                        title: 'Welcome\nTo Thematic Events',
                        imagePath: 'assets/images/wedding_couple.png',
                        subtitle: 'Plan your entire wedding in a structured, smart way ',
                        size: size,

                        titleColor: AppStyle.primary,
                        subtitleColor: AppStyle.primary,

                        fontFamily: 'Playfair Display',
                        subtitleFontFamily: 'Playfair Display',

                        titleFontSize: 32,
                        subtitleFontSize: 20,
                        titleFontWeight: FontWeight.w600,     // 🔥 bold title
                        subtitleFontWeight: FontWeight.w500,
                      ),
                      _OnboardingPage(
                        title: 'Welcome\nTo Thematic Events',
                        imagePath: 'assets/images/wedding_couple.png',
                        subtitle: 'Plan your entire wedding in a structured, smart way ',
                        size: size,

                        titleColor: AppStyle.primary,
                        subtitleColor: AppStyle.primary,

                        fontFamily: 'Playfair Display',
                        subtitleFontFamily: 'Playfair Display',


                        titleFontSize: 32,
                        subtitleFontSize: 20,
                        titleFontWeight: FontWeight.w600,     // 🔥 bold title
                        subtitleFontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ),

                /// 🔘 Dot Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    return Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 3),
                      child:
                      _DotIndicator(isActive: _currentPage == i),
                    );
                  }),
                ),

                const SizedBox(height: 15),

                /// 🔥 Button
                GestureDetector(
                  onTap: _onNext,
                  child: Container(
                    width: 320,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: AppStyle.primaryGradient,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          _currentPage == 2
                              ? 'Get Started'
                              : 'Next',
                          style: AppStyle.buttonText,
                        ),
                        const Positioned(
                          right: 20,
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 📄 Onboarding Page
class _OnboardingPage extends StatelessWidget {
  final String title;
  final String imagePath;
  final String subtitle;
  final Size size;

  final double titleFontSize;
  final double subtitleFontSize;

  final String subtitleFontFamily;
  final String? fontFamily;

  final Color titleColor;
  final Color subtitleColor;
  final FontWeight titleFontWeight;
  final FontWeight subtitleFontWeight;
  final FontStyle titleFontStyle;
  final FontStyle subtitleFontStyle;

  const _OnboardingPage({
    required this.title,
    required this.imagePath,
    required this.subtitle,
    required this.size,
    required this.titleColor,
    required this.subtitleColor,
    required this.subtitleFontFamily,
    this.fontFamily,
    this.titleFontSize = 32,
    this.subtitleFontSize = 22,
    this.titleFontWeight = FontWeight.w600,
    this.subtitleFontWeight = FontWeight.w500,
    this.titleFontStyle = FontStyle.normal,     // ✅ NEW
    this.subtitleFontStyle = FontStyle.normal,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),

        /// 🏷 Title
        Text(
          title,
          style: AppStyle.titleStyle(
            color: titleColor,
            fontFamily: fontFamily ?? 'EB Garamond',
            fontSize: titleFontSize,
            fontWeight: titleFontWeight,
          ).copyWith(
            fontStyle: titleFontStyle, // ✅ APPLY
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 20),

        /// 🖼 Image
        Image.asset(
          imagePath,
          height: 380,
          fit: BoxFit.contain,
        ),

        const SizedBox(height: 10),

        /// 📝 Subtitle
        Text(
          subtitle,
          style: AppStyle.subtitleStyle(
            color: subtitleColor,
            fontFamily: subtitleFontFamily,
          ).copyWith(
            fontSize: subtitleFontSize,
            fontWeight: subtitleFontWeight,
            fontStyle: subtitleFontStyle, // ✅ APPLY
          ),
          textAlign: TextAlign.center,
        ),

        const Spacer(),
      ],
    );
  }
}

/// 🔘 Dot Indicator
class _DotIndicator extends StatelessWidget {
  final bool isActive;
  const _DotIndicator({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isActive ? 8 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive
            ? AppStyle.primary
            : AppStyle.primaryLight.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}