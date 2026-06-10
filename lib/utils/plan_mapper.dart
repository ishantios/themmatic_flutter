

import 'package:thematic_events/data/models/wedding_plan_data.dart';
// import '../data/models/wedding_plan_response.dart' as response;
// import '../data/models/wedding_plan_response.dart' as user;
// import '../data/models/wedding_plan_response.dart' as admin;

import 'package:thematic_events/data/models/plans_model.dart' as admin;
import 'package:thematic_events/data/models/plans_model.dart' as user;
import 'package:thematic_events/data/models/wedding_plan_response.dart' as response;


WeddingPlanData mapToUI(response.WeddingPlan plan) {
  return WeddingPlanData(
    planId: plan.id,
    brideName: plan.brideName,
    groomName: plan.groomName,
    date: plan.weddingDate,
    city: plan.city,
    functions: plan.functionName,

    functionPlans: plan.functionDetails.map((e) {
      return FunctionPlan(
        functionName: e.functionName,
        time: e.time,
        guest: e.guest,
        theme: e.theme,
        entertainments: e.entertainment,
        activities: e.activities,
      );
    }).toList(),

    managementTeam: plan.managementTeam,
    vendors: plan.vendors,
    weddingMaterial: plan.weddingMaterial,
    supportService: plan.supportService,
    pdfUrl: plan.pdfUrl,
  );
}


String formatDate(DateTime date) {
  return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
}

WeddingPlanData mapUserPlanToUI(user.WeddingPlan plan) {
  return WeddingPlanData(
    planId: plan.id,
    brideName: plan.brideName,
    groomName: plan.groomName,
    date: formatDate(plan.weddingDate!),
    city: plan.city,
    functions: plan.functions,

    functionPlans: plan.functionDetails.map((e) {
      return FunctionPlan(
        functionName: e.functionName,
        time: e.functionTime,
        guest: e.guestCount,
        theme: e.theme,
        entertainments: e.entertainment,
        activities: e.activities,
      );
    }).toList(),

    managementTeam: plan.managementTeam,
    vendors: plan.vendors,
    weddingMaterial: plan.weddingMaterial,
    supportService: plan.supportService,
    pdfUrl: plan.pdfUrl,
    imageUrl: plan.couplePhoto,

  );
}

WeddingPlanData mapAdminPlanToUI(admin.WeddingPlan plan) {
  return WeddingPlanData(
    planId: null,
   // planId: plan.id,
    brideName: "",
    groomName: "",
  //  date: formatDate(plan.weddingDate!),
    date: "",
   // city: plan.city,
    city: "",
    functions: plan.functions,


    functionPlans: plan.functionDetails.map((e) {
      return FunctionPlan(
        functionName: e.functionName,
        time: e.functionTime,
        guest: e.guestCount,
        theme: e.theme,
        entertainments: e.entertainment,
        activities: e.activities,
      );
    }).toList(),
    managementTeam: plan.managementTeam,
    vendors: plan.vendors,
    weddingMaterial: plan.weddingMaterial,
    supportService: plan.supportService,
    imageUrl: null,
      image: null,
    //  imageUrl: plan.couplePhoto,
  );
}