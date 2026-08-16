import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'add_medication_widget.dart' show AddMedicationWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class AddMedicationModel extends FlutterFlowModel<AddMedicationWidget> {
  ///  Local state fields for this page.

  List<DrugSuggestionEntryStruct> drugSuggestions = [];
  void addToDrugSuggestions(DrugSuggestionEntryStruct item) =>
      drugSuggestions.add(item);
  void removeFromDrugSuggestions(DrugSuggestionEntryStruct item) =>
      drugSuggestions.remove(item);
  void removeAtIndexFromDrugSuggestions(int index) =>
      drugSuggestions.removeAt(index);
  void insertAtIndexInDrugSuggestions(
          int index, DrugSuggestionEntryStruct item) =>
      drugSuggestions.insert(index, item);
  void updateDrugSuggestionsAtIndex(
          int index, Function(DrugSuggestionEntryStruct) updateFn) =>
      drugSuggestions[index] = updateFn(drugSuggestions[index]);

  String? searchQueryText = '';

  ///  State fields for stateful widgets in this page.

  // State field(s) for drugSearchField widget.
  FocusNode? drugSearchFieldFocusNode;
  TextEditingController? drugSearchFieldTextController;
  String? Function(BuildContext, String?)?
      drugSearchFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (SearchDrugsEdge)] action in drugSearchField widget.
  ApiCallResponse? searchDrugsCall;
  // State field(s) for medNameField widget.
  FocusNode? medNameFieldFocusNode;
  TextEditingController? medNameFieldTextController;
  String? Function(BuildContext, String?)? medNameFieldTextControllerValidator;
  // State field(s) for medDosageField widget.
  FocusNode? medDosageFieldFocusNode;
  TextEditingController? medDosageFieldTextController;
  String? Function(BuildContext, String?)?
      medDosageFieldTextControllerValidator;
  // State field(s) for medFrequencyField widget.
  String? medFrequencyFieldValue;
  FormFieldController<String>? medFrequencyFieldValueController;
  // State field(s) for medStatusField widget.
  String? medStatusFieldValue;
  FormFieldController<String>? medStatusFieldValueController;
  // State field(s) for medScheduleTimeField widget.
  String? medScheduleTimeFieldValue;
  FormFieldController<String>? medScheduleTimeFieldValueController;
  // Stores action output result for [Backend Call - API (AddMedicationEdge)] action in saveMedicationButton widget.
  ApiCallResponse? newMedicationCall;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    drugSearchFieldFocusNode?.dispose();
    drugSearchFieldTextController?.dispose();

    medNameFieldFocusNode?.dispose();
    medNameFieldTextController?.dispose();

    medDosageFieldFocusNode?.dispose();
    medDosageFieldTextController?.dispose();
  }
}
