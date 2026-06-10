//
// class UserPlanModel {
//   final bool status;
//   final String message;
//   final List<UserWeddingPlan> data;
//
//   UserPlanModel({
//     required this.status,
//     required this.message,
//     required this.data,
//   });
//
//   factory UserPlanModel.fromJson(Map<String, dynamic> json) {
//     return UserPlanModel(
//       status: json['status'] ?? false,
//       message: json['message'] ?? '',
//       data: (json['data'] as List? ?? [])
//           .map((e) => UserWeddingPlan.fromJson(e))
//           .toList(),
//     );
//   }
// }
//
// class UserWeddingPlan {
//   final int id;
//   final int userId;
//
//   final String? brideName;
//   final String? groomName;
//   final DateTime? weddingDate;
//   final String? city;
//   final String? couplePhoto;
//
//   final bool step1Complete;
//   final bool step2Complete;
//   final bool step3Complete;
//
//   final List<String> functionNames;
//
//   final String? managementTeam;
//   final String? vendors;
//   final String? weddingMaterial;
//   final String? supportService;
//
//   final String? pdfUrl;
//
//   final String? title;
//   final String? description;
//
//   final List<UserFunctionDetail> functions;
//
//   final DateTime? createdAt;
//   final DateTime? updatedAt;
//
//   UserWeddingPlan({
//     required this.id,
//     required this.userId,
//     this.brideName,
//     this.groomName,
//     this.weddingDate,
//     this.city,
//     this.couplePhoto,
//     required this.step1Complete,
//     required this.step2Complete,
//     required this.step3Complete,
//     required this.functionNames,
//     this.managementTeam,
//     this.vendors,
//     this.weddingMaterial,
//     this.supportService,
//     this.pdfUrl,
//     this.title,
//     this.description,
//     required this.functions,
//     this.createdAt,
//     this.updatedAt,
//   });
//
//   factory UserWeddingPlan.fromJson(Map<String, dynamic> json) {
//     return UserWeddingPlan(
//       id: json['id'] ?? 0,
//       userId: int.tryParse(json['user_id']?.toString() ?? '0') ?? 0,
//
//       brideName: json['bride_name'],
//       groomName: json['groom_name'],
//       weddingDate: json['wedding_date'] != null
//           ? DateTime.tryParse(json['wedding_date'])
//           : null,
//       city: json['city'],
//       couplePhoto: json['couple_photo'],
//
//       step1Complete: json['step1_complete'] ?? false,
//       step2Complete: json['step2_complete'] ?? false,
//       step3Complete: json['step3_complete'] ?? false,
//
//       /// 🔥 STRING → LIST
//       functionNames: (json['function_name'] ?? '')
//           .toString()
//           .split(',')
//           .where((e) => e.isNotEmpty)
//           .toList(),
//
//       managementTeam: json['management_team'],
//       vendors: json['vendors'],
//       weddingMaterial: json['wedding_material'],
//       supportService: json['support_service'],
//
//       pdfUrl: json['pdf_url'],
//
//       title: json['title'],
//       description: json['description'],
//
//       functions: (json['functions'] as List? ?? [])
//           .map((e) => UserFunctionDetail.fromJson(e))
//           .toList(),
//
//       createdAt: json['created_at'] != null
//           ? DateTime.tryParse(json['created_at'])
//           : null,
//
//       updatedAt: json['updated_at'] != null
//           ? DateTime.tryParse(json['updated_at'])
//           : null,
//     );
//   }
// }
//
// class UserFunctionDetail {
//   final int id;
//   final int weddingPlanId;
//
//   final String functionName;
//   final String? functionTime;
//   final int? guestCount;
//
//   final String? themePreference;
//   final List<String> entertainment;
//   final List<String> activities;
//
//   UserFunctionDetail({
//     required this.id,
//     required this.weddingPlanId,
//     required this.functionName,
//     this.functionTime,
//     this.guestCount,
//     this.themePreference,
//     required this.entertainment,
//     required this.activities,
//   });
//
//   factory UserFunctionDetail.fromJson(Map<String, dynamic> json) {
//     return UserFunctionDetail(
//       id: json['id'] ?? 0,
//       weddingPlanId:
//       int.tryParse(json['wedding_plan_id']?.toString() ?? '0') ?? 0,
//
//       functionName: json['function_name'] ?? '',
//       functionTime: json['function_time'],
//
//       guestCount:
//       int.tryParse(json['guest_count']?.toString() ?? '0'),
//       themePreference: json['theme_preference'],
//
//       /// 🔥 STRING → LIST
//       entertainment: (json['entertainment'] ?? '')
//           .toString()
//           .split(',')
//           .where((e) => e.isNotEmpty)
//           .toList(),
//
//       activities: (json['activities'] ?? '')
//           .toString()
//           .split(',')
//           .where((e) => e.isNotEmpty)
//           .toList(),
//     );
//   }
// }