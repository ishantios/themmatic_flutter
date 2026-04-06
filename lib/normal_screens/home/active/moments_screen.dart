import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_style.dart';

class MomentsScreen extends StatefulWidget {
  final VoidCallback onSelectPlan;
  const MomentsScreen({super.key,required this.onSelectPlan});

  @override
  State<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends State<MomentsScreen> {
  final PageController _pageController = PageController();

  final List<Map<String, dynamic>> _moments = [
    {
      'image': 'assets/images/Romantic Evening Stroll.png',
      'title': 'Romantic Evening Stroll',
      'usedIn': 'Used in 27 weddings',
      'likes': 1000,
      'shares': 500,
      'downloads': 300,
      'isLiked': false,
      'isSaved': false,
    },
    {
      'image': 'assets/images/Romantic Evening Stroll.png',
      'title': 'Romantic Evening Stroll',
      'usedIn': 'Used in 27 weddings',
      'likes': 840,
      'shares': 320,
      'downloads': 210,
      'isLiked': false,
      'isSaved': false,
    },
  ];

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(0)}k';
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        extendBody: false,

        body: SafeArea(
          bottom: true, // 🔥 IMPORTANT

          child: Column(
            children: [

              /// 🔝 HEADER
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    const SizedBox(width: 36),

                    Expanded(
                      child: Center(
                        child: Text(
                          'Moments',
                          style: GoogleFonts.cormorant(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color:AppStyle.primary,
                          ),
                        ),
                      ),
                    ),

                    Row(
                      children: [
                        const Icon(
                          Icons.search,
                          size: 24,
                          color: AppStyle.primary,
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap:widget.onSelectPlan,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppStyle.primary,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 18,
                              color: AppStyle.primary,
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),

              /// 🎥 REELS VIEW
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: _moments.length,
                  itemBuilder: (context, index) {
                    final moment = _moments[index];

                    return _MomentCard(
                      moment: moment,
                      formatCount: _formatCount,
                      onLike: () {
                        setState(() {
                          moment['isLiked'] = !moment['isLiked'];
                          moment['likes'] +=
                          moment['isLiked'] ? 1 : -1;
                        });
                      },
                      onSave: () {
                        setState(() {
                          moment['isSaved'] = !moment['isSaved'];
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MomentCard extends StatelessWidget {
  final Map<String, dynamic> moment;
  final String Function(int) formatCount;
  final VoidCallback onLike;
  final VoidCallback onSave;

  const _MomentCard({
    required this.moment,
    required this.formatCount,
    required this.onLike,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [

        /// IMAGE FULL SCREEN
        Image.asset(
          moment['image'],
          fit: BoxFit.cover,
        ),

        /// GRADIENT OVERLAY
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.7),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        /// RIGHT ACTION BUTTONS
        Positioned(
          right: 12,
          bottom: 120,
          child: Column(
            children: [
              _ActionButton(
                icon: Icons.favorite,
                label: formatCount(moment['likes']),
                onTap: onLike,
                isActive: moment['isLiked'],
              ),
              const SizedBox(height: 18),

              _ActionButton(
                icon: Icons.send,
                label: formatCount(moment['shares']),
                onTap: () {},
              ),
              const SizedBox(height: 18),

              _ActionButton(
                icon: Icons.download,
                label: formatCount(moment['downloads']),
                onTap: () {},
              ),
              const SizedBox(height: 18),

              _ActionButton(
                icon: Icons.bookmark,
                label: '',
                onTap: onSave,
                isActive: moment['isSaved'],
              ),
            ],
          ),
        ),

        /// TEXT CONTENT
        Positioned(
          left: 16,
          right: 80,
          bottom: 40,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                moment['title'],
                style: GoogleFonts.cormorant(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppStyle.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  moment['usedIn'],
                  style: GoogleFonts.cormorant(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ACTION BUTTON
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(
            icon,
            color: isActive ? Colors.red : Colors.white,
            size: 28,
          ),
          if (label.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              label,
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