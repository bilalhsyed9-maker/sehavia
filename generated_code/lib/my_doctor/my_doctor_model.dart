import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'my_doctor_widget.dart' show MyDoctorWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MyDoctorModel extends FlutterFlowModel<MyDoctorWidget> {
  ///  Local state fields for this page.

  List<LinkedDoctorEntryStruct> linkedDoctors = [];
  void addToLinkedDoctors(LinkedDoctorEntryStruct item) =>
      linkedDoctors.add(item);
  void removeFromLinkedDoctors(LinkedDoctorEntryStruct item) =>
      linkedDoctors.remove(item);
  void removeAtIndexFromLinkedDoctors(int index) =>
      linkedDoctors.removeAt(index);
  void insertAtIndexInLinkedDoctors(int index, LinkedDoctorEntryStruct item) =>
      linkedDoctors.insert(index, item);
  void updateLinkedDoctorsAtIndex(
          int index, Function(LinkedDoctorEntryStruct) updateFn) =>
      linkedDoctors[index] = updateFn(linkedDoctors[index]);

  List<DoctorEntryStruct> allDoctors = [];
  void addToAllDoctors(DoctorEntryStruct item) => allDoctors.add(item);
  void removeFromAllDoctors(DoctorEntryStruct item) => allDoctors.remove(item);
  void removeAtIndexFromAllDoctors(int index) => allDoctors.removeAt(index);
  void insertAtIndexInAllDoctors(int index, DoctorEntryStruct item) =>
      allDoctors.insert(index, item);
  void updateAllDoctorsAtIndex(
          int index, Function(DoctorEntryStruct) updateFn) =>
      allDoctors[index] = updateFn(allDoctors[index]);

  List<LinkedDoctorEntryStruct> pendingRequests = [];
  void addToPendingRequests(LinkedDoctorEntryStruct item) =>
      pendingRequests.add(item);
  void removeFromPendingRequests(LinkedDoctorEntryStruct item) =>
      pendingRequests.remove(item);
  void removeAtIndexFromPendingRequests(int index) =>
      pendingRequests.removeAt(index);
  void insertAtIndexInPendingRequests(
          int index, LinkedDoctorEntryStruct item) =>
      pendingRequests.insert(index, item);
  void updatePendingRequestsAtIndex(
          int index, Function(LinkedDoctorEntryStruct) updateFn) =>
      pendingRequests[index] = updateFn(pendingRequests[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetLinkedDoctorsEdge)] action in MyDoctor widget.
  ApiCallResponse? linkedDoctorsCall;
  // Stores action output result for [Backend Call - API (GetDoctorsEdge)] action in MyDoctor widget.
  ApiCallResponse? doctorsCall;
  // Stores action output result for [Backend Call - API (GetPendingDoctorRequestsEdge)] action in MyDoctor widget.
  ApiCallResponse? pendingRequestsCall;
  // Stores action output result for [Backend Call - API (AcceptDoctorRequestEdge)] action in acceptRequestButton widget.
  ApiCallResponse? acceptedRequestCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in declineRequestButton widget.
  List<DoctorPatientLinkRow>? declinedRequest;
  // Stores action output result for [Backend Call - Delete Row(s)] action in unlinkDoctorButton widget.
  List<DoctorPatientLinkRow>? unlinkedDoctor;
  // Stores action output result for [Backend Call - Insert Row] action in linkDoctorButton widget.
  DoctorPatientLinkRow? newDoctorLink;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
