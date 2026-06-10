import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:record/record.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/chat_list_response.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:thematic_events/utils/snakebar_messenger.dart';
import 'package:video_player/video_player.dart';

import '../../theme/app_style.dart';


class ThematicExpertScreen extends StatefulWidget {
  final VoidCallback onSelectPlan;
  const ThematicExpertScreen({super.key,required this.onSelectPlan});

  @override
  State<ThematicExpertScreen> createState() => _ThematicExpertScreenState();
}

class _ThematicExpertScreenState extends State<ThematicExpertScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  List<ChatMessage> messages = [];
  int? userId;
  bool isLoading = true;
  File? selectedFile;
  bool isVideo = false;
  bool isAudio = false;
  final recorder = AudioRecorder();

  PusherChannelsFlutter pusher = PusherChannelsFlutter.getInstance();
  String? channelName;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    userId = await PrefService.getUserId();

    await fetchChats(); // initial load

    setupPusher(); // 🔥 REALTIME START
  }

  void setupPusher() async {
    int receiverId = 2; // ⚠️ replace with your expert/admin id

    final minId = userId! < receiverId ? userId! : receiverId;
    final maxId = userId! > receiverId ? userId! : receiverId;

    channelName = "chat.$minId.$maxId";

    await pusher.init(
      apiKey: "8e7631b411d20e95031b",
      cluster: "ap2",

      onConnectionStateChange: (currentState, previousState) {
        debugPrint("Pusher: $currentState");
      },

      onError: (message, code, exception) {
        debugPrint("Pusher Error: $message");
      },
    );

    await pusher.subscribe(
      channelName: channelName!,
        onEvent: (event) {
          if (event.eventName == "send-message") {
            final data = jsonDecode(event.data);

            final chat = ChatMessage.fromJson(data["chat"]);

            setState(() {
              final exists = messages.any((m) => m.id == chat.id);

              if (!exists) {
                messages.add(chat);
              }
            });

            _scrollToBottom();
          }
        }
    );

    await pusher.connect();
  }

  /// ✅ FETCH CHAT LIST
  Future<void> fetchChats() async {
    try {
      final model = await AuthApi().getChatList();

      setState(() {
        messages = model.data;
        isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() => isLoading = false);
    }
  }
  /// ✅ SEND MESSAGE

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();

    if (text.isEmpty && selectedFile == null) return;

    _messageController.clear();

    try {
      String? fileUrl;

      if (selectedFile != null) {
        fileUrl = await AuthApi().uploadFile(selectedFile!);
      }

      /// 🔥 INSTANT UI (optimistic update)
      final tempMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch, // temporary id
        senderId: userId!,
        receiverId: 2, // same as backend
        message: text,
        attachment: fileUrl,

        isClearedSender: false,
        isClearedReceiver: false,
        isRead: false,

        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      setState(() {
       // messages.add(tempMsg);
      });

      _scrollToBottom();

      await AuthApi().sendMessage(
        message: text,
        attachment: fileUrl,
      );

      setState(() {
        selectedFile = null;
        isVideo = false;
        isAudio = false;
      });

    } catch (e) {
      AppSnackbar.show("Message failed");
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        selectedFile = File(picked.path);
        isVideo = false;
        isAudio = false;
      });
    }
  }

  Future<void> pickVideo() async {
    final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        selectedFile = File(picked.path);
        isVideo = true;
        isAudio = false;
      });
    }
  }

  Future<void> startRecording() async {
    if (await recorder.hasPermission()) {
      final path =
          '/storage/emulated/0/Download/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await recorder.start(const RecordConfig(), path: path);
    }
  }

  Future<void> stopRecording() async {
    final filePath = await recorder.stop();

    if (filePath != null) {
      setState(() {
        selectedFile = File(filePath);
        isAudio = true;
        isVideo = false;
      });
    }
  }

  // Future<void> recordAudio() async {
  //   if (await recorder.hasPermission()) {
  //     final path = '/storage/emulated/0/Download/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
  //
  //     await recorder.start(
  //       const RecordConfig(),
  //       path: path,
  //     );
  //
  //
  //
  //     final filePath = await recorder.stop();
  //
  //     if (filePath != null) {
  //       setState(() {
  //         selectedFile = File(filePath);
  //         isAudio = true;
  //         isVideo = false;
  //       });
  //     }
  //   }
  // }

  bool isRecording = false;
  Duration recordDuration = Duration.zero;
  Timer? timer;

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() {
        recordDuration += Duration(seconds: 1);
      });
    });
  }

  void stopTimer() {
    timer?.cancel();
    recordDuration = Duration.zero;
  }



  @override
  void dispose() {
    pusher.unsubscribe(channelName: channelName!);
    pusher.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
      body: SafeArea(
        child: Column(
          children: [

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const SizedBox(width: 36),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Concierge',
                        style: AppTextStyles.txt(
                          22,
                          weight: FontWeight.w600,
                          color: dark
                              ? Colors.white
                              : AppStyle.black,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      // const Icon(
                      //   Icons.search,
                      //   size: 24,
                      //   color: AppStyle.primary,
                      // ),
                      // const SizedBox(width: 12),
                      InkWell(
                        onTap: () async {
                          final token = await PrefService.getToken();

                          if (token == null || token.isEmpty) {
                            AppSnackbar.show("Please login first");
                            return; // ✅ better than throw
                          } else {
                            widget.onSelectPlan(); // ✅ CALL the function
                          }
                        },
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: AppStyle.primary, width: 1.5),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Icon(Icons.add,
                              size: 18, color: AppStyle.primary),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 10),


            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];

                  /// ✅ CHECK SENDER
                  final isUser =
                      msg.senderId.toString() == userId.toString();

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(
                        maxWidth:
                        MediaQuery.of(context).size.width * 0.7,
                      ),
                      decoration: BoxDecoration(
                        color: isUser
                            ? AppStyle.primary
                            : (dark
                            ? const Color(0xFF1E1E1E)
                            : Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [

                          /// TEXT
                          if (msg.message.isNotEmpty)
                            Text(
                              msg.message,
                              style: AppTextStyles.txt(16,
                                color: isUser
                                    ? Colors.white
                                    : Colors.black,
                              ),
                            ),




                          if (msg.attachment != null && msg.attachment!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: _buildAttachment(msg.attachment!),
                            ),

                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            if (selectedFile != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF1E1E1E) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    /// IMAGE PREVIEW
                    if (!isVideo && !isAudio)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          selectedFile!,
                          height: 50,
                          width: 50,
                          fit: BoxFit.cover,
                        ),
                      ),

                    /// VIDEO ICON
                    if (isVideo)
                      const Icon(Icons.video_collection, size: 40),

                    /// AUDIO ICON
                    if (isAudio)
                      const Icon(Icons.mic, size: 40),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        isAudio
                            ? "Voice ready"
                            : isVideo
                            ? "Video ready"
                            : "Image ready",
                      ),
                    ),

                    /// REMOVE BUTTON
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          selectedFile = null;
                          isVideo = false;
                          isAudio = false;
                        });
                      },
                    )
                  ],
                ),
              ),


             Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment:  CrossAxisAlignment.end,
                children: [

                  /// INPUT BOX
                  Expanded(
                    child: Container(

                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: dark
                            ? const Color(0xFF1E1E1E)
                            : AppStyle.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: dark
                              ? Colors.grey.shade700
                              : const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment:  CrossAxisAlignment.end,
                        children: [



                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    builder: (_) {
                                      return Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ListTile(
                                            leading: Icon(Icons.image),
                                            title: Text("Image"),
                                            onTap: () {
                                              Navigator.pop(context);
                                              pickImage();
                                            },
                                          ),
                                          ListTile(
                                            leading: Icon(Icons.video_collection),
                                            title: Text("Video"),
                                            onTap: () {
                                              Navigator.pop(context);
                                              pickVideo();
                                            },
                                          ),
                                          // ListTile(
                                          //   leading: Icon(Icons.mic),
                                          //   title: Text("Voice"),
                                          //   onTap: () {
                                          //     Navigator.pop(context);
                                          //     recordAudio();
                                          //   },
                                          // ),
                                          ListTile(
                                            leading: Icon(Icons.mic),
                                            title: Text("Voice"),
                                            onTap: () async {
                                              Navigator.pop(context);

                                              await startRecording();
                                              startTimer();

                                              setState(() {
                                                isRecording = true;
                                              });
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                child: Icon(Icons.attach_file,color: AppStyle.primary,)),
                          ),



                          const SizedBox(width: 10),

                          /// ✏️ TEXT FIELD
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              cursorColor: AppStyle.primary,
                              minLines: 1,
                              maxLines: 5,
                              textInputAction: TextInputAction.newline,
                              keyboardType: TextInputType.multiline,
                              style: AppTextStyles.txt(
                                 16,
                                color: dark
                                    ? Colors.white
                                    : AppStyle.black,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Type message...',
                                hintStyle: GoogleFonts.cormorant(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),

                                /// ❌ REMOVE ALL BORDERS
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedErrorBorder: InputBorder.none,

                                isDense: false,
                                contentPadding: EdgeInsets.zero, // ✅ CENTER ALIGN
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  /// 🚀 SEND BUTTON
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppStyle.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            if (isRecording)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.mic, color: Colors.red),

                    const SizedBox(width: 10),

                    Text(
                      formatDuration(recordDuration),
                      style:  AppTextStyles.txt(16,weight: FontWeight.bold),
                    ),

                    const Spacer(),

                    IconButton(
                      icon: const Icon(Icons.stop, color: Colors.red),
                      onPressed: () async {
                        await stopRecording();
                        stopTimer();

                        setState(() {
                          isRecording = false;
                        });
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String formatDuration(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  Widget _buildAttachment(String url) {
    final lower = url.toLowerCase();

    if (lower.endsWith(".mp4") || lower.endsWith(".mov")) {
      return VideoBubble(url: url);
    }

    if (lower.endsWith(".mp3") || lower.endsWith(".m4a")) {
      return AudioBubble(url: url);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        height: 150,
        width: 150,
        fit: BoxFit.cover,
      ),
    );
  }
}



class VideoBubble extends StatefulWidget {
  final String url;

  const VideoBubble({super.key, required this.url});

  @override
  State<VideoBubble> createState() => _VideoBubbleState();
}

class _VideoBubbleState extends State<VideoBubble> {
  VideoPlayerController? controller;

  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: controller!.value.aspectRatio,
          child: VideoPlayer(controller!),
        ),
        GestureDetector(
          onTap: () {
            setState(() {
              controller!.value.isPlaying
                  ? controller!.pause()
                  : controller!.play();
            });
          },
          child: Icon(
            controller!.value.isPlaying
                ? Icons.pause_circle
                : Icons.play_circle,
            size: 60,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
class AudioBubble extends StatefulWidget {
  final String url;

  const AudioBubble({super.key, required this.url});

  @override
  State<AudioBubble> createState() => _AudioBubbleState();
}

class _AudioBubbleState extends State<AudioBubble> {
  final player = AudioPlayer();

  Duration duration = Duration.zero;
  Duration position = Duration.zero;

  bool isPlaying = false;

  @override
  void initState() {
    super.initState();

    /// total duration
    player.onDurationChanged.listen((d) {
      setState(() => duration = d);
    });

    /// current position
    player.onPositionChanged.listen((p) {
      setState(() => position = p);
    });

    /// when finished
    player.onPlayerComplete.listen((_) {
      setState(() {
        isPlaying = false;
        position = Duration.zero;
      });
    });
  }

  Future<void> toggle() async {
    if (isPlaying) {
      await player.pause();
    } else {
      await player.play(UrlSource(widget.url));
    }

    setState(() => isPlaying = !isPlaying);
  }

  String format(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          /// ▶️ PLAY BUTTON
          IconButton(
            icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
            onPressed: toggle,
          ),

          /// 📊 PROGRESS BAR
          Expanded(
            child: Slider(
              min: 0,
              max: duration.inSeconds.toDouble(),
              value: position.inSeconds
                  .clamp(0, duration.inSeconds)
                  .toDouble(),
              onChanged: (value) async {
                await player.seek(Duration(seconds: value.toInt()));
              },
            ),
          ),

          /// ⏱ TIME
          Text("${format(position)} / ${format(duration)}",  style: const TextStyle(fontWeight: FontWeight.bold,color: Colors.white),),
        ],
      ),
    );
  }
}

// class AudioBubble extends StatefulWidget {
//   final String url;
//
//   const AudioBubble({super.key, required this.url});
//
//   @override
//   State<AudioBubble> createState() => _AudioBubbleState();
// }
//
// class _AudioBubbleState extends State<AudioBubble> {
//   final player = AudioPlayer();
//   bool isPlaying = false;
//
//   void toggle() async {
//     if (isPlaying) {
//       await player.pause();
//     } else {
//       await player.play(UrlSource(widget.url));
//     }
//
//     setState(() {
//       isPlaying = !isPlaying;
//     });
//   }
//
//   @override
//   void dispose() {
//     player.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         IconButton(
//           icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
//           onPressed: toggle,
//         ),
//         const Text("Voice message"),
//       ],
//     );
//   }
// }

