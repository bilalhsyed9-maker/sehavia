import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import 'doctor_patient_detail_widget.dart' show DoctorPatientDetailWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DoctorPatientDetailModel
    extends FlutterFlowModel<DoctorPatientDetailWidget> {
  ///  Local state fields for this page.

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

  List<AllergyEntryStruct> allergies = [];
  void addToAllergies(AllergyEntryStruct item) => allergies.add(item);
  void removeFromAllergies(AllergyEntryStruct item) => allergies.remove(item);
  void removeAtIndexFromAllergies(int index) => allergies.removeAt(index);
  void insertAtIndexInAllergies(int index, AllergyEntryStruct item) =>
      allergies.insert(index, item);
  void updateAllergiesAtIndex(
          int index, Function(AllergyEntryStruct) updateFn) =>
      allergies[index] = updateFn(allergies[index]);

  List<ConditionEntryStruct> conditions = [];
  void addToConditions(ConditionEntryStruct item) => conditions.add(item);
  void removeFromConditions(ConditionEntryStruct item) =>
      conditions.remove(item);
  void removeAtIndexFromConditions(int index) => conditions.removeAt(index);
  void insertAtIndexInConditions(int index, ConditionEntryStruct item) =>
      conditions.insert(index, item);
  void updateConditionsAtIndex(
          int index, Function(ConditionEntryStruct) updateFn) =>
      conditions[index] = updateFn(conditions[index]);

  List<FamilyHistoryEntryStruct> familyHistory = [];
  void addToFamilyHistory(FamilyHistoryEntryStruct item) =>
      familyHistory.add(item);
  void removeFromFamilyHistory(FamilyHistoryEntryStruct item) =>
      familyHistory.remove(item);
  void removeAtIndexFromFamilyHistory(int index) =>
      familyHistory.removeAt(index);
  void insertAtIndexInFamilyHistory(int index, FamilyHistoryEntryStruct item) =>
      familyHistory.insert(index, item);
  void updateFamilyHistoryAtIndex(
          int index, Function(FamilyHistoryEntryStruct) updateFn) =>
      familyHistory[index] = updateFn(familyHistory[index]);

  List<SurgicalHistoryEntryStruct> surgicalHistory = [];
  void addToSurgicalHistory(SurgicalHistoryEntryStruct item) =>
      surgicalHistory.add(item);
  void removeFromSurgicalHistory(SurgicalHistoryEntryStruct item) =>
      surgicalHistory.remove(item);
  void removeAtIndexFromSurgicalHistory(int index) =>
      surgicalHistory.removeAt(index);
  void insertAtIndexInSurgicalHistory(
          int index, SurgicalHistoryEntryStruct item) =>
      surgicalHistory.insert(index, item);
  void updateSurgicalHistoryAtIndex(
          int index, Function(SurgicalHistoryEntryStruct) updateFn) =>
      surgicalHistory[index] = updateFn(surgicalHistory[index]);

  List<ReportEntryStruct> reports = [];
  void addToReports(ReportEntryStruct item) => reports.add(item);
  void removeFromReports(ReportEntryStruct item) => reports.remove(item);
  void removeAtIndexFromReports(int index) => reports.removeAt(index);
  void insertAtIndexInReports(int index, ReportEntryStruct item) =>
      reports.insert(index, item);
  void updateReportsAtIndex(int index, Function(ReportEntryStruct) updateFn) =>
      reports[index] = updateFn(reports[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetBpHistoryForDoctorEdge)] action in DoctorPatientDetail widget.
  ApiCallResponse? bpHistoryCall;
  // Stores action output result for [Backend Call - API (GetSugarHistoryForDoctorEdge)] action in DoctorPatientDetail widget.
  ApiCallResponse? sugarHistoryCall;
  // Stores action output result for [Backend Call - API (GetMedicationsForDoctorEdge)] action in DoctorPatientDetail widget.
  ApiCallResponse? medicationsCall;
  // Stores action output result for [Backend Call - API (GetAllergiesForDoctorEdge)] action in DoctorPatientDetail widget.
  ApiCallResponse? allergiesCall;
  // Stores action output result for [Backend Call - API (GetMedicalConditionsForDoctorEdge)] action in DoctorPatientDetail widget.
  ApiCallResponse? conditionsCall;
  // Stores action output result for [Backend Call - API (GetFamilyHistoryForDoctorEdge)] action in DoctorPatientDetail widget.
  ApiCallResponse? familyHistoryCall;
  // Stores action output result for [Backend Call - API (GetSurgicalHistoryForDoctorEdge)] action in DoctorPatientDetail widget.
  ApiCallResponse? surgicalHistoryCall;
  // Stores action output result for [Backend Call - API (GetReportsForDoctorEdge)] action in DoctorPatientDetail widget.
  ApiCallResponse? reportsCall;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
