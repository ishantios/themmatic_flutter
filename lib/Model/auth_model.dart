class AuthModel {
  final String userId;
  final bool isNewUser;
  final bool phoneVerified;
  final bool otpSent;

  AuthModel({
    required this.userId,
    required this.isNewUser,
    required this.phoneVerified,
    required this.otpSent,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      userId: json['user_id'] ?? '',
      isNewUser: json['is_new_user'] ?? false,
      phoneVerified: json['phone_verified'] ?? false,
      otpSent: json['otp_sent'] ?? false,
    );
  }
}