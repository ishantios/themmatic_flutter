import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thematic_events/api_services.dart';
import 'package:thematic_events/auth_screens/login_screen.dart';
import 'package:thematic_events/data/pref_services.dart';
import 'package:thematic_events/theme/app_input_field.dart';
import 'package:thematic_events/theme/app_style.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:thematic_events/utils/app_textstyle.dart';

import 'profile/profile_screen.dart';

enum ProfileFlowStep {
  loading,
  mobile,
  otp,
  createProfile,
  done,
}
class ProfileGateScreen extends StatefulWidget {
  final VoidCallback onOpenSavedPlans;
  const ProfileGateScreen({super.key,required this.onOpenSavedPlans,});

  @override
  State<ProfileGateScreen> createState() => _ProfileGateScreenState();
}

class _ProfileGateScreenState extends State<ProfileGateScreen> {
  ProfileFlowStep _step = ProfileFlowStep.loading;

  String? _mobile;
  dynamic _profileData;

  @override
  void initState() {
    super.initState();
    _checkProfile();
  }
  Future<void> _checkProfile() async {
    try {
      final token = await PrefService.getToken();

      /// 🔥 अगर token ही नहीं है → सीधे login flow
      if (token == null || token.isEmpty) {
        setState(() => _step = ProfileFlowStep.mobile);
        return;
      }

      final res = await AuthApi().getProfile();

      if (res != null && res['user'] != null) {
        _profileData = res;
        _step = ProfileFlowStep.done;
      } else {
        _step = ProfileFlowStep.mobile;
      }
    } catch (e) {
      _step = ProfileFlowStep.mobile;
    }

    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    switch (_step) {
      case ProfileFlowStep.loading:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );

      case ProfileFlowStep.mobile:
        return MobileInputScreen(
          onNext: (mobile) {
            _mobile = mobile;
            setState(() => _step = ProfileFlowStep.otp);
          },
        );

      case ProfileFlowStep.otp:
        return OtpScreen(
          mobile: _mobile!,
          // onVerified: (authModel) {
          //   if (authModel.user.name.isNotEmpty) {
          //     /// ✅ OLD USER
          //     setState(() {
          //       _profileData = authModel;
          //       _step = ProfileFlowStep.done;
          //     });
          //   } else {
          //     /// ✅ NEW USER
          //     setState(() {
          //       _step = ProfileFlowStep.createProfile;
          //     });
          //   }
          // },
          onVerified: (authModel) {
            print("USER NAME = ${authModel.user.name}");

            final name = authModel.user.name?.trim() ?? "";

            final hasRealName =
                name.isNotEmpty &&
                    name.toLowerCase() != "new user";

            if (hasRealName) {
              /// ✅ OLD USER
              setState(() {
                _profileData = authModel;
                _step = ProfileFlowStep.done;
              });
            } else {
              /// ✅ NEW USER
              setState(() {
                _profileData = authModel;
                _step = ProfileFlowStep.createProfile;
              });
            }
          },
          onCancel: () {
            setState(() => _step = ProfileFlowStep.mobile);
          },
        );
      case ProfileFlowStep.createProfile:
        return CreateProfileScreen(
          mobile: _mobile!,

          /// ✅ Prefill existing data
          initialName: _profileData?.user?.name ?? "",
          initialImage: _profileData?.user?.image ?? "",

          /// ✅ Detect edit mode
          isEdit: (_profileData?.user?.name ?? "").isNotEmpty,

          onDone: (data) {
            setState(() {
              _profileData = data;
              _step = ProfileFlowStep.done;
            });
          },
        );

      case ProfileFlowStep.done:
        return ProfileScreen(
          profileData: _profileData,
          onOpenSavedPlans: widget.onOpenSavedPlans,
        );
    }
  }
}

class MobileInputScreen extends StatefulWidget {
  final Function(String) onNext;

  const MobileInputScreen({super.key, required this.onNext});

  @override
  State<MobileInputScreen> createState() => _MobileInputScreenState();
}

class _MobileInputScreenState extends State<MobileInputScreen> with SingleTickerProviderStateMixin {
  final controller = TextEditingController();
  bool loading = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _fadeAnim =
        CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }
  @override
  void dispose() {
    _controller.dispose();
    controller.dispose();
    super.dispose();
  }

  Future<void> sendOtp() async {
    final mobile = controller.text.trim();

    if (mobile.isEmpty || mobile.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid mobile number")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await AuthApi().sendMobileOtp(
        mobileNumber: mobile,
      );

      /// ✅ go to next step
      widget.onNext(mobile);

    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body:
      SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [


                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      Image.asset(
                        'assets/images/logo.png',
                        height: 60,
                      ),

                      const SizedBox(height: 20),

                      /// 🏷 Title
                      Text(
                        'Plan Your',
                        style: AppTextStyles.txt(
                          color: AppStyle.black,
                          30,
                          weight: FontWeight.w600, // semi bold
                        ),
                      ),

                      Text(
                        'Fairy Tale Wedding',
                        style: AppTextStyles.txt(
                          color: AppStyle.black,
                           30,
                          weight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 40),

                      /// 📧 Email Field (GLOBAL)
                      AppInputField(
                        controller: controller,
                        keyboardType: TextInputType.phone,
                        hint: "Phone Number",

                      ),

                      const SizedBox(height: 30),

                      /// 🔥 Send OTP Button
                      GestureDetector(
                        onTap: loading ? null : sendOtp,
                        child: Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: AppStyle.primaryGradient,
                          ),
                          alignment: Alignment.center,
                          child:  loading ? const CircularProgressIndicator() : Text(
                            'Send OTP',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class OtpScreen extends StatefulWidget {
  final String mobile;
  final Function(dynamic) onVerified;
  final VoidCallback onCancel;

  const OtpScreen({
    super.key,
    required this.mobile,
    required this.onVerified,
    required this.onCancel,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen>
    with SingleTickerProviderStateMixin {

  final PinInputController _pinController = PinInputController();

  bool loading = false;
  int _secondsLeft = 60;
  Timer? _timer;
  bool _canResend = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  String otp = "";

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );

    _startTimer();
  }

  /// ⏱ TIMER
  void _startTimer() {
    _canResend = false;
    _secondsLeft = 60;
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft == 0) {
        t.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  /// 🔁 RESEND
  Future<void> _resend() async {
    if (!_canResend) return;

    _pinController.clear();
    _pinController.requestFocus();

    try {
      await AuthApi().sendMobileOtp(
        mobileNumber: widget.mobile,
      );
      _startTimer();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
    _startTimer();
  }

  /// ✅ VERIFY OTP
  Future<void> verifyOtp() async {
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter complete OTP")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final authModel = await AuthApi().verifyMobileOtp(
        mobileNumber: widget.mobile,
        otp: otp,
      );

      if (authModel != null) {
        widget.onVerified(authModel);
      }

    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() => loading = false);
  }
  String get _timerText {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: Column(
              children: [

                /// 🔙 BACK
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    onPressed: widget.onCancel,
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                                                Text(
                          'Verify OTP',
                          style: AppStyle.titleStyle(
                            color: AppStyle.black,
                            fontSize: 30,
                            fontWeight: FontWeight.w600, // semi bold
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Enter the 6-digit code sent to your ${widget.mobile}',
                          style: AppStyle.subtitleStyle(
                            color: AppStyle.subtitleBrown,
                          ).copyWith(fontSize: 14),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 40),

                        /// 🔢 OTP FIELD (FIXED)
                        MaterialPinField(
                          length: 6,
                          pinController: _pinController,

                          onChanged: (val) {
                            otp = val; // ✅ STORE OTP HERE
                          },

                          onCompleted: (val) {
                            otp = val;
                            verifyOtp(); // optional auto verify
                          },

                          theme: MaterialPinTheme(
                            shape: MaterialPinShape.outlined,
                            cellSize: const Size(45, 55),
                            spacing: 10,
                            borderRadius: BorderRadius.circular(10),

                            borderColor: Colors.grey.shade300,
                            filledBorderColor: AppStyle.primary,
                            fillColor: Colors.white,
                            filledFillColor: Colors.white,
                            focusedBorderColor:  AppStyle.primary,
                            completeFillColor: Colors.white,
                            completeBorderColor: AppStyle.primary,
                            focusedFillColor: Colors.white,

                            textStyle: GoogleFonts.cormorant(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        /// RESEND + TIMER
                                                Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: _resend,
                              child: Text(
                                "Resend OTP",
                                style: TextStyle(
                                  color: _canResend
                                      ? AppStyle.primary
                                      : AppStyle.primaryLight,
                                ),
                              ),
                            ),
                            Text(_timerText,style: AppStyle.subtitleStyle(
                              color: AppStyle.brownDark,
                            ).copyWith(fontSize: 14),),
                          ],
                        ),

                        const SizedBox(height: 40),

                        /// VERIFY BUTTON
                        GestureDetector(
                          onTap: loading ? null : verifyOtp,
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFF76482),
                                  Color(0xFFFC8AA0),
                                ],
                              ),
                            ),
                            alignment: Alignment.center,
                            child: loading
                                ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                                : Text(
                              'Verify',
                              style: GoogleFonts.cormorant(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class CreateProfileScreen extends StatefulWidget {
  final String mobile;
  final Function(dynamic) onDone;

  /// ✅ NEW (for edit)
  final String? initialName;
  final String? initialImage;
  final bool isEdit;

  const CreateProfileScreen({
    super.key,
    required this.mobile,
    required this.onDone,
    this.initialName,
    this.initialImage,
    this.isEdit = false,
  });

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final nameController = TextEditingController();
  File? imageFile;
  final picker = ImagePicker();
  bool loading = false;

  @override
  void initState() {
    super.initState();

    /// ✅ Prefill name if available
    if (widget.initialName != null) {
      nameController.text = widget.initialName!;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final picked = await picker.pickImage(source: source);

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  void showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text("Camera"),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            title: const Text("Gallery"),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }

  Future<void> submit() async {
    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Name required")));
      return;
    }

    setState(() => loading = true);

    try {
      String? imageUrl = widget.initialImage;

      /// ✅ Only upload if new image selected
      if (imageFile != null) {
        imageUrl = await AuthApi().uploadFile(imageFile!);
      }

      /// 🔥 API CALL
      final res = widget.isEdit
          ? await AuthApi().updateProfile(
        name: nameController.text.trim(),
        image: imageUrl ?? "",
      )
          : await AuthApi().updateProfile(
        name: nameController.text.trim(),
        image: imageUrl ?? "",
      );

      widget.onDone(res);

    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: showImagePicker,
              child:
              CircleAvatar(
                radius: 50,
                backgroundColor: AppStyle.primary,
                child: ClipOval(
                  child: imageFile != null
                  /// 📸 LOCAL IMAGE (instant)
                      ? Image.file(
                    imageFile!,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  )

                  /// 🌐 NETWORK IMAGE (with loader + cache)
                      : (widget.initialImage != null && widget.initialImage!.isNotEmpty)
                      ? CachedNetworkImage(
                    imageUrl: widget.initialImage!,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,

                    /// 🔄 LOADER
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),

                    /// ❌ ERROR FALLBACK
                    errorWidget: (context, url, error) => const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 30,
                    ),
                  )

                  /// ❌ NO IMAGE
                      : const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              // CircleAvatar(
              //   radius: 50,
              //   backgroundColor: AppStyle.primary,
              //   backgroundImage: imageFile != null
              //       ? FileImage(imageFile!)
              //       : (widget.initialImage != null && widget.initialImage!.isNotEmpty)
              //       ? NetworkImage(widget.initialImage!) as ImageProvider
              //       : null,
              //   child: (imageFile == null &&
              //       (widget.initialImage == null || widget.initialImage!.isEmpty))
              //       ? const Icon(Icons.camera_alt)
              //       : null,
              // ),
            ),

            const SizedBox(height: 20),

            AppInputField(
              controller: nameController,
              keyboardType: TextInputType.text,
              hint: "Enter Name",

            ),

            const SizedBox(height: 40),

            GestureDetector(
              onTap: loading ? null : submit,
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: AppStyle.primaryGradient,
                ),
                alignment: Alignment.center,
                child:loading
                    ? const CircularProgressIndicator()
                    : Text(
                  widget.isEdit ? 'Update Profile' : 'Create Profile',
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

