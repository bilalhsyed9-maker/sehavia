import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/index.dart';
import 'edit_medication_widget.dart' show EditMedicationWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditMedicationModel extends FlutterFlowModel<EditMedicationWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for editMedNameField widget.
  FocusNode? editMedNameFieldFocusNode;
  TextEditingController? editMedNameFieldTextController;
  String? Function(BuildContext, String?)?
      editMedNameFieldTextControllerValidator;
  // State field(s) for editMedDosageField widget.
  FocusNode? editMedDosageFieldFocusNode;
  TextEditingController? editMedDosageFieldTextController;
  String? Function(BuildContext, String?)?
      editMedDosageFieldTextControllerValidator;
  // State field(s) for editMedFrequencyField widget.
  String? editMedFrequencyFieldValue;
  FormFieldController<String>? editMedFrequencyFieldValueController;
  // State field(s) for editMedStatusField widget.
  String? editMedStatusFieldValue;
  FormFieldController<String>? editMedStatusFieldValueController;
  // Stores action output result for [Backend Call - Update Row(s)] action in saveMedicationChangesButton widget.
  List<MedicationsRow>? updatedMedication;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteMedicationButton widget.
  List<MedicationsRow>? deletedMedication;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    editMedNameFieldFocusNode?.dispose();
    editMedNameFieldTextController?.dispose();

    editMedDosageFieldFocusNode?.dispose();
    editMedDosageFieldTextController?.dispose();
  }
}
