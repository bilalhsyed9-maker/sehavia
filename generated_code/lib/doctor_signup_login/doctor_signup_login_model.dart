import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'doctor_signup_login_widget.dart' show DoctorSignupLoginWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DoctorSignupLoginModel extends FlutterFlowModel<DoctorSignupLoginWidget> {
  ///  Local state fields for this page.

  bool? showDoctorSignUp = false;

  ///  State fields for stateful widgets in this page.

  // State field(s) for doctorSignInEmail widget.
  FocusNode? doctorSignInEmailFocusNode;
  TextEditingController? doctorSignInEmailTextController;
  String? Function(BuildContext, String?)?
      doctorSignInEmailTextControllerValidator;
  // State field(s) for doctorSignInPassword widget.
  FocusNode? doctorSignInPasswordFocusNode;
  TextEditingController? doctorSignInPasswordTextController;
  late bool doctorSignInPasswordVisibility;
  String? Function(BuildContext, String?)?
      doctorSignInPasswordTextControllerValidator;
  // State field(s) for doctorSignUpEmail widget.
  FocusNode? doctorSignUpEmailFocusNode;
  TextEditingController? doctorSignUpEmailTextController;
  String? Function(BuildContext, String?)?
      doctorSignUpEmailTextControllerValidator;
  // State field(s) for doctorSignUpPassword widget.
  FocusNode? doctorSignUpPasswordFocusNode;
  TextEditingController? doctorSignUpPasswordTextController;
  late bool doctorSignUpPasswordVisibility;
  String? Function(BuildContext, String?)?
      doctorSignUpPasswordTextControllerValidator;

  @override
  void initState(BuildContext context) {
    doctorSignInPasswordVisibility = false;
    doctorSignUpPasswordVisibility = false;
  }

  @override
  void dispose() {
    doctorSignInEmailFocusNode?.dispose();
    doctorSignInEmailTextController?.dispose();

    doctorSignInPasswordFocusNode?.dispose();
    doctorSignInPasswordTextController?.dispose();

    doctorSignUpEmailFocusNode?.dispose();
    doctorSignUpEmailTextController?.dispose();

    doctorSignUpPasswordFocusNode?.dispose();
    doctorSignUpPasswordTextController?.dispose();
  }
}
