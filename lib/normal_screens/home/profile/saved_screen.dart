import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/moment_model.dart';
import 'package:thematic_events/data/models/save_list_model.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:video_player/video_player.dart';
import '../../../theme/app_style.dart';
import 'favorite_screen.dart';

class SavedScreen extends StatefulWidget {
  final VoidCallback onBack;

  SavedScreen({super.key, required this.onBack});

  static const primary = AppStyle.primary;
  static const bg = Colors.white;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  SaveMomentModel? saveMomentModel;
  bool isLoading = true;

  int currentIndex = 0;
  final PageController pageController = PageController();

  @override
  void initState() {
    super.initState();
    fetchSaveList();
  }


  Future<void> fetchSaveList() async {
    try {
      final res = await AuthApi().saveList();
      setState(() {
        saveMomentModel = res;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint(e.toString());
    }
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SavedScreen.bg,
      body: SafeArea(
        child: Column(
          children: [

            /// 🔝 HEADER
            Padding(
              padding:
              const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onBack,
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.black,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "My Saved Moments",
                    style: AppTextStyles.heading(),

                  ),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : saveMomentModel == null || saveMomentModel!.data.isEmpty
                  ? const Center(child: Text("No Data"))
                  : PageView.builder(
                controller: pageController,
                scrollDirection: Axis.vertical,
                onPageChanged: (index) {
                  setState(() {
                    currentIndex = index;
                  });
                },
                itemCount: saveMomentModel!.data.length,
                itemBuilder: (context, index) {
                  final item = saveMomentModel!.data[index].moment;

                  return SaveMomentCard(
                    moment: item,
                    isActive: index == currentIndex,
                    onRefresh: fetchSaveList,

                  );
                },
              ),
            ),


          ],
        ),
      ),
    );
  }

  /// 🔥 CARD

}

class SaveMomentCard extends StatefulWidget {
  final Moment moment;
  final bool isActive;
  final VoidCallback onRefresh;

  const SaveMomentCard({
    required this.moment,
    required this.isActive,
    required this.onRefresh,
  });

  @override
  State<SaveMomentCard> createState() => SaveMomentCardState();
}

class SaveMomentCardState extends State<SaveMomentCard> {
  VideoPlayerController? _controller;



  @override
  void initState() {
    super.initState();
    if (_isVideo(widget.moment.media)) {
      _controller = VideoPlayerController.network(widget.moment.media!)
        ..initialize().then((_) {
          _controller!.setLooping(true);
          if (widget.isActive) {
            _controller!.play();
          }
          setState(() {});
        });
    }
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  void didUpdateWidget(covariant SaveMomentCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_controller != null && _controller!.value.isInitialized) {
      if (widget.isActive) {
        _controller!.play();
      } else {
        _controller!.pause();
      }
    }
  }

  bool _isVideo(String? url) {
    if (url == null) return false;
    return url.endsWith(".mp4") || url.endsWith(".mov") || url.endsWith(".mkv");
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }


  Future<void> saveMoment() async {
    if (widget.moment.isSaved) {
      _showMsg("Already saved 📌");
      return;
    }

    try {
      await AuthApi().save(momentId: widget.moment.id);

      widget.onRefresh();

    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.moment.media;

    return
      Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            /// MEDIA
            media != null && _isVideo(media)
                ? (_controller != null && _controller!.value.isInitialized
                ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.size.width,
                  height: _controller!.value.size.height,
                  child: VideoPlayer(_controller!),
                ),
              ),
            )
                : Container(color: Colors.black))
                : CachedNetworkImage(
              imageUrl: media!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),

            /// GRADIENT
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            /// TEXT
            Positioned(
              left: 16,
              right: 80,
              bottom: 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.moment.title,
                    style: AppTextStyles.title(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppStyle.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      "Used in ${widget.moment.usedInWeddingsCount} weddings",
                      style: AppTextStyles.subtitle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),



          ],
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: FloatingActionButton.small(
            backgroundColor: AppStyle.white,
            onPressed: () async {
              saveMoment();
            },
            child: const Icon( Icons.bookmark, color: AppStyle.primary),
          ),
        ),
      );
  }
}