class SocialCategory {
  final String id;
  final String name;
  final String icon;
  final bool isActive;

  const SocialCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.isActive,
  });

  factory SocialCategory.fromJson(Map<String, dynamic> json) => SocialCategory(
    id: json['id'] as String,
    name: json['name'] as String,
    icon: json['icon'] as String,
    isActive: (json['is_active'] as int) == 1,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'is_active': isActive ? 1 : 0,
  };
}