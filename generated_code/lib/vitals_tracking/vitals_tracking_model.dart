import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'vitals_tracking_widget.dart' show VitalsTrackingWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class VitalsTrackingModel extends FlutterFlowModel<VitalsTrackingWidget> {
  ///  Local state fields for this page.

  String? bpAlertTier = '';

  String? sugarAlertTier = '';

  ///  State fields for stateful widgets in this page.

  // State field(s) for systolicField widget.
  FocusNode? systolicFieldFocusNode;
  TextEditingController? systolicFieldTextController;
  String? Function(BuildContext, String?)? systolicFieldTextControllerValidator;
  // State field(s) for diastolicField widget.
  FocusNode? diastolicFieldFocusNode;
  TextEditingController? diastolicFieldTextController;
  String? Function(BuildContext, String?)?
      diastolicFieldTextControllerValidator;
  // State field(s) for bpArmField widget.
  String? bpArmFieldValue;
  FormFieldController<String>? bpArmFieldValueController;
  // State field(s) for bpPositionField widget.
  String? bpPositionFieldValue;
  FormFieldController<String>? bpPositionFieldValueController;
  // State field(s) for bpTimeOfDayField widget.
  String? bpTimeOfDayFieldValue;
  FormFieldController<String>? bpTimeOfDayFieldValueController;
  // Stores action output result for [Backend Call - Insert Row] action in saveBpButton widget.
  VitalsBpRow? newBpReading;
  // State field(s) for sugarValueField widget.
  FocusNode? sugarValueFieldFocusNode;
  TextEditingController? sugarValueFieldTextController;
  String? Function(BuildContext, String?)?
      sugarValueFieldTextControllerValidator;
  // State field(s) for sugarContextField widget.
  String? sugarContextFieldValue;
  FormFieldController<String>? sugarContextFieldValueController;
  // Stores action output result for [Backend Call - Insert Row] action in saveSugarButton widget.
  VitalsSugarRow? newSugarReading;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    systolicFieldFocusNode?.dispose();
    systolicFieldTextController?.dispose();

    diastolicFieldFocusNode?.dispose();
    diastolicFieldTextController?.dispose();

    sugarValueFieldFocusNode?.dispose();
    sugarValueFieldTextController?.dispose();
  }
}
