import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'profile_setup_widget.dart' show ProfileSetupWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ProfileSetupModel extends FlutterFlowModel<ProfileSetupWidget> {
  ///  Local state fields for this page.

  double? bmi = 0.0;

  String? bmiDisplayText = 'N/A';

  ///  State fields for stateful widgets in this page.

  // State field(s) for nameField widget.
  FocusNode? nameFieldFocusNode;
  TextEditingController? nameFieldTextController;
  String? Function(BuildContext, String?)? nameFieldTextControllerValidator;
  // State field(s) for ageField widget.
  FocusNode? ageFieldFocusNode;
  TextEditingController? ageFieldTextController;
  String? Function(BuildContext, String?)? ageFieldTextControllerValidator;
  // State field(s) for genderField widget.
  String? genderFieldValue;
  FormFieldController<String>? genderFieldValueController;
  // State field(s) for cnicField widget.
  FocusNode? cnicFieldFocusNode;
  TextEditingController? cnicFieldTextController;
  String? Function(BuildContext, String?)? cnicFieldTextControllerValidator;
  // State field(s) for addressField widget.
  FocusNode? addressFieldFocusNode;
  TextEditingController? addressFieldTextController;
  String? Function(BuildContext, String?)? addressFieldTextControllerValidator;
  // State field(s) for weightField widget.
  FocusNode? weightFieldFocusNode;
  TextEditingController? weightFieldTextController;
  String? Function(BuildContext, String?)? weightFieldTextControllerValidator;
  // State field(s) for heightField widget.
  FocusNode? heightFieldFocusNode;
  TextEditingController? heightFieldTextController;
  String? Function(BuildContext, String?)? heightFieldTextControllerValidator;
  // State field(s) for nextOfKinNameField widget.
  FocusNode? nextOfKinNameFieldFocusNode;
  TextEditingController? nextOfKinNameFieldTextController;
  String? Function(BuildContext, String?)?
      nextOfKinNameFieldTextControllerValidator;
  // State field(s) for nextOfKinRelationField widget.
  FocusNode? nextOfKinRelationFieldFocusNode;
  TextEditingController? nextOfKinRelationFieldTextController;
  String? Function(BuildContext, String?)?
      nextOfKinRelationFieldTextControllerValidator;
  // State field(s) for nextOfKinWhatsappField widget.
  FocusNode? nextOfKinWhatsappFieldFocusNode;
  TextEditingController? nextOfKinWhatsappFieldTextController;
  String? Function(BuildContext, String?)?
      nextOfKinWhatsappFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (UpsertPatientProfileEdge)] action in saveButton widget.
  ApiCallResponse? upsertPatientProfileCall;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    nameFieldFocusNode?.dispose();
    nameFieldTextController?.dispose();

    ageFieldFocusNode?.dispose();
    ageFieldTextController?.dispose();

    cnicFieldFocusNode?.dispose();
    cnicFieldTextController?.dispose();

    addressFieldFocusNode?.dispose();
    addressFieldTextController?.dispose();

    weightFieldFocusNode?.dispose();
    weightFieldTextController?.dispose();

    heightFieldFocusNode?.dispose();
    heightFieldTextController?.dispose();

    nextOfKinNameFieldFocusNode?.dispose();
    nextOfKinNameFieldTextController?.dispose();

    nextOfKinRelationFieldFocusNode?.dispose();
    nextOfKinRelationFieldTextController?.dispose();

    nextOfKinWhatsappFieldFocusNode?.dispose();
    nextOfKinWhatsappFieldTextController?.dispose();
  }
}
