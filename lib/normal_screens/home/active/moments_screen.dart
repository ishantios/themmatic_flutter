import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/models/component_model.dart';
import 'package:thematic_events/data/models/moment_model.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/utils/app_textstyle.dart';
import 'package:thematic_events/utils/snakebar_messenger.dart';
import 'package:video_player/video_player.dart';

import '../../../theme/app_style.dart';
import 'create_moment.dart';

class MomentsScreen extends StatefulWidget {
  final VoidCallback onSelectPlan;
  const MomentsScreen({super.key, required this.onSelectPlan});

  @override
  State<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends State<MomentsScreen> {
  MomentModel? momentModel;
  ComponentModel? componentModel;
  bool isLoading = true;

  int currentIndex = 0;
  final PageController pageController = PageController();

  int currentPage = 1;
  bool isPaginationLoading = false;
  bool hasMore = true;

  final ScrollController scrollController = ScrollController();

  List<Moment> moments = [];

  @override
  void initState() {
    super.initState();
    fetchMoments();

    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200 &&
          !isPaginationLoading &&
          hasMore) {
        fetchMoments(isLoadMore: true);
      }
    });
    fetchComponent();
  }

  Future<void> fetchMoments({bool isLoadMore = false}) async {
    try {
      if (isLoadMore) {
        isPaginationLoading = true;
      } else {
        isLoading = true;
      }

      setState(() {});

      final res = await AuthApi().moment(page: currentPage);

      if (res.data.data.isEmpty) {
        hasMore = false;
      } else {
        moments.addAll(res.data.data);
        currentPage++;
      }

      momentModel = res;
    } catch (e) {
      debugPrint(e.toString());
    }

    isLoading = false;
    isPaginationLoading = false;

    setState(() {});
  }

  Future<void> fetchComponent() async {
    try {
      final res = await AuthApi().componetList();
      setState(() {
        componentModel = res;
      });
    } catch (e) {}
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(0)}k';
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const SizedBox(width: 36),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Moments',
                          style: AppTextStyles.heading(color: AppStyle.primary)
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      final token = await PrefService.getToken();

                      if (token == null || token.isEmpty) {
                        AppSnackbar.show("Please login first");
                        return;
                      } else {
                        widget.onSelectPlan();
                      }
                    },
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppStyle.primary, width: 1.5),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(Icons.add, size: 18, color: AppStyle.primary),
                    ),
                  )
                ],
              ),
            ),

            /// BODY
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : momentModel == null || momentModel!.data.data.isEmpty
                  ? const Center(child: Text("No Data"))
                  : PageView.builder(
                controller: pageController,
                scrollDirection: Axis.vertical,
                // onPageChanged: (index) {
                //   setState(() {
                //     currentIndex = index;
                //   });
                // },
                onPageChanged: (index) {
                  setState(() {
                    currentIndex = index;
                  });

                  if (index >= moments.length - 2 &&
                      !isPaginationLoading &&
                      hasMore) {
                    fetchMoments(isLoadMore: true);
                  }
                },
                itemCount: moments.length,
                itemBuilder: (context, index) {
                  final item = moments[index];

                  return _MomentCard(
                    moment: item,
                    formatCount: _formatCount,
                    isActive: index == currentIndex,
                    onUpdate: (updatedMoment) {
                      setState(() {
                        moments[index] = updatedMoment;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: FloatingActionButton.small(
          backgroundColor: AppStyle.primary,
          onPressed: () async {
            final token = await PrefService.getToken();

            if (token == null || token.isEmpty) {
              AppSnackbar.show("Please login first");
              return;
            }

            final picker = ImagePicker();

            // 🔥 ASK USER FIRST (Image or Video)
            final type = await showModalBottomSheet<String>(
              context: context,
              builder: (_) {
                return SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: Icon(Icons.image),
                        title: Text("Select Image"),
                        onTap: () => Navigator.pop(context, "image"),
                      ),
                      ListTile(
                        leading: Icon(Icons.video_collection),
                        title: Text("Select Video"),
                        onTap: () => Navigator.pop(context, "video"),
                      ),
                    ],
                  ),
                );
              },
            );

            if (type == null) return;

            XFile? picked;

            if (type == "image") {
              picked = await picker.pickImage(source: ImageSource.gallery);
            } else {
              picked = await picker.pickVideo(source: ImageSource.gallery);
            }

            if (picked == null) return;

            // ✅ OPEN SCREEN WITH FILE
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CreateMomentScreen(
                  file: File(picked!.path),
                  isVideo: type == "video",
                ),
              ),
            );
          },
          // onPressed: () async {
          //   final token = await PrefService.getToken();
          //
          //   if (token == null || token.isEmpty) {
          //     AppSnackbar.show("Please login first");
          //     return;
          //   }
          //
          //   Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //       builder: (_) => const CreateMomentScreen(),
          //     ),
          //   );
          // },
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

class _MomentCard extends StatefulWidget {
  final Moment moment;
  final String Function(int) formatCount;
  final bool isActive;
  final Function(Moment) onUpdate;

  const _MomentCard({
    required this.moment,
    required this.formatCount,
    required this.isActive,
    required this.onUpdate,
  });

  @override
  State<_MomentCard> createState() => _MomentCardState();
}

class _MomentCardState extends State<_MomentCard> {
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
  void didUpdateWidget(covariant _MomentCard oldWidget) {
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

  Future<void> shareMoment() async {

    try {
      await AuthApi().share(momentId: widget.moment.id);

      final updated = widget.moment.copyWith(

        shareCount: widget.moment.shareCount + 1,
      );

      widget.onUpdate(updated); // 🔥 UPDATE PARENT
    } catch (e) {
      debugPrint(e.toString());
    }
  }
  Future<void> saveMoment() async {
    try {
      await AuthApi().save(momentId: widget.moment.id);

      final isSavedNow = !widget.moment.isSaved;

      final updated = widget.moment.copyWith(
        isSaved: isSavedNow,
        savesCount: isSavedNow
            ? widget.moment.savesCount + 1
            : (widget.moment.savesCount > 0
            ? widget.moment.savesCount - 1
            : 0),
      );

      widget.onUpdate(updated);

      _showMsg(isSavedNow ? "Saved 📌" : "Removed from saved ❌");
    } catch (e) {
      debugPrint(e.toString());
    }
  }
  // Future<void> likeMoment() async {
  //
  //   try {
  //     await AuthApi().like(momentId: widget.moment.id);
  //
  //     final updated = widget.moment.copyWith(
  //       isLiked: true,
  //       likesCount: widget.moment.likesCount + 1,
  //     );
  //
  //     widget.onUpdate(updated); // 🔥 UPDATE PARENT
  //   } catch (e) {
  //     debugPrint(e.toString());
  //   }
  // }

  Future<void> likeMoment() async {
    try {
      await AuthApi().like(momentId: widget.moment.id);

      final isLikedNow = !widget.moment.isLiked;

      final updated = widget.moment.copyWith(
        isLiked: isLikedNow,
        likesCount: isLikedNow
            ? widget.moment.likesCount + 1
            : (widget.moment.likesCount > 0
            ? widget.moment.likesCount - 1
            : 0),
      );

      widget.onUpdate(updated);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> downloadMoment() async {

    try {
      await AuthApi().download(momentId: widget.moment.id);
      //
      // setState(() {
      //   isDownloaded = true;
      //   downloads += 1;
      // });

      final updated = widget.moment.copyWith(
        isDownloaded: true,
        downloadsCount: widget.moment.savesCount + 1,
      );
      widget.onUpdate(updated);

      _showMsg("Downloaded successfully ⬇️");
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = widget.moment.media;

    return
      Stack(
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
          placeholder: (context, url) => const Center(
            child: CircularProgressIndicator(),
          ),

          /// ❌ ERROR
          errorWidget: (context, url, error) => const Icon(
            Icons.broken_image,
            color: Colors.white,
            size: 40,
          ),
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
                Positioned(
          right: 12,
          bottom: 120,
          child: Column(
            children: [
              _ActionButton(
                icon: Icons.favorite,
                label: widget.formatCount(widget.moment.likesCount),
                isActive: widget.moment.isLiked,
                activeColor: AppStyle.primary,
                onTap: () {


                  likeMoment();
                },
              ),
              const SizedBox(height: 18),

              _ActionButton(
                icon: Icons.send,
                label: widget.formatCount(widget.moment.shareCount),
                activeColor: AppStyle.primary,
                onTap: () {
                  shareMoment();
                },
              ),
              const SizedBox(height: 18),
              _ActionButton(
                icon: Icons.download,
                label: widget.formatCount(widget.moment.downloadsCount),
                isActive: widget.moment.isDownloaded,
                activeColor: AppStyle.primary,
                onTap: () {
                  downloadMoment();
                },
              ),


              const SizedBox(height: 18),
              _ActionButton(
                icon: Icons.bookmark,
                label: widget.formatCount(widget.moment.savesCount),
                isActive: widget.moment.isSaved,
                activeColor: AppStyle.primary,
                onTap: () {
                  saveMoment();
                },
              ),

            ],
          ),
        ),
      ],
    );
  }
}

/// ACTION BUTTON
class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final Color activeColor;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.activeColor = AppStyle.primary,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  double scale = 1;

  void _animate() {
    setState(() => scale = 1.3);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => scale = 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return
      GestureDetector(
      onTap: () {
        _animate();       // 🔥 animation
        widget.onTap();   // 🔥 actual logic
      },
      child: Column(
        children: [
          AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 150),
            child: Icon(
              widget.icon,
              color: widget.isActive ? widget.activeColor : Colors.white,
              size: 28,
            ),
          ),
          if (widget.label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              widget.label,
              style: GoogleFonts.cormorant(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

