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
import 'consents_widget.dart' show ConsentsWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ConsentsModel extends FlutterFlowModel<ConsentsWidget> {
  ///  Local state fields for this page.

  List<ConsentEntryStruct> consents = [];
  void addToConsents(ConsentEntryStruct item) => consents.add(item);
  void removeFromConsents(ConsentEntryStruct item) => consents.remove(item);
  void removeAtIndexFromConsents(int index) => consents.removeAt(index);
  void insertAtIndexInConsents(int index, ConsentEntryStruct item) =>
      consents.insert(index, item);
  void updateConsentsAtIndex(
          int index, Function(ConsentEntryStruct) updateFn) =>
      consents[index] = updateFn(consents[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetConsentsEdge)] action in Consents widget.
  ApiCallResponse? consentsCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteConsentButton widget.
  List<ConsentsRow>? deletedConsent;
  // State field(s) for newConsentTypeField widget.
  String? newConsentTypeFieldValue;
  FormFieldController<String>? newConsentTypeFieldValueController;
  // State field(s) for newConsentAgreedField widget.
  bool? newConsentAgreedFieldValue;
  // Stores action output result for [Backend Call - Insert Row] action in addConsentButton widget.
  ConsentsRow? newConsent;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
