import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'dashboard_widget.dart' show DashboardWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DashboardModel extends FlutterFlowModel<DashboardWidget> {
  ///  Local state fields for this page.

  PatientsRow? patientRecord;

  List<BpReadingStruct> bpHistory = [];
  void addToBpHistory(BpReadingStruct item) => bpHistory.add(item);
  void removeFromBpHistory(BpReadingStruct item) => bpHistory.remove(item);
  void removeAtIndexFromBpHistory(int index) => bpHistory.removeAt(index);
  void insertAtIndexInBpHistory(int index, BpReadingStruct item) =>
      bpHistory.insert(index, item);
  void updateBpHistoryAtIndex(int index, Function(BpReadingStruct) updateFn) =>
      bpHistory[index] = updateFn(bpHistory[index]);

  List<SugarReadingStruct> sugarHistory = [];
  void addToSugarHistory(SugarReadingStruct item) => sugarHistory.add(item);
  void removeFromSugarHistory(SugarReadingStruct item) =>
      sugarHistory.remove(item);
  void removeAtIndexFromSugarHistory(int index) => sugarHistory.removeAt(index);
  void insertAtIndexInSugarHistory(int index, SugarReadingStruct item) =>
      sugarHistory.insert(index, item);
  void updateSugarHistoryAtIndex(
          int index, Function(SugarReadingStruct) updateFn) =>
      sugarHistory[index] = updateFn(sugarHistory[index]);

  String? dbBmiDisplayText = 'N/A';

  List<MedicationEntryStruct> medications = [];
  void addToMedications(MedicationEntryStruct item) => medications.add(item);
  void removeFromMedications(MedicationEntryStruct item) =>
      medications.remove(item);
  void removeAtIndexFromMedications(int index) => medications.removeAt(index);
  void insertAtIndexInMedications(int index, MedicationEntryStruct item) =>
      medications.insert(index, item);
  void updateMedicationsAtIndex(
          int index, Function(MedicationEntryStruct) updateFn) =>
      medications[index] = updateFn(medications[index]);

  String? patientNameDisplay = '';

  int? patientAgeDisplay = 0;

  String? patientGenderDisplay = '';

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetBpHistoryEdge)] action in Dashboard widget.
  ApiCallResponse? bpHistoryCall;
  // Stores action output result for [Backend Call - API (GetSugarHistoryEdge)] action in Dashboard widget.
  ApiCallResponse? sugarHistoryCall;
  // Stores action output result for [Backend Call - API (GetPatientSummaryEdge)] action in Dashboard widget.
  ApiCallResponse? patientSummaryCall;
  // Stores action output result for [Backend Call - API (GetMedicationsEdge)] action in Dashboard widget.
  ApiCallResponse? medicationsCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteBpReadingButton widget.
  List<VitalsBpRow>? deletedBpReading;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteSugarReadingButton widget.
  List<VitalsSugarRow>? deletedSugarReading;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
