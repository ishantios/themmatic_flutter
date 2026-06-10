import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:thematic_events/utils/snakebar_messenger.dart';

import 'data/models/auth_model.dart';
import 'data/models/chat_list_response.dart';
import 'data/models/component_model.dart';
import 'data/models/inspire_model.dart';
import 'data/models/like_list_model.dart';
import 'data/models/moment_model.dart';
import 'data/models/plans_model.dart';
import 'data/models/save_list_model.dart';
import 'data/models/user_plan_model.dart';
import 'data/models/wedding_plan_data.dart';
import 'data/pref_services.dart';

class AuthApi {
  final String baseUrl = "http://indiasoftlabs.com/thematic/public";

  /// 🔥 LOG HELPER
  void _log(String title, dynamic data) {
    print("\n==============================");
    print("👉 $title");
    print(data);
    print("==============================\n");
  }

  dynamic _safeDecode(String body) {
    try {
      return jsonDecode(utf8.decode(body.codeUnits, allowMalformed: true));
    } catch (e) {
      return jsonDecode(body);
    }
  }

  Future<dynamic> _get(
      String endpoint, {
        String? token,
        bool requireAuth = false, // ✅ NEW
        Map<String, String>? query,
      }) async {
    try {
      /// ✅ CHECK ONLY WHEN REQUIRED
      if (requireAuth && (token == null || token.isEmpty)) {
        AppSnackbar.show("Please login first");
        throw "No Token";
      }

      final uri =
      Uri.parse("$baseUrl/$endpoint").replace(queryParameters: query);

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          if (token != null && token.isNotEmpty)
            "Authorization": "Bearer $token",
        },
      );

      final data = _safeDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        throw data["message"] ?? "GET request failed";
      }
    } on SocketException {
      AppSnackbar.show("No internet connection");
      throw "No Internet";
    }
  }

  Future<Map<String, dynamic>> _post(
      String endpoint,
      Map<String, dynamic> body, {
        String? token,
        bool requireAuth = false, // ✅ NEW
      }) async {
    try {
      /// ✅ CHECK ONLY WHEN REQUIRED
      if (requireAuth && (token == null || token.isEmpty)) {
        AppSnackbar.show("Please login first");
        throw "No Token";
      }

      final url = Uri.parse("$baseUrl/$endpoint");

      /// ✅ PRINT URL
      print("🌍 URL => $url");

      /// ✅ PRINT HEADERS
      print("📦 TOKEN => $token");

      /// ✅ PRINT BODY
      print("📤 REQUEST BODY => $body");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          if (token != null && token.isNotEmpty)
            "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      print("📥 STATUS CODE => ${response.statusCode}");

      /// ✅ PRINT RESPONSE
      print("📥 RESPONSE BODY => ${response.body}");
      if (response.statusCode == 200 || response.statusCode == 201) {
        return data;
      } else {
        throw data["message"] ?? "Something went wrong";
      }
    } on SocketException {
      AppSnackbar.show("No internet connection");
      throw "No Internet";
    }
  }

  Future<dynamic> _put(
      String endpoint,
      Map<String, dynamic> body, {
        String? token,
      }) async {
    final url = Uri.parse("$baseUrl/$endpoint");

    _log("REQUEST URL", url.toString());
    _log("REQUEST BODY", body);

    final response = await http.put(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );

    _log("STATUS CODE", response.statusCode);
    _log("RESPONSE BODY", response.body);

    final data = _safeDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    } else {
      throw data["message"] ?? "Update failed";
    }
  }

  Future<dynamic> _delete(
      String endpoint, {
        String? token,
      }) async {
    final url = Uri.parse("$baseUrl/$endpoint");

    _log("REQUEST URL", url.toString());

    final response = await http.delete(
      url,
      headers: {
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
    );

    _log("STATUS CODE", response.statusCode);
    _log("RESPONSE BODY", response.body);

    final data = _safeDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 204) {
      return data;
    } else {
      throw data["message"] ?? "Delete failed";
    }
  }


  /// =========================
  /// SEND MOBILE OTP
  /// =========================
  Future<Map<String, dynamic>> sendMobileOtp({
    required String mobileNumber,
  }) {
    return _post("api/mobile-send-opt", {
      "mobile_number": mobileNumber,
    });
  }

  /// =========================
  /// MOBILE VERIFICATION
  /// =========================
  Future<AuthModel> verifyMobileOtp({
    required String mobileNumber,
    required String otp,
  }) async {

    final res = await _post("api/mobile-verification", {
      "mobile_number": mobileNumber,
      "otp": otp,
    });

    /// ✅ PRINT RAW RESPONSE
    print("API RESPONSE: $res");

    final authModel = AuthModel.fromJson(res);

    /// ✅ PRINT MODEL DATA
    print("TOKEN: ${authModel.token}");
    print("USER ID: ${authModel.user.id}");
    print("NAME: ${authModel.user.name}");
    print("MOBILE: ${authModel.user.mobile}");
    print("IMAGE: ${authModel.user.image}");

    /// ✅ SAVE TO PREF
    await PrefService.saveUser(
      token: authModel.token,
      userId: authModel.user.id,
      name: authModel.user.name,
      image: authModel.user.image,
      mobile: authModel.user.mobile,
    );

    return authModel;
  }



  /// =========================
  /// RESEND OTP
  /// =========================
  Future<Map<String, dynamic>> resendOtp({
    required String mobileNumber,
  }) {
    return _post("api/resent-otp", {
      "mobile_number": mobileNumber,
    });
  }


  /// =========================
  /// PROFILE (GET)
  /// =========================
  Future<Map<String, dynamic>> getProfile() async {
    final token = await PrefService.getToken();
    final userID = await PrefService.getUserId();
    print("userID:  $userID");

    final res = await _get(
      "api/profile",
      token: token,
      requireAuth: true,
    );

    return res;
  }



  /////
  Future<MomentModel> moment({int page = 1}) async {
    final userId = await PrefService.getUserId();

    final url = userId != null && userId.toString().isNotEmpty
        ? "api/moments-list?user_id=$userId&page=$page"
        : "api/moments-list?page=$page";
    final res = await _get(url);
    final momentModel = MomentModel.fromJson(res);
    print(momentModel.data.data.length);
    print("moment api call");
    print(url);
    if (momentModel.data.data.isNotEmpty) {
      print("moment api call");
      print(url);
      print(momentModel.data.data.first.title);
    }
    return momentModel;
  }
  Future<PlanModel> plans({int page = 1}) async {
    final userId = await PrefService.getUserId();

    final url = userId != null && userId.toString().isNotEmpty
        ? "api/plans-list?user_id=$userId&page=$page"
        : "api/plans-list?page=$page";
    final res = await _get(url);
    final planModel = PlanModel.fromJson(res);
    print(planModel.data.length);
    print("plkan api call");
    print(url);
    if (planModel.data.isNotEmpty) {
      print("plan api call");
      print(url);
      print(planModel.data.first.title);
    }
    return planModel;
  }

  Future<PlanModel> userPlans() async {
    final userId = await PrefService.getUserId();

    final url = userId != null && userId.toString().isNotEmpty
        ? "api/user-plan-list?user_id=$userId"
        : "api/user-plan-list"; // ✅ no param
    final res = await _get(url);
    final userPlanModel = PlanModel.fromJson(res);
    print(userPlanModel.data.length);
    if (userPlanModel.data.isNotEmpty) {

    }
    return userPlanModel;
  }

  Future<InspireModel> inspire({
    String? keyword,
    String? city,
    String? culture,
    String? decorType,
  }) async {
    final userId = await PrefService.getUserId();
    final token = await PrefService.getToken();

    /// ✅ BUILD QUERY PARAMS
    Map<String, String> query = {};

    if (userId != null) query["user_id"] = userId.toString();
    if (keyword != null && keyword.isNotEmpty) query["keyword"] = keyword;
    if (city != null && city.isNotEmpty) query["city"] = city;
    if (culture != null && culture.isNotEmpty) query["culture"] = culture;
    if (decorType != null && decorType.isNotEmpty) {
      query["decor_type"] = decorType;
    }

    /// ✅ DEBUG PRINT (VERY IMPORTANT)
    print("INSPIRE QUERY 👉 $query");

    /// ✅ API CALL (USE YOUR EXISTING _get)
    final res = await _get(
      "api/inspire-list",
      token: token,
      query: query,
    );

    final model = InspireModel.fromJson(res);

    print("INSPIRE COUNT 👉 ${model.data.length}");

    return model;
  }
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String image,
  }) async {
    final token = await PrefService.getToken();
    final userId = await PrefService.getUserId();
    final mobile = await PrefService.getMobile();

    final res = await _post(
      "api/update-profile",
      {
        "user_id": userId,
        "name": name,
        "mobile_number": mobile,
        "image": image,
      },
      token: token,
      requireAuth: true,
    );

    /// ✅ SAVE UPDATED DATA
    await PrefService.saveUser(
      token: token ?? "",
      userId: userId ?? 0,
      name: name,
      image: image,
      mobile: mobile!,
    );

    return res;
  }

  Future<String> uploadFile(File file) async {
    final uri = Uri.parse("$baseUrl/api/file-uploads");

    _log("UPLOAD URL", uri.toString());

    final request = http.MultipartRequest("POST", uri);

    request.files.add(
      await http.MultipartFile.fromPath(
        "file", // ✅ IMPORTANT (as per API)
        file.path,
      ),
    );

    final response = await request.send();
    final resBody = await response.stream.bytesToString();

    _log("UPLOAD RESPONSE", resBody);

    final data = jsonDecode(resBody);

    if (response.statusCode == 200) {
      return data["response"];
    } else {
      throw data["message"] ?? "File upload failed";
    }
  }

  Future<Map<String, dynamic>> logout() async {
    final token = await PrefService.getToken();
    final res = await _post(
      "api/logout",
      {
      },
      token: token,
      requireAuth: true,
    );
    await PrefService.clear();
    return res;
  }

  Future<Map<String, dynamic>> like({
    required int momentId,
}) async {
    final token = await PrefService.getToken();
    final userId = await PrefService.getUserId();
    final res = await _post(
      "api/moment/like",
      {
        "user_id": userId,
        "moment_id": momentId,
      },
      token: token,
      requireAuth: true,
    );
    return res;
  }

  Future<Map<String, dynamic>> save({
    required int momentId,
  }) async {
    final token = await PrefService.getToken();
    final userId = await PrefService.getUserId();
    final res = await _post(
      "api/moment/save",
      {
        "user_id": userId,
        "moment_id": momentId,
      },
      token: token,
      requireAuth: true,
    );
    return res;
  }
  Future<Map<String, dynamic>> share({
    required int momentId,
  }) async {
    final token = await PrefService.getToken();
    final userId = await PrefService.getUserId();
    final res = await _post(
      "api/moment/share?moment_id=$momentId",
      {
      //  "user_id": userId,
       // "moment_id": momentId,
      },
      token: token,
      requireAuth: true,
    );
    print("sharte");
    print(res);
    return res;
  }

  Future<Map<String, dynamic>> download({
    required int momentId,
  }) async {
    final token = await PrefService.getToken();
    final userId = await PrefService.getUserId();
    final res = await _post(
      "api/moment/download",
      {
        "user_id": userId,
        "moment_id": momentId,
      },
      token: token,
      requireAuth: true,
    );
    return res;
  }

  Future<SaveMomentModel> saveList() async {
    final token = await PrefService.getToken();
    final userId = await PrefService.getUserId();
    final res = await _post(
      "api/moment/save-list",
      {
        "user_id": userId,
      },
      token: token,
      requireAuth: true,
    );
    return SaveMomentModel.fromJson(res);
  }

  Future<LikeMomentModel> likeList() async {
    final token = await PrefService.getToken();
    final userId = await PrefService.getUserId();
    final res = await _post(
      "api/moment/like-list",
      {
        "user_id": userId,
      },
      token: token,
      requireAuth: true,
    );
    return LikeMomentModel.fromJson(res);
  }

  Future<ComponentModel> componetList() async {
    final res = await _get("api/componet-list");
    final componentModel = ComponentModel.fromJson(res);
    print("dfgdf gt erg");
    print(res);

    return ComponentModel.fromJson(res);
  }

  String formatDate(String input) {
    final parts = input.split("-");
    return "${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}";
  }

  Future<Map<String, dynamic>> planStep1(WeddingPlanData planData) async {
    final userId = await PrefService.getUserId();

    String? imageUrl;

    /// ✅ CASE 1: New image selected → upload
    if (planData.image != null) {
      imageUrl = await uploadFile(planData.image!);
    }
    /// ✅ CASE 2: Editing → use existing image URL
    else if (planData.imageUrl != null && planData.imageUrl!.isNotEmpty) {
      imageUrl = planData.imageUrl;
    }

    final res = await _post(
      "api/user-plan-step1",
      {
        if (planData.planId != null)
          "plan_id": planData.planId, // ✅ EDIT

        if (userId != null) "user_id": userId,

        "bride_name": planData.brideName,
        "groom_name": planData.groomName,
        "wedding_date": formatDate(planData.date!),
        "city": planData.city,

        /// 🔥 FINAL FIX
        "couple_photo": imageUrl ?? "",

        "function_name": planData.functions,
      },
    );

    return res;
  }

  Future<Map<String, dynamic>> planStep2(
      int planId,
      List<FunctionPlan> functionPlans,
      ) async {
    final functions = functionPlans.map((fp) {
      return {
        "name": fp.functionName,
        "time": fp.time,
        "guest_count": fp.guest,
        "theme": fp.theme,
        "entertainment": fp.entertainments,
        "activities": fp.activities,
      };
    }).toList();

    final res = await _post(
      "api/user-plan-step2",
      {
        "wedding_plans": planId,
        "functions": functions,
      },
    );

    return res;
  }
  Future<Map<String, dynamic>> planStep3(
      WeddingPlanData planData,
      ) async {
    final res = await _post(
      "api/user-plan-step3",
      {
        "wedding_plans": planData.planId,

        "management_team": planData.managementTeam,
        "vendors": planData.vendors,
        "wedding_material": planData.weddingMaterial,
        "support_service": planData.supportService,
      },
    );

    return res;
  }

  Future<Map<String, dynamic>> createMoment({
    required String title,
    required String mediaUrl,
  }) async {
    final userId = await PrefService.getUserId();

    final res = await _post(
      "api/create-momnet",
      {
        "title": title,
        "used_in_weddings_count": 10,
        "media": mediaUrl,
        "user_id": userId,
      },
    );

    return res;
  }

  Future<Map<String, dynamic>> sendMessage({
    required String message,
    String? attachment,
  }) async {
    final userId = await PrefService.getUserId();

    if (userId == null) {
      throw "User not logged in";
    }

    final res = await _post(
      "api/chat/send",
      {
        "sender_id": userId,
        "receiver_id": 2, // ✅ admin fixed
        "message": message,
        if (attachment != null) "attachment": attachment,
      },
   //   requireAuth: true, // ✅ if token required
    );

    return res;
  }
  Future<ChatListModel> getChatList() async {
    final userId = await PrefService.getUserId();

    if (userId == null) {
      throw "User not logged in";
    }

    final res = await _post(
      "api/chat/list",
      {
        "user_id": userId,
        "receiver_id": 2,
      },
    //  requireAuth: true,
    );

    print("sdfgfggfdsfg $res");
    return ChatListModel.fromJson(res);
  }

  Future<Map<String, dynamic>> contactEnquiry({
    required String subject,
    required String message,
    required String mobile,
  }) async {
    final userId = await PrefService.getMobile();

    final res = await _post(
      "api/contact-enquiry",
      {
        "subject": subject,
        "message": message,
        "mobile_number": mobile
      },
    );
    return res;
  }

  Future<Map<String, dynamic>> deleteAccount({
    required String reason,
  }) async {
    final userId = await PrefService.getUserId();
    final userName = await PrefService.getName();

    final res = await _post(
      "api/delete-account",
      {
        "user_id": userId,
        "user_name": userName,
        "reason": reason
      },
    );
    await PrefService.clear();
    return res;
  }

}