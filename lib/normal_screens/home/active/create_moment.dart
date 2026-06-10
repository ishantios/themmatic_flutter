import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thematic_events/theme/app_input_field.dart';
import 'package:video_player/video_player.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/utils/snakebar_messenger.dart';
import 'package:thematic_events/theme/app_style.dart';

class CreateMomentScreen extends StatefulWidget {
  final File file;
  final bool isVideo;

  const CreateMomentScreen({
    super.key,
    required this.file,
    required this.isVideo,
  });

  @override
  State<CreateMomentScreen> createState() => _CreateMomentScreenState();
}
class _CreateMomentScreenState extends State<CreateMomentScreen> {
  final TextEditingController titleController = TextEditingController();

  File? selectedFile;
  bool isVideo = false;
  bool isLoading = false;

  VideoPlayerController? videoController;


  @override
  void initState() {
    super.initState();

    selectedFile = widget.file;
    isVideo = widget.isVideo;

    if (isVideo) {
      videoController = VideoPlayerController.file(selectedFile!)
        ..initialize().then((_) {
          setState(() {});
        });
    }
  }

  /// PICK IMAGE
  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      _clearVideo();
      setState(() {
        selectedFile = File(picked.path);
        isVideo = false;
      });
    }
  }

  /// PICK VIDEO
  Future<void> pickVideo() async {
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);

    if (picked != null) {
      _clearVideo();

      selectedFile = File(picked.path);
      isVideo = true;

      videoController = VideoPlayerController.file(selectedFile!)
        ..initialize().then((_) {
          setState(() {});
        });

      setState(() {});
    }
  }

  void _clearVideo() {
    videoController?.dispose();
    videoController = null;
  }

  /// CREATE POST
  Future<void> createPost() async {
    if (selectedFile == null) {
      AppSnackbar.show("Select media");
      return;
    }

    try {
      setState(() => isLoading = true);

      final mediaUrl = await AuthApi().uploadFile(selectedFile!);

      final res = await AuthApi().createMoment(
        title: titleController.text.trim(), // optional now ✅
        mediaUrl: mediaUrl,
      );

      setState(() => isLoading = false);

      if (res["status"] == true) {
        Navigator.pop(context);
        AppSnackbar.show("Post Created ✅");
      } else {
        AppSnackbar.show(res["message"]);
      }
    } catch (e) {
      setState(() => isLoading = false);
      AppSnackbar.show("Upload failed");
    }
  }

  @override
  void dispose() {
    _clearVideo();
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        // title:  Text("Create Moment", style: GoogleFonts.cormorant(
        //   fontSize: 22,
        //   fontWeight: FontWeight.w600,
        //   color: AppStyle.primary,
        // ),),
        backgroundColor: Colors.white,
        leading: IconButton(onPressed: () {
          Navigator.pop(context);
        }, icon: Icon(Icons.arrow_back,color: AppStyle.primary,)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [


            /// PREVIEW AREA
            if (selectedFile != null)
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                  ),
                  child: isVideo
                      ? videoController != null &&
                      videoController!.value.isInitialized
                      ? Stack(
                    alignment: Alignment.center,
                    children: [

                      /// VIDEO
                      AspectRatio(
                        aspectRatio:
                        videoController!.value.aspectRatio,
                        child: VideoPlayer(videoController!),
                      ),

                      /// PLAY / PAUSE BUTTON
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (videoController!.value.isPlaying) {
                              videoController!.pause();
                            } else {
                              videoController!.play();
                            }
                          });
                        },
                        child: Icon(
                          videoController!.value.isPlaying
                              ? Icons.pause_circle
                              : Icons.play_circle,
                          size: 70,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  )
                      : const Center(child: CircularProgressIndicator())
                      : Image.file(
                    selectedFile!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),



            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 35,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: AppStyle.primary
                        // gradient: AppStyle.primaryGradient,
                      ),
                      alignment: Alignment.center,
                      child:  Text(
                        'Pick Image',
                        style: GoogleFonts.cormorant(
                          color: AppStyle.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600, // semi-bold
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 35,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: AppStyle.primary
                        // gradient: AppStyle.primaryGradient,
                      ),
                      alignment: Alignment.center,
                      child:  Text(
                        'Pick Video',
                        style: GoogleFonts.cormorant(
                          color: AppStyle.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600, // semi-bold
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: titleController,
              maxLength: 20, // ✅ enables counter
              buildCounter: (
                  BuildContext context, {
                    required int currentLength,
                    required bool isFocused,
                    required int? maxLength,
                  }) {
                return Text(
                  "$currentLength/$maxLength",
                  style: GoogleFonts.cormorant(
                    fontSize: 12,
                    color: AppStyle.primary,
                  ),
                );
              },

              inputFormatters: [
                LengthLimitingTextInputFormatter(20),
                FilteringTextInputFormatter.allow(RegExp("[a-zA-Z ]")),
              ],

              style: GoogleFonts.cormorant(
                color: AppStyle.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),

              decoration: InputDecoration(
                hintText: "Enter Title",
                hintStyle: GoogleFonts.cormorant(
                  color: AppStyle.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),

                filled: true,
                fillColor: AppStyle.white,

                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 20,
                ),

                counterText: "", // ❌ removes default counter

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFFE0E0E0),
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFFE0E0E0),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: AppStyle.primary,
                    width: 1.2,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),




            /// CREATE BUTTON

            GestureDetector(
              onTap: isLoading ? null : createPost,
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: AppStyle.primaryGradient,
                ),
                alignment: Alignment.center,
                child:  isLoading ? const CircularProgressIndicator(color: Colors.white) : Text(
                  'Create Post',
                  style: GoogleFonts.cormorant(
                    color: AppStyle.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600, // semi-bold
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