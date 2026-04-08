import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:country_picker/country_picker.dart';
import '../../../../Model/auth_model.dart';
import '../../../../providers/auth_provider.dart';
import '../../../routes/app_pages.dart';

class CreateNumberController extends GetxController {
  final numberController = TextEditingController();
  final _authProvider = AuthProvider();

  RxString countryCode = "+91".obs;
  RxString countryFlag = "🇮🇳".obs;
  RxBool isChecked = false.obs;
  RxBool isNumberValid = false.obs;
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    numberController.addListener(() {
      isNumberValid.value = numberController.text.trim().length == 10;
      errorMessage.value = '';
    });
  }

  @override
  void onClose() {
    numberController.dispose();
    super.onClose();
  }

  void selectCountry(String code, String flag) {
    countryCode.value = "+$code";
    countryFlag.value = flag;
  }

  void openCountryPicker() {
    showCountryPicker(
      context: Get.context!,
      showPhoneCode: true,
      onSelect: (Country country) {
        selectCountry(country.phoneCode, country.flagEmoji);
      },
    );
  }

  String get _fullPhoneNumber {
    final code = countryCode.value.replaceAll('+', '');
    final number = numberController.text.trim();
    return '$code$number';
  }

  Future<void> requestOtp() async {
    if (!isChecked.value || !isNumberValid.value) return;

    // ── Show confirmation dialog first ────────────────────────────
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "We need to verify\nYour number",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        content: Text(
          "We need to make sure that ${countryCode.value} ${numberController.text.trim()} is your number.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 18,
            color: Color(0xFF525252),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              "Cancel",
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                color: Color(0xFF067AFF),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              "OK",
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                color: Color(0xFF067AFF),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (confirmed != true) return; // user pressed Cancel

    // ── Proceed with OTP ──────────────────────────────────────────
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _authProvider.sendOtp(_fullPhoneNumber);

      switch (response.statusCode) {
        case 200:
          print("API Working✅");
          if (response.success) {
            final auth = AuthModel.fromJson(response.data);
            if (auth.otpSent) {
              Get.toNamed(
                Routes.otp,
                arguments: {
                  'mobile': '${countryCode.value} ${numberController.text.trim()}',
                  'phone': _fullPhoneNumber,
                  'is_new_user': auth.isNewUser,
                },
              );
            } else {
              errorMessage.value = 'Failed to send OTP. Please try again.';
            }
          } else {
            errorMessage.value = response.message;
          }
          break;

        case 400:
          errorMessage.value = 'Invalid phone number format.';
          break;

        case 404:
          errorMessage.value = 'Service not found. Please try again later.';
          break;

        case 409:
          errorMessage.value = 'This number is already registered.';
          break;

        case 422:
          errorMessage.value = 'Please enter a valid phone number.';
          break;

        case 429:
          errorMessage.value = 'Too many requests. Please wait a moment.';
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
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}