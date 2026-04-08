class CategoryModel {
  final String id;
  final String name;
  final String icon;
  final bool isActive;

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.isActive,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'] ?? '',
      isActive: (json['is_active'] ?? 0) == 1,
    );
  }
}

class ProfileModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final String gender;
  final String dob;
  final String city;
  final String state;
  final bool isPremium;
  final bool isVerified;
  final bool phoneOtpVerified;
  final int connects;

  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.photoUrl,
    required this.gender,
    required this.dob,
    required this.city,
    required this.state,
    required this.isPremium,
    required this.isVerified,
    required this.phoneOtpVerified,
    required this.connects,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      photoUrl: json['photo_url'] ?? '',
      gender: json['gender'] ?? '',
      dob: json['dob'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      isPremium: json['is_premium'] ?? false,
      isVerified: json['is_verified'] ?? false,
      phoneOtpVerified: json['phone_otp_verified'] ?? false,
      connects: json['connects'] ?? 0,
    );
  }
}

class OtpVerifyModel {
  final String token;
  final String role;
  final bool isNewUser;
  final List<CategoryModel> categories;
  final ProfileModel profile;

  OtpVerifyModel({
    required this.token,
    required this.role,
    required this.isNewUser,
    required this.categories,
    required this.profile,
  });

  factory OtpVerifyModel.fromJson(Map<String, dynamic> json) {
    return OtpVerifyModel(
      token: json['token'] ?? '',
      role: json['role'] ?? '',
      isNewUser: json['is_new_user'] ?? false,
      categories: (json['categories'] as List<dynamic>? ?? [])
          .map((e) => CategoryModel.fromJson(e))
          .toList(),
      profile: ProfileModel.fromJson(json['profile'] ?? {}),
    );
  }
}