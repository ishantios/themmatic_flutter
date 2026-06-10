import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/utils/snakebar_messenger.dart';
import 'normal_screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Allow runtime font fetching
  GoogleFonts.config.allowRuntimeFetching = true;

  // Preload EB Garamond to avoid flicker
  await GoogleFonts.pendingFonts([
    GoogleFonts.ebGaramond(),
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const ThematicEventsApp());
}

class ThematicEventsApp extends StatelessWidget {
  const ThematicEventsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ebGaramondTextTheme = GoogleFonts.ebGaramondTextTheme(
      const TextTheme(
        displayLarge: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w400,
          color: Color(0xFF1A1A1A),
          letterSpacing: 3.0,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w400,
          color: Color(0xFF1A1A1A),
          letterSpacing: 2.0,
        ),
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1A1A1A),
          letterSpacing: 1.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w400,
          color: Color(0xFF1A1A1A),
          letterSpacing: 1.0,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: Color(0xFF4A4A4A),
          letterSpacing: 0.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: Color(0xFF6A6A6A),
        ),
      ),
    );

    return ScreenUtilInit(
      // Set this to your own phone's logical screen size
      // Run: print(MediaQuery.of(context).size) on your device to get exact values
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: false,
      builder: (context, child) {
        return MaterialApp(
          title: 'Thematic Events',
          debugShowCheckedModeBanner: false,

          // ── Disable system font scaling globally ──
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.noScaling,
              ),
              child: child!,
            );
          },

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFC9A84C),
              secondary: Color(0xFF1A1A1A),
              surface: Color(0xFFFDF8F4),
              onPrimary: Colors.white,
              onSecondary: Colors.white,
            ),
            textTheme: ebGaramondTextTheme,
            scaffoldBackgroundColor: const Color(0xFFFDF8F4),

            appBarTheme: AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
              titleTextStyle: GoogleFonts.ebGaramond(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1A1A),
                letterSpacing: 2.0,
              ),
            ),

            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC9A84C),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                textStyle: GoogleFonts.ebGaramond(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2.5,
                ),
              ),
            ),

            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1A1A1A),
                minimumSize: const Size(double.infinity, 54),
                side: const BorderSide(color: Color(0xFF1A1A1A), width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                textStyle: GoogleFonts.ebGaramond(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 2.5,
                ),
              ),
            ),

            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white.withOpacity(0.6),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: Color(0xFFD4B896), width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: Color(0xFFD4B896), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: Color(0xFFC9A84C), width: 1.5),
              ),
              labelStyle: GoogleFonts.ebGaramond(
                fontSize: 14,
                color: const Color(0xFF8A8A8A),
              ),
              hintStyle: GoogleFonts.ebGaramond(
                fontSize: 14,
                color: const Color(0xFFAAAAAA),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
          scaffoldMessengerKey: AppSnackbar.messengerKey,
          home: child,
        );
      },
      child: const SplashScreen(),
    );
  }
}