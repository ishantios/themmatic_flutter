import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../Model/event_model.dart';

class SocialController extends GetxController {
  TextEditingController searchController = TextEditingController();

  var currentIndex = 2.obs;
  var currentPage = 0.obs;

  PageController pageController = PageController(viewportFraction: 0.88);

  void changeIndex(int index) {
    currentIndex.value = index;
  }

  // 🔥 MORE EVENTS ADDED HERE
  List<EventModel> events = [
    EventModel(
      image: "assets/image/arjit.jpg",
      title: "Arijit Singh – I Am Home India Tour 2025–26 | Indore",
      date: "Sat, 22 Nov, 7:00PM",
      location: "India",
      rating: 4.1,
    ),
    EventModel(
      image: "assets/image/smash.png",
      title: "Live Concert Night | Bhopal",
      date: "Sun, 10 Dec, 6:00PM",
      location: "India",
      rating: 4.3,
    ),
    EventModel(
      image: "assets/image/person_pic.jpg",
      title: "Music Fest 2026 | Delhi",
      date: "Mon, 5 Jan, 8:00PM",
      location: "India",
      rating: 4.5,
    ),

    // 🔥 NEW EVENTS
    EventModel(
      image: "assets/image/arjit.jpg",
      title: "EDM Night Festival | Goa",
      date: "Fri, 15 Feb, 9:00PM",
      location: "India",
      rating: 4.2,
    ),
    EventModel(
      image: "assets/image/smash.png",
      title: "Standup Comedy Show | Mumbai",
      date: "Sat, 2 Mar, 7:30PM",
      location: "India",
      rating: 4.6,
    ),
    EventModel(
      image: "assets/image/person_pic.jpg",
      title: "DJ Party Night | Bangalore",
      date: "Sun, 10 Mar, 10:00PM",
      location: "India",
      rating: 4.4,
    ),
    EventModel(
      image: "assets/image/arjit.jpg",
      title: "Live Band Night | Pune",
      date: "Fri, 22 Mar, 8:00PM",
      location: "India",
      rating: 4.3,
    ),
    EventModel(
      image: "assets/image/smash.png",
      title: "Hip Hop Fest | Delhi",
      date: "Sat, 30 Mar, 6:00PM",
      location: "India",
      rating: 4.7,
    ),
  ];

  void onPageChanged(int index) {
    currentPage.value = index;
  }
}
var events = <EventModel>[].obs;