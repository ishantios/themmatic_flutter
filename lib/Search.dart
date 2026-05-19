import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tap/providers/social_provider.dart';
import '../../Model/social_category_model.dart';
import '../../Model/saocial_model.dart';
import 'app/modules/social/controllers/social_controller.dart';
import 'app/routes/app_pages.dart';

class SearchScreen extends StatefulWidget {
  final String token;

  const SearchScreen({super.key, required this.token});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _provider = SocialProvider();
  final SocialController socialController = Get.find();

  final TextEditingController _searchController = TextEditingController();

  List<SocialCategory> _categories = [];
  List<dynamic> _socials = [];

  bool _loading = false;
  String _selectedCategoryId = 'all';

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _searchSocials();

    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchSocials();
    });
  }

  Future<void> _fetchCategories() async {
    try {
      final cats = await _provider.getSocialCategories(widget.token);
      setState(() => _categories = cats);
    } catch (_) {}
  }

  Future<void> _searchSocials() async {
    setState(() => _loading = true);

    try {
      final response = await _provider.searchSocials(
        token: widget.token,
        query: _searchController.text,
        categoryId: _selectedCategoryId == 'all'
            ? ''
            : _selectedCategoryId,
      );

      if (response.success && response.data != null) {
        setState(() {
          _socials = response.data;
        });
      }
    } catch (e) {
      print("SEARCH ERROR: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Search"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          _searchBar(),
          _categoriesView(),
          Expanded(child: _list()),
        ],
      ),
    );
  }

  // 🔍 SEARCH BAR
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: "Search cafes, bars...",
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: const Color(0xFFF1F1F1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // 🏷 CATEGORY
  Widget _categoriesView() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chip('all', 'All'),
          ..._categories.map((c) => _chip(c.id, c.name)),
        ],
      ),
    );
  }

  Widget _chip(String id, String name) {
    final isSelected = _selectedCategoryId == id;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategoryId = id);
        _searchSocials(); // 🔥 API CALL
      },
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Color(0xFFEEEDEF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  // 📋 LIST
  Widget _list() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_socials.isEmpty) {
      return const Center(child: Text("No results found"));
    }

    return ListView.builder(
      itemCount: _socials.length,
      itemBuilder: (_, i) => _card(_socials[i]),
    );
  }

  // 🧾 CARD
  Widget _card(Map<String, dynamic> social) {
    final name = social['name'] ?? '';
    final desc = social['description'] ?? '';
    final id = social['id'].toString();

    return GestureDetector(
      onTap: () {
        socialController.fetchSocialById(id);
        socialController.fetchActiveUsers(id);

        Get.toNamed(
          Routes.social,
          arguments: SocialModel.fromJson(social),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEEEDEF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.storefront, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}