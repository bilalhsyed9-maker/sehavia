import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'doctor_dashboard_widget.dart' show DoctorDashboardWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DoctorDashboardModel extends FlutterFlowModel<DoctorDashboardWidget> {
  ///  Local state fields for this page.

  List<LinkedPatientEntryStruct> linkedPatients = [];
  void addToLinkedPatients(LinkedPatientEntryStruct item) =>
      linkedPatients.add(item);
  void removeFromLinkedPatients(LinkedPatientEntryStruct item) =>
      linkedPatients.remove(item);
  void removeAtIndexFromLinkedPatients(int index) =>
      linkedPatients.removeAt(index);
  void insertAtIndexInLinkedPatients(
          int index, LinkedPatientEntryStruct item) =>
      linkedPatients.insert(index, item);
  void updateLinkedPatientsAtIndex(
          int index, Function(LinkedPatientEntryStruct) updateFn) =>
      linkedPatients[index] = updateFn(linkedPatients[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetLinkedPatientsForDoctorEdge)] action in DoctorDashboard widget.
  ApiCallResponse? linkedPatientsCall;
  // State field(s) for searchCnicField widget.
  FocusNode? searchCnicFieldFocusNode;
  TextEditingController? searchCnicFieldTextController;
  String? Function(BuildContext, String?)?
      searchCnicFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (RequestPatientLinkEdge)] action in requestPatientLinkButton widget.
  ApiCallResponse? requestPatientLinkCall;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    searchCnicFieldFocusNode?.dispose();
    searchCnicFieldTextController?.dispose();
  }
}
