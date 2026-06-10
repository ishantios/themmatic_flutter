class AuthModel {
  final bool status;
  final String message;
  final String token;
  final User user;


  AuthModel({
    required this.status,
    required this.message,
    required this.token,
    required this.user,

  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      token: json['token'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
    );
  }
}

class User {
  final int id;
  final String name;
  final String? image;
  final String mobile;
  User({
    required this.id,
    required this.name,
    this.image,
    required this.mobile
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      mobile: json['mobile_number'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'],
    );
  }
}