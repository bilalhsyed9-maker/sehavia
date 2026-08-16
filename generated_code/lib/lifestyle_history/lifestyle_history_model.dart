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
import 'lifestyle_history_widget.dart' show LifestyleHistoryWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class LifestyleHistoryModel extends FlutterFlowModel<LifestyleHistoryWidget> {
  ///  Local state fields for this page.

  List<SocialHistoryEntryStruct> socialHistory = [];
  void addToSocialHistory(SocialHistoryEntryStruct item) =>
      socialHistory.add(item);
  void removeFromSocialHistory(SocialHistoryEntryStruct item) =>
      socialHistory.remove(item);
  void removeAtIndexFromSocialHistory(int index) =>
      socialHistory.removeAt(index);
  void insertAtIndexInSocialHistory(int index, SocialHistoryEntryStruct item) =>
      socialHistory.insert(index, item);
  void updateSocialHistoryAtIndex(
          int index, Function(SocialHistoryEntryStruct) updateFn) =>
      socialHistory[index] = updateFn(socialHistory[index]);

  List<SleepHistoryEntryStruct> sleepHistory = [];
  void addToSleepHistory(SleepHistoryEntryStruct item) =>
      sleepHistory.add(item);
  void removeFromSleepHistory(SleepHistoryEntryStruct item) =>
      sleepHistory.remove(item);
  void removeAtIndexFromSleepHistory(int index) => sleepHistory.removeAt(index);
  void insertAtIndexInSleepHistory(int index, SleepHistoryEntryStruct item) =>
      sleepHistory.insert(index, item);
  void updateSleepHistoryAtIndex(
          int index, Function(SleepHistoryEntryStruct) updateFn) =>
      sleepHistory[index] = updateFn(sleepHistory[index]);

  List<ExerciseRoutineEntryStruct> exerciseRoutine = [];
  void addToExerciseRoutine(ExerciseRoutineEntryStruct item) =>
      exerciseRoutine.add(item);
  void removeFromExerciseRoutine(ExerciseRoutineEntryStruct item) =>
      exerciseRoutine.remove(item);
  void removeAtIndexFromExerciseRoutine(int index) =>
      exerciseRoutine.removeAt(index);
  void insertAtIndexInExerciseRoutine(
          int index, ExerciseRoutineEntryStruct item) =>
      exerciseRoutine.insert(index, item);
  void updateExerciseRoutineAtIndex(
          int index, Function(ExerciseRoutineEntryStruct) updateFn) =>
      exerciseRoutine[index] = updateFn(exerciseRoutine[index]);

  List<JobNatureEntryStruct> jobNature = [];
  void addToJobNature(JobNatureEntryStruct item) => jobNature.add(item);
  void removeFromJobNature(JobNatureEntryStruct item) => jobNature.remove(item);
  void removeAtIndexFromJobNature(int index) => jobNature.removeAt(index);
  void insertAtIndexInJobNature(int index, JobNatureEntryStruct item) =>
      jobNature.insert(index, item);
  void updateJobNatureAtIndex(
          int index, Function(JobNatureEntryStruct) updateFn) =>
      jobNature[index] = updateFn(jobNature[index]);

  List<MenstrualCycleEntryStruct> menstrualCycles = [];
  void addToMenstrualCycles(MenstrualCycleEntryStruct item) =>
      menstrualCycles.add(item);
  void removeFromMenstrualCycles(MenstrualCycleEntryStruct item) =>
      menstrualCycles.remove(item);
  void removeAtIndexFromMenstrualCycles(int index) =>
      menstrualCycles.removeAt(index);
  void insertAtIndexInMenstrualCycles(
          int index, MenstrualCycleEntryStruct item) =>
      menstrualCycles.insert(index, item);
  void updateMenstrualCyclesAtIndex(
          int index, Function(MenstrualCycleEntryStruct) updateFn) =>
      menstrualCycles[index] = updateFn(menstrualCycles[index]);

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Backend Call - API (GetSocialHistoryEdge)] action in LifestyleHistory widget.
  ApiCallResponse? socialHistoryCall;
  // Stores action output result for [Backend Call - API (GetSleepHistoryEdge)] action in LifestyleHistory widget.
  ApiCallResponse? sleepHistoryCall;
  // Stores action output result for [Backend Call - API (GetExerciseRoutineEdge)] action in LifestyleHistory widget.
  ApiCallResponse? exerciseRoutineCall;
  // Stores action output result for [Backend Call - API (GetJobNatureEdge)] action in LifestyleHistory widget.
  ApiCallResponse? jobNatureCall;
  // Stores action output result for [Backend Call - API (GetMenstrualCyclesEdge)] action in LifestyleHistory widget.
  ApiCallResponse? menstrualCyclesCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteSocialHistoryButton widget.
  List<SocialHistoryRow>? deletedSocialHistory;
  // State field(s) for newSmokingSinceField widget.
  FocusNode? newSmokingSinceFieldFocusNode;
  TextEditingController? newSmokingSinceFieldTextController;
  String? Function(BuildContext, String?)?
      newSmokingSinceFieldTextControllerValidator;
  // State field(s) for newCigarettesPerDayField widget.
  FocusNode? newCigarettesPerDayFieldFocusNode;
  TextEditingController? newCigarettesPerDayFieldTextController;
  String? Function(BuildContext, String?)?
      newCigarettesPerDayFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (AddSmokingEntryEdge)] action in addSmokingButton widget.
  ApiCallResponse? addSmokingCall;
  // State field(s) for newAlcoholTypeField widget.
  FocusNode? newAlcoholTypeFieldFocusNode;
  TextEditingController? newAlcoholTypeFieldTextController;
  String? Function(BuildContext, String?)?
      newAlcoholTypeFieldTextControllerValidator;
  // State field(s) for newAlcoholFrequencyField widget.
  FocusNode? newAlcoholFrequencyFieldFocusNode;
  TextEditingController? newAlcoholFrequencyFieldTextController;
  String? Function(BuildContext, String?)?
      newAlcoholFrequencyFieldTextControllerValidator;
  // State field(s) for newAlcoholYearsField widget.
  FocusNode? newAlcoholYearsFieldFocusNode;
  TextEditingController? newAlcoholYearsFieldTextController;
  String? Function(BuildContext, String?)?
      newAlcoholYearsFieldTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in addAlcoholButton widget.
  SocialHistoryRow? newAlcoholEntry;
  // State field(s) for newDrugSubstanceField widget.
  FocusNode? newDrugSubstanceFieldFocusNode;
  TextEditingController? newDrugSubstanceFieldTextController;
  String? Function(BuildContext, String?)?
      newDrugSubstanceFieldTextControllerValidator;
  // State field(s) for newDrugQuantityField widget.
  FocusNode? newDrugQuantityFieldFocusNode;
  TextEditingController? newDrugQuantityFieldTextController;
  String? Function(BuildContext, String?)?
      newDrugQuantityFieldTextControllerValidator;
  // State field(s) for newDrugYearsField widget.
  FocusNode? newDrugYearsFieldFocusNode;
  TextEditingController? newDrugYearsFieldTextController;
  String? Function(BuildContext, String?)?
      newDrugYearsFieldTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in addSubstanceButton widget.
  SocialHistoryRow? newSubstanceEntry;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteSleepHistoryButton widget.
  List<SleepHistoryRow>? deletedSleepHistory;
  // State field(s) for newSleepTimeField widget.
  FocusNode? newSleepTimeFieldFocusNode;
  TextEditingController? newSleepTimeFieldTextController;
  String? Function(BuildContext, String?)?
      newSleepTimeFieldTextControllerValidator;
  // State field(s) for newWakeTimeField widget.
  FocusNode? newWakeTimeFieldFocusNode;
  TextEditingController? newWakeTimeFieldTextController;
  String? Function(BuildContext, String?)?
      newWakeTimeFieldTextControllerValidator;
  // State field(s) for newHoursSleptField widget.
  FocusNode? newHoursSleptFieldFocusNode;
  TextEditingController? newHoursSleptFieldTextController;
  String? Function(BuildContext, String?)?
      newHoursSleptFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (AddSleepEntryEdge)] action in addSleepButton widget.
  ApiCallResponse? addSleepCall;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteExerciseRoutineButton widget.
  List<ExerciseRoutineRow>? deletedExerciseRoutine;
  // State field(s) for newActivityTypeField widget.
  FocusNode? newActivityTypeFieldFocusNode;
  TextEditingController? newActivityTypeFieldTextController;
  String? Function(BuildContext, String?)?
      newActivityTypeFieldTextControllerValidator;
  // State field(s) for newDurationMinutesField widget.
  FocusNode? newDurationMinutesFieldFocusNode;
  TextEditingController? newDurationMinutesFieldTextController;
  String? Function(BuildContext, String?)?
      newDurationMinutesFieldTextControllerValidator;
  // State field(s) for newFrequencyPerWeekField widget.
  FocusNode? newFrequencyPerWeekFieldFocusNode;
  TextEditingController? newFrequencyPerWeekFieldTextController;
  String? Function(BuildContext, String?)?
      newFrequencyPerWeekFieldTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in addExerciseRoutineButton widget.
  ExerciseRoutineRow? newExerciseRoutine;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteJobNatureButton widget.
  List<JobNatureRow>? deletedJobNature;
  // State field(s) for newJobCategoryField widget.
  FocusNode? newJobCategoryFieldFocusNode;
  TextEditingController? newJobCategoryFieldTextController;
  String? Function(BuildContext, String?)?
      newJobCategoryFieldTextControllerValidator;
  // State field(s) for newJobDescriptionField widget.
  FocusNode? newJobDescriptionFieldFocusNode;
  TextEditingController? newJobDescriptionFieldTextController;
  String? Function(BuildContext, String?)?
      newJobDescriptionFieldTextControllerValidator;
  // Stores action output result for [Backend Call - Insert Row] action in addJobNatureButton widget.
  JobNatureRow? newJobNature;
  // Stores action output result for [Backend Call - Delete Row(s)] action in deleteMenstrualCycleButton widget.
  List<MenstrualCyclesRow>? deletedMenstrualCycle;
  // State field(s) for newPeriodStartField widget.
  FocusNode? newPeriodStartFieldFocusNode;
  TextEditingController? newPeriodStartFieldTextController;
  String? Function(BuildContext, String?)?
      newPeriodStartFieldTextControllerValidator;
  // State field(s) for newPeriodEndField widget.
  FocusNode? newPeriodEndFieldFocusNode;
  TextEditingController? newPeriodEndFieldTextController;
  String? Function(BuildContext, String?)?
      newPeriodEndFieldTextControllerValidator;
  // State field(s) for newFlowPadsField widget.
  FocusNode? newFlowPadsFieldFocusNode;
  TextEditingController? newFlowPadsFieldTextController;
  String? Function(BuildContext, String?)?
      newFlowPadsFieldTextControllerValidator;
  // State field(s) for newFirstMensesField widget.
  FocusNode? newFirstMensesFieldFocusNode;
  TextEditingController? newFirstMensesFieldTextController;
  String? Function(BuildContext, String?)?
      newFirstMensesFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (AddMenstrualCycleEdge)] action in addMenstrualCycleButton widget.
  ApiCallResponse? addMenstrualCycleCall;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    newSmokingSinceFieldFocusNode?.dispose();
    newSmokingSinceFieldTextController?.dispose();

    newCigarettesPerDayFieldFocusNode?.dispose();
    newCigarettesPerDayFieldTextController?.dispose();

    newAlcoholTypeFieldFocusNode?.dispose();
    newAlcoholTypeFieldTextController?.dispose();

    newAlcoholFrequencyFieldFocusNode?.dispose();
    newAlcoholFrequencyFieldTextController?.dispose();

    newAlcoholYearsFieldFocusNode?.dispose();
    newAlcoholYearsFieldTextController?.dispose();

    newDrugSubstanceFieldFocusNode?.dispose();
    newDrugSubstanceFieldTextController?.dispose();

    newDrugQuantityFieldFocusNode?.dispose();
    newDrugQuantityFieldTextController?.dispose();

    newDrugYearsFieldFocusNode?.dispose();
    newDrugYearsFieldTextController?.dispose();

    newSleepTimeFieldFocusNode?.dispose();
    newSleepTimeFieldTextController?.dispose();

    newWakeTimeFieldFocusNode?.dispose();
    newWakeTimeFieldTextController?.dispose();

    newHoursSleptFieldFocusNode?.dispose();
    newHoursSleptFieldTextController?.dispose();

    newActivityTypeFieldFocusNode?.dispose();
    newActivityTypeFieldTextController?.dispose();

    newDurationMinutesFieldFocusNode?.dispose();
    newDurationMinutesFieldTextController?.dispose();

    newFrequencyPerWeekFieldFocusNode?.dispose();
    newFrequencyPerWeekFieldTextController?.dispose();

    newJobCategoryFieldFocusNode?.dispose();
    newJobCategoryFieldTextController?.dispose();

    newJobDescriptionFieldFocusNode?.dispose();
    newJobDescriptionFieldTextController?.dispose();

    newPeriodStartFieldFocusNode?.dispose();
    newPeriodStartFieldTextController?.dispose();

    newPeriodEndFieldFocusNode?.dispose();
    newPeriodEndFieldTextController?.dispose();

    newFlowPadsFieldFocusNode?.dispose();
    newFlowPadsFieldTextController?.dispose();

    newFirstMensesFieldFocusNode?.dispose();
    newFirstMensesFieldTextController?.dispose();
  }
}
