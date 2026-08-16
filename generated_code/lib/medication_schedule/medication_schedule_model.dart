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
import 'medication_schedule_widget.dart' show MedicationScheduleWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class MedicationScheduleModel
    extends FlutterFlowModel<MedicationScheduleWidget> {
  ///  Local state fields for this page.

  List<MedicationScheduleEntryStruct> scheduleEntries = [];
  void addToScheduleEntries(MedicationScheduleEntryStruct item) =>
      scheduleEntries.add(item);
  void removeFromScheduleEntries(MedicationScheduleEntryStruct item) =>
      scheduleEntries.remove(item);
  void removeAtIndexFromScheduleEntries(int index) =>
      scheduleEntries.removeAt(index);
  void insertAtIndexInScheduleEntries(
          int index, MedicationScheduleEntryStruct item) =>
      scheduleEntries.insert(index, item);
  void updateScheduleEntriesAtIndex(
          int index, Function(MedicationScheduleEntryStruct) updateFn) =>
      scheduleEntries[index] = updateFn(scheduleEntries[index]);

  List<MedicationLogEntryStruct> logEntries = [];
  void addToLogEntries(MedicationLogEntryStruct item) => logEntries.add(item);
  void removeFromLogEntries(MedicationLogEntryStruct item) =>
      logEntries.remove(item);
  void removeAtIndexFromLogEntries(int index) => logEntries.removeAt(index);
  void insertAtIndexInLogEntries(int index, MedicationLogEntryStruct item) =>
      logEntries.insert(index, item);
  void updateLogEntriesAtIndex(
          int index, Function(MedicationLogEntryStruct) updateFn) =>
      logEntries[index] = updateFn(logEntries[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetMedicationScheduleEdge)] action in MedicationSchedule widget.
  ApiCallResponse? scheduleCall;
  // Stores action output result for [Backend Call - API (GetMedicationLogsEdge)] action in MedicationSchedule widget.
  ApiCallResponse? logsCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteScheduleButton widget.
  List<MedicationScheduleRow>? deletedSchedule;
  // State field(s) for newScheduleTimeField widget.
  String? newScheduleTimeFieldValue;
  FormFieldController<String>? newScheduleTimeFieldValueController;
  // Stores action output result for [Backend Call - API (AddMedicationScheduleEdge)] action in addScheduleTimeButton widget.
  ApiCallResponse? addScheduleCall;
  // Stores action output result for [Backend Call - Insert Row] action in markTakenButton widget.
  MedicationLogsRow? newLog;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
