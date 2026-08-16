import '/auth/supabase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'dart:ui';
import '/index.dart';
import 'medical_reports_widget.dart' show MedicalReportsWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MedicalReportsModel extends FlutterFlowModel<MedicalReportsWidget> {
  ///  Local state fields for this page.

  List<ReportEntryStruct> reports = [];
  void addToReports(ReportEntryStruct item) => reports.add(item);
  void removeFromReports(ReportEntryStruct item) => reports.remove(item);
  void removeAtIndexFromReports(int index) => reports.removeAt(index);
  void insertAtIndexInReports(int index, ReportEntryStruct item) =>
      reports.insert(index, item);
  void updateReportsAtIndex(int index, Function(ReportEntryStruct) updateFn) =>
      reports[index] = updateFn(reports[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetReportsEdge)] action in MedicalReports widget.
  ApiCallResponse? reportsCall;
  // Stores action output result for [Backend Call - API (GetReportUrlEdge)] action in ReportCard widget.
  ApiCallResponse? getReportUrlCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteReportButton widget.
  List<ReportsRow>? deletedReport;
  // Stores action output result for [Backend Call - API (AnalyzeReportEdge)] action in analyzeReportButton widget.
  ApiCallResponse? analyzeReportCall;
  // Stores action output result for [Backend Call - Update Row(s)] action in verifyReportButton widget.
  List<ReportsRow>? verifiedReport;
  // State field(s) for newReportTestNameField widget.
  FocusNode? newReportTestNameFieldFocusNode;
  TextEditingController? newReportTestNameFieldTextController;
  String? Function(BuildContext, String?)?
      newReportTestNameFieldTextControllerValidator;
  // State field(s) for newReportTestDateField widget.
  FocusNode? newReportTestDateFieldFocusNode;
  TextEditingController? newReportTestDateFieldTextController;
  String? Function(BuildContext, String?)?
      newReportTestDateFieldTextControllerValidator;
  bool isDataUploading_reportFileUpload = false;
  FFUploadedFile uploadedLocalFile_reportFileUpload =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_reportFileUpload = '';

  // Stores action output result for [Backend Call - API (FindLatestUploadEdge)] action in uploadReportFileButton widget.
  ApiCallResponse? findLatestUploadCall;
  // State field(s) for newReportLinkField widget.
  FocusNode? newReportLinkFieldFocusNode;
  TextEditingController? newReportLinkFieldTextController;
  String? Function(BuildContext, String?)?
      newReportLinkFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (AddReportEdge)] action in addReportButton widget.
  ApiCallResponse? addReportCall;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    newReportTestNameFieldFocusNode?.dispose();
    newReportTestNameFieldTextController?.dispose();

    newReportTestDateFieldFocusNode?.dispose();
    newReportTestDateFieldTextController?.dispose();

    newReportLinkFieldFocusNode?.dispose();
    newReportLinkFieldTextController?.dispose();
  }
}
