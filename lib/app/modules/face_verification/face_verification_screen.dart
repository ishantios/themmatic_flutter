import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/auth_service.dart';
import 'face_detector_service.dart';
import 'camera_view.dart';

class FaceVerificationScreen extends StatefulWidget {
  const FaceVerificationScreen({super.key});

  @override
  State<FaceVerificationScreen> createState() => _FaceVerificationScreenState();
}

class _FaceVerificationScreenState extends State<FaceVerificationScreen> {
  final FaceDetectorService _service = FaceDetectorService();
  final AuthProvider _authProvider = AuthProvider();

  File? _uploadedImage;
  File? _cameraImage;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _service.loadModel();
  }

  // 📸 Capture First Image
  Future<void> _captureUploadedImage() async {
    try {
      final File? result = await Get.to(() => const CameraView());
      if (result != null) {
        setState(() => _uploadedImage = result);
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to capture image: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    }
  }

  // 📸 Capture Live Image
  Future<void> _capture() async {
    try {
      final File? result = await Get.to(() => const CameraView());
      if (result != null) {
        setState(() => _cameraImage = result);
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to capture image: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    }
  }

  // 🔍 VERIFY
  Future<void> _verify() async {
    if (_uploadedImage == null || _cameraImage == null) {
      Get.snackbar(
        "Missing Images",
        "Please capture both images",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade400,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final result1 = await _service.processImage(_uploadedImage!);
      final result2 = await _service.processImage(_cameraImage!);

      if (result1.hasError || result1.embedding == null) {
        Get.snackbar(
          "Error",
          result1.error ?? "Face not detected in first image",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
        );
        return;
      }

      if (result2.hasError || result2.embedding == null) {
        Get.snackbar(
          "Error",
          result2.error ?? "Face not detected in second image",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
        );
        return;
      }

      final match = _service.compareEmbeddings(
        result1.embedding!,
        result2.embedding!,
      );

      final double percentageScore = match.confidence * 100;

      if (match.matched && match.confidence >= 0.80) {
        // ✅ Hit photo-verification API
        final String authToken = AuthService.to.token.value;
        final ApiResponse apiResponse =
        await _authProvider.submitPhotoVerification(authToken);

        if (!apiResponse.success) {
          Get.snackbar(
            "Verification Failed",
            apiResponse.message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade400,
            colorText: Colors.white,
          );
          return;
        }

        // ✅ All good — go back with result
        Get.back(result: {
          'matched': true,
          'confidence': match.confidence,
          'similarityScore': match.similarityScore,
          'message': match.message,
        });
      } else {
        // ❌ Not matched
        Get.snackbar(
          "Not Matched ❌",
          "Similarity is ${percentageScore.toStringAsFixed(1)}%. Need 80% or above to verify.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        setState(() => _cameraImage = null);
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Verification failed: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 🔙 Back + Title
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Face Verification",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // 📸 Two camera capture cards
                Row(
                  children: [
                    Expanded(
                      child: _imageCard(
                        image: _uploadedImage,
                        label: "Capture Face",
                        icon: Icons.face_retouching_natural,
                        onTap: _captureUploadedImage,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _imageCard(
                        image: _cameraImage,
                        label: "Capture Face",
                        icon: Icons.face_retouching_natural,
                        onTap: _capture,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // 🔍 Verify Button
                GestureDetector(
                  onTap: _isProcessing ? null : _verify,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: (_uploadedImage != null && _cameraImage != null)
                          ? const Color(0xFFE07A5F)
                          : const Color(0xFFE07A5F).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(
                      child: _isProcessing
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        "Verify Now",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  "Tap the boxes to capture both images using camera",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🔧 Reusable Image Preview Card
  Widget _imageCard({
    required File? image,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: image != null
                ? const Color(0xFFE07A5F).withOpacity(0.6)
                : Colors.black26,
          ),
          color: Colors.grey.shade50,
        ),
        child: image == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.black45),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.black45,
                fontSize: 13,
              ),
            ),
          ],
        )
            : Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(
                image,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  "Tap to change",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}