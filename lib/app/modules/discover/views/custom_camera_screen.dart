import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_cropper/image_cropper.dart';
import 'package:path/path.dart' as p;
import 'package:video_compress/video_compress.dart';
import 'package:video_player/video_player.dart';
import 'package:http_parser/http_parser.dart';
import '../../../../providers/auth_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Entry-point helper
// ─────────────────────────────────────────────────────────────────────────────
Future<void> openCustomCamera({bool uploadAfterCapture = true}) async {
  final cameras = await availableCameras();
  if (cameras.isEmpty) {
    Get.snackbar('Camera', 'No camera found on this device.',
        snackPosition: SnackPosition.TOP);
    return;
  }
  await Get.to(
        () => CustomCameraScreen(
      cameras: cameras,
      uploadAfterCapture: uploadAfterCapture,
    ),
    fullscreenDialog: true,
    transition: Transition.fadeIn,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  CustomCameraScreen
// ─────────────────────────────────────────────────────────────────────────────
class CustomCameraScreen extends StatefulWidget {
  final List<CameraDescription> cameras;
  final bool uploadAfterCapture;

  const CustomCameraScreen({
    super.key,
    required this.cameras,
    this.uploadAfterCapture = true,
  });

  @override
  State<CustomCameraScreen> createState() => _CustomCameraScreenState();
}

class _CustomCameraScreenState extends State<CustomCameraScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  // ✅ FIX: Added WidgetsBindingObserver to handle app lifecycle changes

  late CameraController _cameraController;
  bool _isCameraReady = false;
  int _selectedCameraIndex = 0;

  bool _isVideoMode = false;
  bool _isRecording = false;

  FlashMode _flashMode = FlashMode.off;

  late AnimationController _captureAnimController;
  late Animation<double> _captureScaleAnim;

  Timer? _recordingTimer;
  int _recordingSeconds = 0;

  // Minimum seconds before allowing stop
  static const int _minRecordSeconds = 2;

  // ✅ FIX: Track foreground state to avoid re-init when not needed
  bool _isInForeground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // ✅ FIX: Register lifecycle observer
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _initCamera(_selectedCameraIndex);

    _captureAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _captureScaleAnim = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(
          parent: _captureAnimController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // ✅ FIX: Unregister observer
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _recordingTimer?.cancel();
    _captureAnimController.dispose();
    _safeDisposeCamera();
    super.dispose();
  }

  // ✅ FIX: Handle app lifecycle — release surface on pause, reattach on resume
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isCameraReady) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _isInForeground = false;
      _safeDisposeCamera(); // Release the surface
    } else if (state == AppLifecycleState.resumed && !_isInForeground) {
      _isInForeground = true;
      _initCamera(_selectedCameraIndex); // Reattach surface
    }
  }

  Future<void> _safeDisposeCamera() async {
    try {
      if (_isCameraReady) {
        if (_isRecording) {
          await _cameraController.stopVideoRecording();
          if (mounted) setState(() => _isRecording = false);
          _recordingTimer?.cancel();
        }
        await _cameraController.dispose();
      }
    } catch (e) {
      debugPrint('Camera dispose error (safe): $e');
    } finally {
      // ✅ FIX: Always reset _isCameraReady in finally so UI stays consistent
      if (mounted) setState(() => _isCameraReady = false);
    }
  }

  Future<void> _initCamera(int index) async {
    if (_isCameraReady) {
      try {
        await _cameraController.dispose();
      } catch (_) {}
    }
    if (mounted) setState(() => _isCameraReady = false);

    final controller = CameraController(
      widget.cameras[index],
      ResolutionPreset.medium,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _cameraController = controller;

    try {
      await controller.initialize();

      // ✅ FIX: Guard against widget disposal during async gap
      if (!mounted) {
        controller.dispose();
        return;
      }

      await controller.setFlashMode(_flashMode);
      setState(() => _isCameraReady = true);
    } on CameraException catch (e) {
      debugPrint('Camera init CameraException [${e.code}]: ${e.description}');
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  Future<void> _flipCamera() async {
    // ✅ FIX: Guard flip while recording to prevent surface corruption
    if (_isRecording) return;
    _selectedCameraIndex = (_selectedCameraIndex + 1) % widget.cameras.length;
    await _initCamera(_selectedCameraIndex);
  }

  Future<void> _toggleFlash() async {
    final modes = [FlashMode.off, FlashMode.auto, FlashMode.always];
    final next = modes[(modes.indexOf(_flashMode) + 1) % modes.length];
    setState(() => _flashMode = next);
    if (_isCameraReady) {
      try {
        await _cameraController.setFlashMode(next);
      } catch (e) {
        debugPrint('Flash toggle error: $e');
      }
    }
  }

  IconData get _flashIcon {
    switch (_flashMode) {
      case FlashMode.auto:
        return Icons.flash_auto_rounded;
      case FlashMode.always:
        return Icons.flash_on_rounded;
      default:
        return Icons.flash_off_rounded;
    }
  }

  Future<void> _takePhoto() async {
    if (!_isCameraReady) return;
    await _captureAnimController.forward();
    await _captureAnimController.reverse();
    try {
      final XFile photo = await _cameraController.takePicture();
      if (!mounted) return;
      await Get.to(
            () => StoryPreviewScreen(mediaFile: File(photo.path), isVideo: false),
        transition: Transition.fadeIn,
      );
    } catch (e) {
      debugPrint('Take photo error: $e');
    }
  }

  Future<void> _startRecording() async {
    if (!_isCameraReady || _isRecording) return;
    try {
      await _cameraController.startVideoRecording();
      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
      });
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _recordingSeconds++);
      });
    } catch (e) {
      debugPrint('Start recording error: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (!_isRecording) return;

    if (_recordingSeconds < _minRecordSeconds) {
      Get.snackbar(
        'Too Short',
        'Hold longer — record at least $_minRecordSeconds seconds.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    _recordingTimer?.cancel();
    try {
      final XFile video = await _cameraController.stopVideoRecording();
      if (mounted) setState(() => _isRecording = false);
      if (!mounted) return;
      await Get.to(
            () => StoryPreviewScreen(mediaFile: File(video.path), isVideo: true),
        transition: Transition.fadeIn,
      );
    } catch (e) {
      debugPrint('Stop recording error: $e');
      if (mounted) setState(() => _isRecording = false);
    }
  }

  String get _timerLabel {
    final m = (_recordingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_recordingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Camera preview ────────────────────────────────────────────────
          if (_isCameraReady)
          // ✅ FIX: Wrapped in LayoutBuilder + null-safe previewSize access
            LayoutBuilder(
              builder: (context, constraints) {
                final previewSize = _cameraController.value.previewSize;
                if (previewSize == null) {
                  return const Center(
                      child: CircularProgressIndicator(color: Colors.white));
                }
                return ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: previewSize.height,
                        height: previewSize.width,
                        child: CameraPreview(_cameraController),
                      ),
                    ),
                  ),
                );
              },
            )
          else
            const Center(
                child: CircularProgressIndicator(color: Colors.white)),

          // ── Top bar ───────────────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _TopIconButton(
                        icon: Icons.close_rounded, onTap: () => Get.back()),
                    if (_isRecording)
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7.w,
                              height: 7.w,
                              decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle),
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              _timerLabel,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    _TopIconButton(icon: _flashIcon, onTap: _toggleFlash),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom controls ───────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: 24.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isVideoMode &&
                        _isRecording &&
                        _recordingSeconds < _minRecordSeconds)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: Text(
                          'Hold for at least $_minRecordSeconds seconds...',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 12.sp),
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(width: 48.w),
                          _CaptureButton(
                            isVideoMode: _isVideoMode,
                            isRecording: _isRecording,
                            scaleAnim: _captureScaleAnim,
                            onTapPhoto: _takePhoto,
                            onStartRecord: _startRecording,
                            onStopRecord: _stopRecording,
                          ),
                          _TopIconButton(
                            icon: Icons.flip_camera_ios_rounded,
                            onTap: _flipCamera,
                            size: 28.sp,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    _ModeToggle(
                      isVideoMode: _isVideoMode,
                      onChanged: (video) {
                        if (_isRecording) return;
                        setState(() => _isVideoMode = video);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  StoryPreviewScreen
// ─────────────────────────────────────────────────────────────────────────────
class StoryPreviewScreen extends StatefulWidget {
  final File mediaFile;
  final bool isVideo;

  const StoryPreviewScreen({
    super.key,
    required this.mediaFile,
    required this.isVideo,
  });

  @override
  State<StoryPreviewScreen> createState() => _StoryPreviewScreenState();
}

class _StoryPreviewScreenState extends State<StoryPreviewScreen> {
  late File _currentFile;
  bool _isUploading = false;
  String _uploadStatus = 'Preparing...';

  // ── Video state ───────────────────────────────────────────────────────────
  VideoPlayerController? _videoController;
  bool _isMuted = false;
  bool _isVideoInitialized = false;
  bool _showControls = true;
  Timer? _hideControlsTimer;

  @override
  void initState() {
    super.initState();
    _currentFile = widget.mediaFile;
    if (widget.isVideo) _initVideoPlayer();
  }

  Future<void> _initVideoPlayer() async {
    final controller = VideoPlayerController.file(_currentFile);
    _videoController = controller;
    try {
      await controller.initialize();
      controller.setLooping(true);
      controller.setVolume(1.0);
      controller.play();
      if (mounted) setState(() => _isVideoInitialized = true);
      _startHideControlsTimer();
    } catch (e) {
      debugPrint('Video init error: $e');
    }
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _onVideoTap() {
    setState(() => _showControls = true);
    if (_videoController == null) return;
    if (_videoController!.value.isPlaying) {
      _videoController!.pause();
      _hideControlsTimer?.cancel();
    } else {
      _videoController!.play();
      _startHideControlsTimer();
    }
    setState(() {});
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    _videoController?.setVolume(_isMuted ? 0.0 : 1.0);
    setState(() => _showControls = true);
    _startHideControlsTimer();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _hideControlsTimer?.cancel();
    super.dispose();
  }

  Future<void> _cropImage() async {
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: _currentFile.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Story',
          toolbarColor: const Color(0xFF2F5D62),
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: const Color(0xFF2F5D62),
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
        ),
        IOSUiSettings(
          title: 'Crop Story',
          doneButtonTitle: 'Done',
          cancelButtonTitle: 'Back',
        ),
      ],
    );
    if (croppedFile != null && mounted) {
      setState(() => _currentFile = File(croppedFile.path));
    }
  }

  // ── Upload with compression ───────────────────────────────────────────────
  Future<void> _uploadStory() async {
    _videoController?.pause();

    final originalSize = await _currentFile.length();
    debugPrint(
        'Original size: ${(originalSize / 1024 / 1024).toStringAsFixed(2)} MB');

    setState(() {
      _isUploading = true;
      _uploadStatus =
      widget.isVideo ? 'Compressing video...' : 'Uploading story...';
    });

    File uploadFile = _currentFile;

    // ── Step 1: Compress video ────────────────────────────────────────────
    if (widget.isVideo) {
      try {
        final MediaInfo? info = await VideoCompress.compressVideo(
          _currentFile.path,
          quality: VideoQuality.LowQuality,
          deleteOrigin: false,
          includeAudio: true,
        );

        if (info?.file != null) {
          uploadFile = info!.file!;
          final newSize = await uploadFile.length();
          debugPrint(
              'Compressed size: ${(newSize / 1024 / 1024).toStringAsFixed(2)} MB');
        } else {
          debugPrint('Compression returned null — using original');
        }
      } catch (e) {
        debugPrint('Compression error — using original: $e');
      }

      if (mounted) setState(() => _uploadStatus = 'Uploading story...');
    }

    // ── Step 2: Upload ────────────────────────────────────────────────────
    try {
      final token = AuthService.to.token.value;
      final uri = Uri.parse('https://api.tapclub.in/api/stories/upload');

      final ext =
      p.extension(uploadFile.path).toLowerCase().replaceAll('.', '');

      final mimeType = switch (ext) {
        'mp4' => MediaType('video', 'mp4'),
        'mov' => MediaType('video', 'quicktime'),
        'webm' => MediaType('video', 'webm'),
        'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
        'png' => MediaType('image', 'png'),
        'webp' => MediaType('image', 'webp'),
        _ => MediaType('application', 'octet-stream'),
      };

      debugPrint('=== Uploading ext: $ext | mime: $mimeType ===');
      debugPrint(
          '=== Upload size: ${(await uploadFile.length() / 1024 / 1024).toStringAsFixed(2)} MB ===');

      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..headers['Accept'] = 'application/json'
        ..files.add(
          await http.MultipartFile.fromPath(
            'media',
            uploadFile.path,
            contentType: mimeType,
          ),
        );

      final client = http.Client();
      try {
        final streamed =
        await client.send(request).timeout(const Duration(minutes: 3));

        final response = await http.Response.fromStream(streamed);

        debugPrint('Upload status: ${response.statusCode}');
        debugPrint('Upload body:   ${response.body}');

        if (!mounted) return;

        final bool success =
            response.statusCode == 200 || response.statusCode == 201;

        // ✅ FIX: Pop StoryPreviewScreen first, then wait for camera to
        // cleanly release its buffers before popping CustomCameraScreen.
        Get.back(); // pop StoryPreviewScreen

        await Future.delayed(const Duration(milliseconds: 400));

        // Only pop camera screen if it's still in the stack
        if (Get.currentRoute != '/CustomCameraScreen') {
          // already gone, skip
        } else {
          Get.back(); // pop CustomCameraScreen
        }

        if (success) {
          Get.snackbar(
            'Uploaded!',
            'Your story has been posted.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xFF2F5D62),
            colorText: Colors.white,
            icon: const Icon(Icons.check_circle, color: Colors.white),
            duration: const Duration(seconds: 3),
          );
        } else {
          Get.snackbar(
            'Upload Failed',
            'Server error ${response.statusCode}. Try again.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
            icon: const Icon(Icons.error_outline, color: Colors.white),
            duration: const Duration(seconds: 3),
          );
        }
      } finally {
        client.close();

        // ✅ FIX: Clean up compressed temp file
        if (widget.isVideo && uploadFile.path != _currentFile.path) {
          try {
            await uploadFile.delete();
          } catch (_) {}
        }

        // ✅ FIX: Do NOT await deleteAllCache — kotlin.Unit bug fix
        // Calling await causes "Unsupported value: kotlin.Unit" crash.
        try {
          VideoCompress.deleteAllCache(); // no await intentionally
        } catch (_) {}
      }
    } catch (e, stack) {
      debugPrint('Upload error: $e');
      debugPrint('Stack: $stack');
      if (mounted) {
        setState(() => _isUploading = false);
        Get.snackbar(
          'Error',
          'Upload failed. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Media ─────────────────────────────────────────────────────────
          widget.isVideo ? _buildVideoPlayer() : _buildImagePreview(),

          // ── Top bar ───────────────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding:
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _TopIconButton(
                      icon: Icons.arrow_back_ios,
                      onTap: () => Get.back(),
                    ),
                    Row(
                      children: [
                        if (widget.isVideo) ...[
                          _TopIconButton(
                            icon: _isMuted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            onTap: _toggleMute,
                          ),
                          SizedBox(width: 10.w),
                        ],
                        if (!widget.isVideo)
                          _TopIconButton(
                            icon: Icons.crop_rounded,
                            onTap: _isUploading ? () {} : _cropImage,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Uploading overlay ─────────────────────────────────────────────
          if (_isUploading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16.h),
                    Text(
                      _uploadStatus,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),

          // ── Bottom buttons ────────────────────────────────────────────────
          if (!_isUploading)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding:
                  EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                  child: Row(
                    children: [
                      // Retake
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          width: 52.w,
                          height: 52.w,
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white54, width: 1.5.w),
                          ),
                          child: Icon(Icons.refresh_rounded,
                              color: Colors.white, size: 24.sp),
                        ),
                      ),
                      const Spacer(),
                      // Upload
                      GestureDetector(
                        onTap: _uploadStory,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 28.w, vertical: 14.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2F5D62),
                            borderRadius: BorderRadius.circular(30.r),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2F5D62)
                                    .withOpacity(0.45),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Upload Story',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4),
                              ),
                              SizedBox(width: 8.w),
                              Icon(Icons.send_rounded,
                                  color: Colors.white, size: 18.sp),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Image.file(
      _currentFile,
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
    );
  }

  Widget _buildVideoPlayer() {
    if (!_isVideoInitialized || _videoController == null) {
      return const Center(
          child: CircularProgressIndicator(color: Colors.white));
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onVideoTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: VideoPlayer(_videoController!),
            ),
          ),

          // Play/Pause icon
          AnimatedOpacity(
            opacity: _showControls ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: Center(
              child: Container(
                width: 64.w,
                height: 64.w,
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _videoController!.value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 36.sp,
                ),
              ),
            ),
          ),

          // Progress bar
          Positioned(
            bottom: 90.h,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: _VideoProgressBar(controller: _videoController!),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Video progress bar
// ─────────────────────────────────────────────────────────────────────────────
class _VideoProgressBar extends StatefulWidget {
  final VideoPlayerController controller;
  const _VideoProgressBar({required this.controller});

  @override
  State<_VideoProgressBar> createState() => _VideoProgressBarState();
}

class _VideoProgressBarState extends State<_VideoProgressBar> {
  late VoidCallback _listener;

  @override
  void initState() {
    super.initState();
    _listener = () {
      if (mounted) setState(() {});
    };
    widget.controller.addListener(_listener);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_listener);
    super.dispose();
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.controller.value.duration;
    final pos = widget.controller.value.position;
    final progress = total.inMilliseconds > 0
        ? (pos.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_format(pos),
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500)),
              Text(_format(total),
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 3.h,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7.r),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 14.r),
            activeTrackColor: const Color(0xFF2F5D62),
            inactiveTrackColor: Colors.white30,
            thumbColor: Colors.white,
            overlayColor: const Color(0xFF2F5D62).withOpacity(0.3),
          ),
          child: Slider(
            value: progress.toDouble(),
            onChanged: (val) {
              final newPos = Duration(
                  milliseconds: (val * total.inMilliseconds).toInt());
              widget.controller.seekTo(newPos);
            },
            onChangeStart: (_) => widget.controller.pause(),
            onChangeEnd: (_) => widget.controller.play(),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Shared small widgets
// ─────────────────────────────────────────────────────────────────────────────
class _TopIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double? size;

  const _TopIconButton({required this.icon, required this.onTap, this.size});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38.w,
        height: 38.w,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.40),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: size ?? 22.sp),
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  final bool isVideoMode;
  final bool isRecording;
  final Animation<double> scaleAnim;
  final VoidCallback onTapPhoto;
  final VoidCallback onStartRecord;
  final VoidCallback onStopRecord;

  const _CaptureButton({
    required this.isVideoMode,
    required this.isRecording,
    required this.scaleAnim,
    required this.onTapPhoto,
    required this.onStartRecord,
    required this.onStopRecord,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isVideoMode
          ? (isRecording ? onStopRecord : onStartRecord)
          : onTapPhoto,
      onLongPressStart: isVideoMode ? (_) => onStartRecord() : null,
      onLongPressEnd: isVideoMode ? (_) => onStopRecord() : null,
      child: ScaleTransition(
        scale: scaleAnim,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4.w),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isRecording ? 34.w : 62.w,
              height: isRecording ? 34.w : 62.w,
              decoration: BoxDecoration(
                color: isVideoMode
                    ? (isRecording ? Colors.red : Colors.red.shade400)
                    : Colors.white,
                borderRadius:
                BorderRadius.circular(isRecording ? 8.r : 31.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final bool isVideoMode;
  final ValueChanged<bool> onChanged;

  const _ModeToggle({required this.isVideoMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ModeLabel(
            label: 'Photo',
            selected: !isVideoMode,
            onTap: () => onChanged(false)),
        SizedBox(width: 28.w),
        _ModeLabel(
            label: 'Video',
            selected: isVideoMode,
            onTap: () => onChanged(true)),
      ],
    );
  }
}

class _ModeLabel extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeLabel(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 180),
        style: TextStyle(
          fontSize: selected ? 16.sp : 14.sp,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          color: selected ? Colors.white : Colors.white54,
          letterSpacing: 0.5,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            SizedBox(height: 4.h),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: selected ? 20.w : 0,
              height: 2.5.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}