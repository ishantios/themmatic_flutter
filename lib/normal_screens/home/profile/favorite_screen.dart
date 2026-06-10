import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/like_list_model.dart';
import 'package:thematic_events/data/models/moment_model.dart';
import 'package:thematic_events/data/models/save_list_model.dart';
import 'package:thematic_events/normal_screens/home/active/moments_screen.dart';
import 'package:thematic_events/theme/app_style.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:video_player/video_player.dart';

class MyFavouritesScreen extends StatefulWidget {
  final VoidCallback onBack;

   MyFavouritesScreen({super.key, required this.onBack});

  static const primary = Color(0xFFE85C73);
  static const bg = Color(0xFFF4ECEE);

  @override
  State<MyFavouritesScreen> createState() => _MyFavouritesScreenState();
}

class _MyFavouritesScreenState extends State<MyFavouritesScreen> {
  LikeMomentModel? likeMomentModel;
  bool isLoading = true;

  int currentIndex = 0;
  final PageController pageController = PageController();


  @override
  void initState() {
    super.initState();
    fetchLikeList();
  }


  Future<void> fetchLikeList() async {
    try {
      final res = await AuthApi().likeList();
      setState(() {
        likeMomentModel = res;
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
      backgroundColor: MyFavouritesScreen.bg,
      body: SafeArea(
        child: Column(
          children: [

            /// 🔝 HEADER
            Padding(
              padding:
              const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                    "My Favourites Moments",
                    style: AppTextStyles.heading()
                  ),
                ],
              ),
            ),

            /// 📜 LIST

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : likeMomentModel == null || likeMomentModel!.data.isEmpty
                  ? const Center(child: Text("No Data"))
                  : PageView.builder(
                controller: pageController,
                scrollDirection: Axis.vertical,
                onPageChanged: (index) {
                  setState(() {
                    currentIndex = index;
                  });
                },
                itemCount: likeMomentModel!.data.length,
                itemBuilder: (context, index) {
                  final item = likeMomentModel!.data[index].moment;

                  return LikeMomentCard(
                    moment: item,
                   // formatCount: 0,
                    isActive: index == currentIndex,
                    onRefresh: fetchLikeList,
                    //  onUpdate: (updatedMoment) {
                   //   setState(() {
                       // likeMomentModel!.data[index] = updatedMoment;
                   //   });
                  //  },
                  );
                },
              ),
            ),

            // Expanded(
            //   child: likeMomentModel == null? const Center(child: CircularProgressIndicator(),) :
            //   ListView.builder(
            //     padding:
            //     const EdgeInsets.symmetric(horizontal: 16),
            //     itemCount: likeMomentModel!.data.length,
            //     itemBuilder: (context, index) {
            //       final data = likeMomentModel!.data[index];
            //
            //       return _card(data , index);
            //     }
            //
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

}

class LikeMomentCard extends StatefulWidget {
  final Moment moment;
  final bool isActive;
  final VoidCallback onRefresh;

  const LikeMomentCard({
    required this.moment,
    required this.isActive,
    required this.onRefresh,
  });

  @override
  State<LikeMomentCard> createState() => LikeMomentCardState();
}

class LikeMomentCardState extends State<LikeMomentCard> {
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
  void didUpdateWidget(covariant LikeMomentCard oldWidget) {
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


  Future<void> likeMoment() async {
    if (widget.moment.isLiked) {
      _showMsg("Already liked ❤️");
      return;
    }

    try {
      await AuthApi().like(momentId: widget.moment.id);

      // _showMsg("Liked ❤️");

      widget.onRefresh(); // 🔥 REFRESH LIST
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

                    style: AppTextStyles.headingLarge(color: Colors.white),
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
                      style: AppTextStyles.caption(color: Colors.white),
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
              likeMoment();
             },
            child: const Icon( Icons.favorite, color: AppStyle.primary),
          ),
        ),
      );
  }
}

