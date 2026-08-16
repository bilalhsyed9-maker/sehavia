import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'medical_history_widget.dart' show MedicalHistoryWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MedicalHistoryModel extends FlutterFlowModel<MedicalHistoryWidget> {
  ///  Local state fields for this page.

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

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetAllergiesEdge)] action in MedicalHistory widget.
  ApiCallResponse? allergiesCall;
  // Stores action output result for [Backend Call - API (GetMedicalConditionsEdge)] action in MedicalHistory widget.
  ApiCallResponse? conditionsCall;
  // Stores action output result for [Backend Call - API (GetFamilyHistoryEdge)] action in MedicalHistory widget.
  ApiCallResponse? familyHistoryCall;
  // Stores action output result for [Backend Call - API (GetSurgicalHistoryEdge)] action in MedicalHistory widget.
  ApiCallResponse? surgicalHistoryCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteAllergyButton widget.
  List<AllergiesRow>? deletedAllergy;
  // State field(s) for newAllergyDrugField widget.
  FocusNode? newAllergyDrugFieldFocusNode;
  TextEditingController? newAllergyDrugFieldTextController;
  String? Function(BuildContext, String?)?
      newAllergyDrugFieldTextControllerValidator;
  // State field(s) for newAllergyReactionField widget.
  FocusNode? newAllergyReactionFieldFocusNode;
  TextEditingController? newAllergyReactionFieldTextController;
  String? Function(BuildContext, String?)?
      newAllergyReactionFieldTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in addAllergyButton widget.
  AllergiesRow? newAllergy;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteConditionButton widget.
  List<MedicalConditionsRow>? deletedCondition;
  // State field(s) for newConditionNameField widget.
  String? newConditionNameFieldValue;
  FormFieldController<String>? newConditionNameFieldValueController;
  // State field(s) for newConditionOtherField widget.
  FocusNode? newConditionOtherFieldFocusNode;
  TextEditingController? newConditionOtherFieldTextController;
  String? Function(BuildContext, String?)?
      newConditionOtherFieldTextControllerValidator;
  // State field(s) for newConditionYearField widget.
  FocusNode? newConditionYearFieldFocusNode;
  TextEditingController? newConditionYearFieldTextController;
  String? Function(BuildContext, String?)?
      newConditionYearFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (AddMedicalConditionEdge)] action in addConditionButton widget.
  ApiCallResponse? addConditionCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteFamilyHistoryButton widget.
  List<FamilyHistoryRow>? deletedFamilyHistory;
  // State field(s) for newFamilyRelationField widget.
  String? newFamilyRelationFieldValue;
  FormFieldController<String>? newFamilyRelationFieldValueController;
  // State field(s) for newFamilyConditionField widget.
  FocusNode? newFamilyConditionFieldFocusNode;
  TextEditingController? newFamilyConditionFieldTextController;
  String? Function(BuildContext, String?)?
      newFamilyConditionFieldTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in addFamilyHistoryButton widget.
  FamilyHistoryRow? newFamilyHistory;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteSurgicalHistoryButton widget.
  List<SurgicalHistoryRow>? deletedSurgicalHistory;
  // State field(s) for newSurgeryNameField widget.
  FocusNode? newSurgeryNameFieldFocusNode;
  TextEditingController? newSurgeryNameFieldTextController;
  String? Function(BuildContext, String?)?
      newSurgeryNameFieldTextControllerValidator;
  // State field(s) for newSurgeryYearField widget.
  FocusNode? newSurgeryYearFieldFocusNode;
  TextEditingController? newSurgeryYearFieldTextController;
  String? Function(BuildContext, String?)?
      newSurgeryYearFieldTextControllerValidator;
  // State field(s) for newSurgeryComplicationsField widget.
  FocusNode? newSurgeryComplicationsFieldFocusNode;
  TextEditingController? newSurgeryComplicationsFieldTextController;
  String? Function(BuildContext, String?)?
      newSurgeryComplicationsFieldTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in addSurgicalHistoryButton widget.
  SurgicalHistoryRow? newSurgicalHistory;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    newAllergyDrugFieldFocusNode?.dispose();
    newAllergyDrugFieldTextController?.dispose();

    newAllergyReactionFieldFocusNode?.dispose();
    newAllergyReactionFieldTextController?.dispose();

    newConditionOtherFieldFocusNode?.dispose();
    newConditionOtherFieldTextController?.dispose();

    newConditionYearFieldFocusNode?.dispose();
    newConditionYearFieldTextController?.dispose();

    newFamilyConditionFieldFocusNode?.dispose();
    newFamilyConditionFieldTextController?.dispose();

    newSurgeryNameFieldFocusNode?.dispose();
    newSurgeryNameFieldTextController?.dispose();

    newSurgeryYearFieldFocusNode?.dispose();
    newSurgeryYearFieldTextController?.dispose();

    newSurgeryComplicationsFieldFocusNode?.dispose();
    newSurgeryComplicationsFieldTextController?.dispose();
  }
}
