class OtherPersonModel {
  final String name;
  final int age;
  final String profession;
  final String image;
  final bool isVerified;
  final String gender;
  final String genderImage;
  final String relationship;
  final String relationshipImage;
  final String personality;
  final String about;
  final List<String> vibes;
  final List<String> languages;
  final String smoke;
  final String drink;

  const OtherPersonModel({
    required this.name,
    required this.age,
    required this.profession,
    required this.image,
    this.isVerified = false,
    this.gender = '',
    this.genderImage = 'assets/image/Male.png',
    this.relationship = '',
    this.relationshipImage = 'assets/image/relationship.png',
    this.personality = '',
    this.about = '',
    this.vibes = const [],
    this.languages = const [],
    this.smoke = '',
    this.drink = '',
  });
}