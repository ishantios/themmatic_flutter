import 'dart:async';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../Model/otp_verify_model.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/auth_service.dart';
import '../../../../providers/user_controller.dart';
import '../../../routes/app_pages.dart';
import '../../profile/controllers/profile_controller.dart';

class OtpController extends GetxController {
  final _authProvider = AuthProvider();

  var mobileNumber = "".obs;
  var rawPhone = "".obs;
  var seconds = 59.obs;
  var isOtpComplete = false.obs;
  var isLoading = false.obs;
  var isResending = false.obs;
  var errorMessage = ''.obs;

  Timer? _timer;

  final List<TextEditingController> otpControllers =
  List.generate(6, (_) => TextEditingController());

  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void onInit() {
    super.onInit();
    _readArgs();
    startTimer();
    for (var c in otpControllers) {
      c.addListener(_checkOtpCompletion);
    }
  }

  @override
  void onReady() {
    super.onReady();
    _readArgs();
  }

  @override
  void onClose() {
    for (var c in otpControllers) {
      c.removeListener(_checkOtpCompletion);
      c.dispose();
    }
    for (var f in focusNodes) {
      f.dispose();
    }
    _timer?.cancel();
    super.onClose();
  }

  RxBool isNewUser = false.obs;

  void _readArgs() {
    final args = Get.arguments;
    if (args == null) return;

    final displayNumber = args['mobile'] as String? ?? '';
    final phone = args['phone'] as String? ?? '';
    final newUser = args['is_new_user'] as bool? ?? false;

    isNewUser.value = newUser;

    if (displayNumber != mobileNumber.value) {
      mobileNumber.value = displayNumber;
      rawPhone.value = phone;
      clearOtp();
      startTimer();
    } else {
      mobileNumber.value = displayNumber;
      rawPhone.value = phone;
    }
  }

  void _checkOtpCompletion() {
    isOtpComplete.value = otpControllers.every((c) => c.text.isNotEmpty);
    if (isOtpComplete.value) errorMessage.value = '';
  }

  void onOtpChange(String value, int index) {
    errorMessage.value = '';
    if (value.isNotEmpty) {
      if (index < 5) {
        focusNodes[index + 1].requestFocus();
      } else {
        focusNodes[index].unfocus();
      }
    } else {
      if (index > 0) focusNodes[index - 1].requestFocus();
    }
  }

  // 👇 added: called when backspace pressed on an already-empty box
  void onBackspace(int index) {
    if (index > 0) {
      otpControllers[index - 1].clear();
      focusNodes[index - 1].requestFocus();
    }
  }

  String getOtp() => otpControllers.map((e) => e.text).join();

  void clearOtp() {
    for (var c in otpControllers) {
      c.text = '';
    }
    isOtpComplete.value = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (focusNodes[0].canRequestFocus) focusNodes[0].requestFocus();
    });
  }

  void startTimer() {
    _timer?.cancel();
    seconds.value = 59;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (seconds.value > 0) {
        seconds.value--;
      } else {
        timer.cancel();
      }
    });
  }

  // ── Resend OTP ────────────────────────────────────────────────
  Future<void> resendOtp() async {
    if (seconds.value > 0 || isResending.value) return;

    isResending.value = true;
    errorMessage.value = '';

    try {
      final response = await _authProvider.resendOtp(rawPhone.value);

      if (response.statusCode == 200 && response.success) {
        print("API Working✅");
        clearOtp();
        startTimer();
        Get.snackbar(
          "OTP Resent",
          response.message.isNotEmpty
              ? response.message
              : "A new OTP has been sent to ${mobileNumber.value}",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF2F5D62),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      } else {
        switch (response.statusCode) {
          case 400:
            errorMessage.value = 'Invalid phone number.';
            break;
          case 404:
            errorMessage.value = 'Phone number not found.';
            break;
          case 429:
            errorMessage.value = 'Too many attempts. Please wait and try again.';
            break;
          case 500:
          case 502:
          case 503:
            errorMessage.value = 'Server error. Please try again later.';
            break;
          default:
            errorMessage.value = response.message.isNotEmpty
                ? response.message
                : 'Failed to resend OTP. Please try again.';
        }
      }
    } on SocketException {
      errorMessage.value = 'No internet connection.';
    } on TimeoutException {
      errorMessage.value = 'Request timed out. Please try again.';
    } catch (e, stackTrace) {
      print("ERROR 👉 $e");
      print("STACK 👉 $stackTrace");
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isResending.value = false;
    }
  }

  Future<Map<String, String>> _getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final android = await deviceInfo.androidInfo;
      return {
        'device_id': android.id,
        'device_type': 'android',
      };
    } else if (Platform.isIOS) {
      final ios = await deviceInfo.iosInfo;
      return {
        'device_id': ios.identifierForVendor ?? '',
        'device_type': 'ios',
      };
    }
    return {'device_id': '', 'device_type': 'unknown'};
  }

  // ── Submit OTP ────────────────────────────────────────────────
  Future<void> submitOtp() async {
    final otp = getOtp();
    if (otp.length < 6) {
      errorMessage.value = 'Please enter the complete 6-digit OTP.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final deviceInfo = await _getDeviceInfo();
      final response = await _authProvider.verifyOtp(
        phone: rawPhone.value,
        otp: otp,
        deviceId: deviceInfo['device_id']!,
        deviceType: deviceInfo['device_type']!,
      );

      switch (response.statusCode) {
        case 200:
          print("API Working✅");
          if (response.success) {
            final data = OtpVerifyModel.fromJson(response.data);
            Get.put(data, permanent: true);

            await AuthService.to.setToken(data.token);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('token', data.token);

            final profileResponse = await _authProvider.getProfile(data.token);

            if (profileResponse.statusCode == 200 && profileResponse.success) {
              print("Profile fetched ✅");
              print("USER DATA 👉 ${profileResponse.data}");

              // ── Save userId to AuthService ──────────────────────
              await AuthService.to.setUserId(
                profileResponse.data['id']?.toString() ?? '',
              );
              print("=== userId set: ${AuthService.to.userId.value} ===");

              // ── Save photo_verified status ──────────────────────
              // ✅ KEY FIX: read photo_verified from profile response
              final bool isPhotoVerified =
                  profileResponse.data['photo_verified'] == true;

              // ✅ Always delete old one first, then create fresh
              if (Get.isRegistered<ProfileController>()) {
                Get.delete<ProfileController>(force: true);
              }
              final profileController =
              Get.put(ProfileController(), permanent: true);
              profileController.mapFromJson(profileResponse.data);

              // ✅ Set isVerified AFTER mapFromJson so it doesn't get overwritten
              profileController.isVerified.value = isPhotoVerified;
              print("=== photo_verified: $isPhotoVerified ===");

              UserController.to.setUser(profileResponse.data);

              if (data.isNewUser) {
                Get.offAllNamed(Routes.intro);
              } else {
                Get.offAllNamed(Routes.allow);
              }
            } else {
              errorMessage.value = "Failed to load profile.";
            }
          } else {
            errorMessage.value = response.message;
          }
          break;

        case 400:
          errorMessage.value = 'Invalid OTP.';
          break;

        case 401:
          errorMessage.value = 'Incorrect OTP. Please try again.';
          break;

        case 404:
          errorMessage.value = 'OTP expired. Please request a new one.';
          break;

        case 410:
          errorMessage.value = 'OTP has expired. Tap Resend to get a new one.';
          break;

        case 422:
          errorMessage.value = 'Invalid input. Please check and try again.';
          break;

        case 429:
          errorMessage.value = 'Too many attempts. Please wait and try again.';
          break;

        case 500:
        case 502:
        case 503:
          errorMessage.value = 'Server error. Please try again later.';
          break;

        default:
          errorMessage.value = response.message;
      }
    } on SocketException {
      errorMessage.value = 'No internet connection.';
    } on TimeoutException {
      errorMessage.value = 'Request timed out. Please try again.';
    } catch (e, stackTrace) {
      print("ERROR 👉 $e");
      print("STACK 👉 $stackTrace");
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}