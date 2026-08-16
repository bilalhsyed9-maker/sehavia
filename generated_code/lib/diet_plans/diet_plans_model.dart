import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'diet_plans_widget.dart' show DietPlansWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DietPlansModel extends FlutterFlowModel<DietPlansWidget> {
  ///  Local state fields for this page.

  List<DietPlanEntryStruct> plans = [];
  void addToPlans(DietPlanEntryStruct item) => plans.add(item);
  void removeFromPlans(DietPlanEntryStruct item) => plans.remove(item);
  void removeAtIndexFromPlans(int index) => plans.removeAt(index);
  void insertAtIndexInPlans(int index, DietPlanEntryStruct item) =>
      plans.insert(index, item);
  void updatePlansAtIndex(int index, Function(DietPlanEntryStruct) updateFn) =>
      plans[index] = updateFn(plans[index]);

  bool? isGenerating = false;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetDietPlansEdge)] action in DietPlans widget.
  ApiCallResponse? plansCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteDietPlanButton widget.
  List<DietPlansRow>? deletedDietPlan;
  // Stores action output result for [Backend Call - API (GenerateDietPlanEdge)] action in generateDietPlanButton widget.
  ApiCallResponse? generateCall;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
