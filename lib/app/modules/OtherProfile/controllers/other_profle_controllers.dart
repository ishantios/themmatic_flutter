import 'package:get/get.dart';
import '../../../../Model/other_profile_model.dart';

class OtherProfileController extends GetxController {

  // ── 5 Demo People ─────────────────────────────────────────────────
  static final List<OtherPersonModel> demopeople = [
    OtherPersonModel(
      name: 'Aditya Kumar',
      age: 30,
      profession: 'Graphic Designer',
      image: 'assets/image/person_pic.jpg',
      isVerified: true,
      gender: 'Man',
      genderImage: 'assets/image/Male.png',
      relationship: 'Single',
      relationshipImage: 'assets/image/single.png',
      personality: 'Introvert',
      about: 'I am a good listener who enjoys meaningful conversations to understand and appreciate each other\'s perspectives.',
      vibes: ['Calm', 'Dance', 'Romantic', 'Spontaneous'],
      languages: ['English', 'Hindi'],
      smoke: 'Non-Smoker',
      drink: 'Occasionally',
    ),
    OtherPersonModel(
      name: 'Rahul Sharma',
      age: 27,
      profession: 'Software engineer',
      image: 'assets/image/Rahul_Sharma.png',
      isVerified: true,
      gender: 'Man',
      genderImage: 'assets/image/Male.png',
      relationship: 'Single',
      relationshipImage: 'assets/image/single.png',
      personality: 'Extrovert',
      about: 'Living life one reel at a time. Traveler, foodie and adventure seeker.',
      vibes: ['Party', 'Dance', 'Spontaneous', 'Creative'],
      languages: ['Hindi', 'English', 'Bengali'],
      smoke: 'Occasionally',
      drink: 'Socially',
    ),
    OtherPersonModel(
      name: 'Priya Verma',
      age: 25,
      profession: 'Designer',
      image: 'assets/image/Priya_Verma.png',
      isVerified: false,
      gender: 'Woman',
      genderImage: 'assets/image/Female.png',
      relationship: 'Single',
      relationshipImage: 'assets/image/single.png',
      personality: 'Extrovert',
      about: 'Creative soul who loves art, travel and good conversations over coffee.',
      vibes: ['Creative', 'Peaceful', 'Romantic'],
      languages: ['Hindi', 'English', 'French'],
      smoke: 'Non-Smoker',
      drink: 'Socially',
    ),
    OtherPersonModel(
      name: 'Arjun Singh',
      age: 28,
      profession: 'Software Developer',
      image: 'assets/image/Arjun_Singh.png',
      isVerified: false,
      gender: 'Man',
      genderImage: 'assets/image/Male.png',
      relationship: 'Single',
      relationshipImage: 'assets/image/single.png',
      personality: 'Ambivert',
      about: 'Tech enthusiast by day, guitarist by night. Looking for someone to explore the city with.',
      vibes: ['Calm', 'Ambitious', 'Cozy'],
      languages: ['English', 'Telugu'],
      smoke: 'Non-Smoker',
      drink: 'Never',
    ),
    OtherPersonModel(
      name: 'Neha Gupta',
      age: 26,
      profession: 'Marketing Lead',
      image: 'assets/image/Neha_Gupta.png',
      isVerified: true,
      gender: 'Woman',
      genderImage: 'assets/image/Female.png',
      relationship: 'Single',
      relationshipImage: 'assets/image/single.png',
      personality: 'Introvert',
      about: 'Passionate about healing and helping others. Love reading and quiet evenings.',
      vibes: ['Peaceful', 'Mindful', 'Cozy', 'Nature'],
      languages: ['Hindi', 'Marathi', 'English'],
      smoke: 'Non-Smoker',
      drink: 'Never',
    ),
  ];

  late OtherPersonModel person;

  @override
  void onInit() {
    super.onInit();
    // ✅ Receive person index passed via Get.arguments
    final int index = Get.arguments ?? 0;
    person = demopeople[index];
  }
}