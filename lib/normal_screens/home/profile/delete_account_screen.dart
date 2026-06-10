import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/normal_screens/home/active/home_screen.dart';
import 'package:thematic_events/utils/app_textstyle.dart';

import '../../../theme/app_style.dart';


class DeleteAccountScreen extends StatefulWidget {
  final VoidCallback onBack;

  const DeleteAccountScreen({super.key, required this.onBack});

  @override
  State<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {

  String? _selectedReason;

  final List<Map<String, String>> _reasons = [
    {'label': 'Wedding is completed', 'image': 'assets/images/wedding-couple 1.png'},
    {'label': 'App not useful anymore', 'image': 'assets/images/no-cellphone-use-allowed 1.png'},
    {'label': 'Too many notifications', 'image': 'assets/images/bell (1) 1.png'},
    {'label': 'Privacy concerns', 'image': 'assets/images/privacy (1) 1.png'},
    {'label': 'Account created by mistake', 'image': 'assets/images/user (6) 1.png'},
    {'label': 'Technical issues', 'image': 'assets/images/gear-file 1.png'},
  ];

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF121212) : AppStyle.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// 🔝 HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 20, 20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onBack,
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: dark ? Colors.white : AppStyle.brownDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Delete Account',
                    style: AppTextStyles.heading(color: dark ? Colors.white : AppStyle.black,)
                  ),
                ],
              ),
            ),

            /// 📦 CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [

                    /// ⚠️ TITLE
                    Text(
                      'Are you sure you want to delete your account?',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headingSmall(
                        color: dark ? Colors.white : AppStyle.black,
                      )
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Please let us know why you are leaving',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(
                        color: dark ? Colors.white70 : AppStyle.primaryLight,
                      )
                    ),

                    const SizedBox(height: 24),

                    /// 🔲 GRID
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _reasons.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.2,
                      ),
                      itemBuilder: (context, index) {
                        final item = _reasons[index];
                        final isSelected =
                            _selectedReason == item['label'];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedReason = item['label'];
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppStyle.primary.withOpacity(0.08)
                                  : (dark
                                  ? const Color(0xFF1E1E1E)
                                  : AppStyle.white),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? AppStyle.primary
                                    : (dark
                                    ? Colors.grey.shade700
                                    : const Color(0xFFE0E0E0)),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  item['image']!,
                                  width: 40,
                                  height: 40,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  item['label']!,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.bodyMedium(
                                    color: dark ? Colors.white : AppStyle.black,
                                  )
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 30),

                    /// ❌ DELETE BUTTON
                    GestureDetector(
                      onTap: () async {

                        /// ✅ CHECK REASON
                        if (_selectedReason == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a reason'),
                            ),
                          );
                          return;
                        }

                        /// ✅ CONFIRMATION POPUP
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text("Delete Account"),
                              content: const Text(
                                "Are you sure you want to permanently delete your account?",
                              ),
                              actions: [

                                /// CANCEL
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context, false);
                                  },
                                  child: const Text("Cancel"),
                                ),

                                /// OK DELETE
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context, true);
                                  },
                                  child: const Text(
                                    "Delete",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            );
                          },
                        );

                        /// ❌ USER CANCELLED
                        if (confirm != true) return;

                        try {

                          /// ✅ API CALL
                          final response = await AuthApi().deleteAccount(
                            reason: _selectedReason!,
                          );

                          debugPrint(response.toString());

                          /// ✅ CLEAR ALL LOCAL DATA
                          await PrefService.clear();

                          /// ✅ SUCCESS MESSAGE
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Account deleted successfully"),
                              ),
                            );
                          }

                          /// ✅ GO TO HOME
                          if (mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HomeScreen(),
                              ),
                                  (route) => false,
                            );
                          }

                        } catch (e) {

                          debugPrint(e.toString());

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Failed to delete account"),
                            ),
                          );
                        }
                      },

                      child: Container(
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: AppStyle.primaryGradient,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Delete Account',
                          style: GoogleFonts.cormorant(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}