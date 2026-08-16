import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'doctor_profile_setup_widget.dart' show DoctorProfileSetupWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DoctorProfileSetupModel
    extends FlutterFlowModel<DoctorProfileSetupWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for doctorNameField widget.
  FocusNode? doctorNameFieldFocusNode;
  TextEditingController? doctorNameFieldTextController;
  String? Function(BuildContext, String?)?
      doctorNameFieldTextControllerValidator;
  // State field(s) for doctorSpecialtyField widget.
  FocusNode? doctorSpecialtyFieldFocusNode;
  TextEditingController? doctorSpecialtyFieldTextController;
  String? Function(BuildContext, String?)?
      doctorSpecialtyFieldTextControllerValidator;
  // State field(s) for doctorPmdcField widget.
  FocusNode? doctorPmdcFieldFocusNode;
  TextEditingController? doctorPmdcFieldTextController;
  String? Function(BuildContext, String?)?
      doctorPmdcFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (UpsertDoctorProfileEdge)] action in saveDoctorProfileButton widget.
  ApiCallResponse? upsertDoctorProfileCall;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    doctorNameFieldFocusNode?.dispose();
    doctorNameFieldTextController?.dispose();

    doctorSpecialtyFieldFocusNode?.dispose();
    doctorSpecialtyFieldTextController?.dispose();

    doctorPmdcFieldFocusNode?.dispose();
    doctorPmdcFieldTextController?.dispose();
  }
}
