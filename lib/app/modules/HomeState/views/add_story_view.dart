import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constant/styles.dart';
import '../controllers/home_state_controller.dart';

class AddStoryView extends GetView<HomeStateController> {
  const AddStoryView({super.key});

  final List<Map<String, dynamic>> _images = const [
    {'path': 'assets/image/nagarjun.jpg', 'tall': true},
    {'path': 'assets/image/kartik.jpg', 'tall': true},
    {'path': 'assets/image/imraan.jpg', 'tall': true},
    {'path': 'assets/image/event1.jpg', 'tall': false},
    {'path': 'assets/image/event2.jpg', 'tall': false},
    {'path': 'assets/image/event3.jpg', 'tall': false},
  ];

  void _openFullScreen(BuildContext context, String imagePath) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, __, ___) => _FullScreenImageView(imagePath: imagePath),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 56.w,
        titleSpacing: -20,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_ios, color: Colors.black),
        ),
        title: Text(
          "Gallery",
          style: PopSemiBol.copyWith(fontSize: 20.sp, color: Colors.black),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(2.r),
          child: _buildStaggeredGrid(context),
        ),
      ),
    );
  }

  Widget _buildStaggeredGrid(BuildContext context) {
    final col1 = [_images[0], _images[3]];
    final col2 = [_images[1], _images[4]];
    final col3 = [_images[2], _images[5]];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildColumn(context, col1)),
        SizedBox(width: 2.w),
        Expanded(child: _buildColumn(context, col2)),
        SizedBox(width: 2.w),
        Expanded(child: _buildColumn(context, col3)),
      ],
    );
  }

  Widget _buildColumn(BuildContext context, List<Map<String, dynamic>> items) {
    return Column(
      children: items.map((item) {
        final path = item['path'] as String;
        return Padding(
          padding: EdgeInsets.only(bottom: 2.h),
          child: GestureDetector(
            onTap: () => _openFullScreen(context, path),
            child: ClipRRect(
              borderRadius: BorderRadius.zero,
              child: SizedBox(
                height: 200.h,
                width: double.infinity,
                child: Image.asset(path, fit: BoxFit.cover),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Full Screen Image Viewer ──────────────────────────────────────────────────

class _FullScreenImageView extends StatefulWidget {
  final String imagePath;
  const _FullScreenImageView({required this.imagePath});

  @override
  State<_FullScreenImageView> createState() => _FullScreenImageViewState();
}

class _FullScreenImageViewState extends State<_FullScreenImageView> {
  final TransformationController _transformationController =
  TransformationController();

  @override
  void initState() {
    super.initState();
    // Hide status bar for true full screen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    // Restore status bar on exit
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _transformationController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Zoomable image fills entire screen ──────────────────────
          Positioned.fill(
            child: GestureDetector(
              onDoubleTap: () {
                // Double-tap: zoom in to 2.5× or reset if already zoomed
                final isIdentity =
                    _transformationController.value == Matrix4.identity();
                if (isIdentity) {
                  final size = MediaQuery.of(context).size;
                  final x = size.width / 2;
                  final y = size.height / 2;
                  _transformationController.value = Matrix4.identity()
                    ..translate(-x * 1.5, -y * 1.5)
                    ..scale(2.5);
                } else {
                  _resetZoom();
                }
              },
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: 1.0,
                maxScale: 5.0,
                child: Center(
                  child: Image.asset(
                    widget.imagePath,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
            ),
          ),

          // ── Close button ─────────────────────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}