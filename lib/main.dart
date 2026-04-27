import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tap/language/translations.dart';
import 'package:tap/providers/user_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/modules/profile/controllers/profile_controller.dart';
import 'package:tap/providers/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authService = Get.put(AuthService(), permanent: true);
  await authService.loadToken(); // 🔥 MOST IMPORTANT

  Get.put(ProfileController(), permanent: true);
  Get.put(UserController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Tap',
          initialRoute: AuthService.to.isLoggedIn
              ? Routes.BottomNavView
              : Routes.onboarding,
          getPages: AppPages.routes,
          translations: AppTranslations(),
          locale: const Locale('en', 'US'),
          fallbackLocale: const Locale('en', 'US'),
        );
      },
    );
  }
}