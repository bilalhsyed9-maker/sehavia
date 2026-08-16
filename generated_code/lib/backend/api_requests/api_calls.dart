import 'dart:convert';
import 'dart:typed_data';
import '../schema/structs/index.dart';

import 'package:flutter/foundation.dart';

import '/flutter_flow/flutter_flow_util.dart';
import 'api_manager.dart';

export 'api_manager.dart' show ApiCallResponse;

const _kPrivateApiFunctionName = 'ffPrivateApiCall';

/// Start SupabaseVitalsRest Group Code

class SupabaseVitalsRestGroup {
  static String getBaseUrl() =>
      'https://oexaxabotzlthzydagou.supabase.co/rest/v1';
  static Map<String, String> headers = {
    'apikey':
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
    'Content-Type': 'application/json',
  };
  static GetBpHistoryCall getBpHistoryCall = GetBpHistoryCall();
  static GetSugarHistoryCall getSugarHistoryCall = GetSugarHistoryCall();
  static GetPatientSummaryCall getPatientSummaryCall = GetPatientSummaryCall();
  static GetMedicationsCall getMedicationsCall = GetMedicationsCall();
}

class GetBpHistoryCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseVitalsRestGroup.getBaseUrl();

    return ApiManager.instance.makeApiCall(
      callName: 'GetBpHistory',
      apiUrl:
          '${baseUrl}/vitals_bp?select=id,systolic,diastolic,arm,position,time_of_day,reading_time,alert_tier&order=reading_time.desc&limit=7',
      callType: ApiCallType.GET,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer <token>',
      },
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetSugarHistoryCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseVitalsRestGroup.getBaseUrl();

    return ApiManager.instance.makeApiCall(
      callName: 'GetSugarHistory',
      apiUrl:
          '${baseUrl}/vitals_sugar?select=id,value_mgdl,reading_context,reading_time,alert_tier&order=reading_time.desc&limit=7',
      callType: ApiCallType.GET,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer <token>',
      },
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetPatientSummaryCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseVitalsRestGroup.getBaseUrl();

    return ApiManager.instance.makeApiCall(
      callName: 'GetPatientSummary',
      apiUrl: '${baseUrl}/patients?select=bmi',
      callType: ApiCallType.GET,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer <token>',
        'Accept': 'application/vnd.pgrst.object+json',
      },
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetMedicationsCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseVitalsRestGroup.getBaseUrl();

    return ApiManager.instance.makeApiCall(
      callName: 'GetMedications',
      apiUrl:
          '${baseUrl}/medications?select=id,name_entered,dosage,frequency,status&order=created_at.desc&limit=20',
      callType: ApiCallType.GET,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer <token>',
      },
      params: {},
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

/// End SupabaseVitalsRest Group Code

/// Start SupabaseEdgeFunctionsRest Group Code

class SupabaseEdgeFunctionsRestGroup {
  static String getBaseUrl() =>
      'https://oexaxabotzlthzydagou.supabase.co/functions/v1';
  static Map<String, String> headers = {
    'apikey':
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
    'Content-Type': 'application/json',
  };
  static GetBpHistoryEdgeCall getBpHistoryEdgeCall = GetBpHistoryEdgeCall();
  static GetSugarHistoryEdgeCall getSugarHistoryEdgeCall =
      GetSugarHistoryEdgeCall();
  static GetPatientSummaryEdgeCall getPatientSummaryEdgeCall =
      GetPatientSummaryEdgeCall();
  static GetMedicationsEdgeCall getMedicationsEdgeCall =
      GetMedicationsEdgeCall();
  static UpsertPatientProfileEdgeCall upsertPatientProfileEdgeCall =
      UpsertPatientProfileEdgeCall();
  static GetMedicationScheduleEdgeCall getMedicationScheduleEdgeCall =
      GetMedicationScheduleEdgeCall();
  static GetMedicationLogsEdgeCall getMedicationLogsEdgeCall =
      GetMedicationLogsEdgeCall();
  static AddMedicationScheduleEdgeCall addMedicationScheduleEdgeCall =
      AddMedicationScheduleEdgeCall();
  static GetDoctorsEdgeCall getDoctorsEdgeCall = GetDoctorsEdgeCall();
  static GetLinkedDoctorsEdgeCall getLinkedDoctorsEdgeCall =
      GetLinkedDoctorsEdgeCall();
  static GetAllergiesEdgeCall getAllergiesEdgeCall = GetAllergiesEdgeCall();
  static GetMedicalConditionsEdgeCall getMedicalConditionsEdgeCall =
      GetMedicalConditionsEdgeCall();
  static GetFamilyHistoryEdgeCall getFamilyHistoryEdgeCall =
      GetFamilyHistoryEdgeCall();
  static GetSurgicalHistoryEdgeCall getSurgicalHistoryEdgeCall =
      GetSurgicalHistoryEdgeCall();
  static AddMedicalConditionEdgeCall addMedicalConditionEdgeCall =
      AddMedicalConditionEdgeCall();
  static GetSocialHistoryEdgeCall getSocialHistoryEdgeCall =
      GetSocialHistoryEdgeCall();
  static GetSleepHistoryEdgeCall getSleepHistoryEdgeCall =
      GetSleepHistoryEdgeCall();
  static GetExerciseRoutineEdgeCall getExerciseRoutineEdgeCall =
      GetExerciseRoutineEdgeCall();
  static GetJobNatureEdgeCall getJobNatureEdgeCall = GetJobNatureEdgeCall();
  static GetMenstrualCyclesEdgeCall getMenstrualCyclesEdgeCall =
      GetMenstrualCyclesEdgeCall();
  static AddSmokingEntryEdgeCall addSmokingEntryEdgeCall =
      AddSmokingEntryEdgeCall();
  static AddSleepEntryEdgeCall addSleepEntryEdgeCall = AddSleepEntryEdgeCall();
  static AddMenstrualCycleEdgeCall addMenstrualCycleEdgeCall =
      AddMenstrualCycleEdgeCall();
  static GetReportsEdgeCall getReportsEdgeCall = GetReportsEdgeCall();
  static AddReportEdgeCall addReportEdgeCall = AddReportEdgeCall();
  static FindLatestUploadEdgeCall findLatestUploadEdgeCall =
      FindLatestUploadEdgeCall();
  static GetReportUrlEdgeCall getReportUrlEdgeCall = GetReportUrlEdgeCall();
  static SearchDrugsEdgeCall searchDrugsEdgeCall = SearchDrugsEdgeCall();
  static GetConsentsEdgeCall getConsentsEdgeCall = GetConsentsEdgeCall();
  static GenerateDietPlanEdgeCall generateDietPlanEdgeCall =
      GenerateDietPlanEdgeCall();
  static GetDietPlansEdgeCall getDietPlansEdgeCall = GetDietPlansEdgeCall();
  static AnalyzeReportEdgeCall analyzeReportEdgeCall = AnalyzeReportEdgeCall();
  static UpsertDoctorProfileEdgeCall upsertDoctorProfileEdgeCall =
      UpsertDoctorProfileEdgeCall();
  static GetLinkedPatientsForDoctorEdgeCall getLinkedPatientsForDoctorEdgeCall =
      GetLinkedPatientsForDoctorEdgeCall();
  static GetBpHistoryForDoctorEdgeCall getBpHistoryForDoctorEdgeCall =
      GetBpHistoryForDoctorEdgeCall();
  static GetSugarHistoryForDoctorEdgeCall getSugarHistoryForDoctorEdgeCall =
      GetSugarHistoryForDoctorEdgeCall();
  static GetMedicationsForDoctorEdgeCall getMedicationsForDoctorEdgeCall =
      GetMedicationsForDoctorEdgeCall();
  static GetAllergiesForDoctorEdgeCall getAllergiesForDoctorEdgeCall =
      GetAllergiesForDoctorEdgeCall();
  static GetMedicalConditionsForDoctorEdgeCall
      getMedicalConditionsForDoctorEdgeCall =
      GetMedicalConditionsForDoctorEdgeCall();
  static GetFamilyHistoryForDoctorEdgeCall getFamilyHistoryForDoctorEdgeCall =
      GetFamilyHistoryForDoctorEdgeCall();
  static GetSurgicalHistoryForDoctorEdgeCall
      getSurgicalHistoryForDoctorEdgeCall =
      GetSurgicalHistoryForDoctorEdgeCall();
  static GetReportsForDoctorEdgeCall getReportsForDoctorEdgeCall =
      GetReportsForDoctorEdgeCall();
  static RequestPatientLinkEdgeCall requestPatientLinkEdgeCall =
      RequestPatientLinkEdgeCall();
  static GetPendingDoctorRequestsEdgeCall getPendingDoctorRequestsEdgeCall =
      GetPendingDoctorRequestsEdgeCall();
  static AcceptDoctorRequestEdgeCall acceptDoctorRequestEdgeCall =
      AcceptDoctorRequestEdgeCall();
  static AddMedicationEdgeCall addMedicationEdgeCall = AddMedicationEdgeCall();
}

class GetBpHistoryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetBpHistoryEdge',
      apiUrl: '${baseUrl}/get-bp-history',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetSugarHistoryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetSugarHistoryEdge',
      apiUrl: '${baseUrl}/get-sugar-history',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetPatientSummaryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetPatientSummaryEdge',
      apiUrl: '${baseUrl}/get-patient-summary',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetMedicationsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetMedicationsEdge',
      apiUrl: '${baseUrl}/get-medications',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class UpsertPatientProfileEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? name = '',
    String? age = '',
    String? gender = '',
    String? cnic = '',
    String? address = '',
    String? weightKg = '',
    String? heightCm = '',
    String? bmi = '',
    String? nextOfKinName = '',
    String? nextOfKinRelation = '',
    String? nextOfKinWhatsapp = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","name":"${name}","age":"${age}","gender":"${gender}","cnic":"${cnic}","address":"${address}","weight_kg":"${weightKg}","height_cm":"${heightCm}","bmi":"${bmi}","next_of_kin_name":"${nextOfKinName}","next_of_kin_relation":"${nextOfKinRelation}","next_of_kin_whatsapp":"${nextOfKinWhatsapp}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'UpsertPatientProfileEdge',
      apiUrl: '${baseUrl}/upsert-patient-profile',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetMedicationScheduleEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? medicationId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","medicationId":"${medicationId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetMedicationScheduleEdge',
      apiUrl: '${baseUrl}/get-medication-schedule',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetMedicationLogsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? medicationId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","medicationId":"${medicationId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetMedicationLogsEdge',
      apiUrl: '${baseUrl}/get-medication-logs',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AddMedicationScheduleEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? medicationId = '',
    String? scheduledTime = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","medicationId":"${medicationId}","scheduledTime":"${scheduledTime}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AddMedicationScheduleEdge',
      apiUrl: '${baseUrl}/add-medication-schedule',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetDoctorsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetDoctorsEdge',
      apiUrl: '${baseUrl}/get-doctors',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetLinkedDoctorsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetLinkedDoctorsEdge',
      apiUrl: '${baseUrl}/get-linked-doctors',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetAllergiesEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetAllergiesEdge',
      apiUrl: '${baseUrl}/get-allergies',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetMedicalConditionsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetMedicalConditionsEdge',
      apiUrl: '${baseUrl}/get-medical-conditions',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetFamilyHistoryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetFamilyHistoryEdge',
      apiUrl: '${baseUrl}/get-family-history',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetSurgicalHistoryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetSurgicalHistoryEdge',
      apiUrl: '${baseUrl}/get-surgical-history',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AddMedicalConditionEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? conditionName = '',
    String? otherText = '',
    String? yearDiagnosed = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","conditionName":"${conditionName}","otherText":"${otherText}","yearDiagnosed":"${yearDiagnosed}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AddMedicalConditionEdge',
      apiUrl: '${baseUrl}/add-medical-condition',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetSocialHistoryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetSocialHistoryEdge',
      apiUrl: '${baseUrl}/get-social-history',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetSleepHistoryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetSleepHistoryEdge',
      apiUrl: '${baseUrl}/get-sleep-history',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetExerciseRoutineEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetExerciseRoutineEdge',
      apiUrl: '${baseUrl}/get-exercise-routine',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetJobNatureEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetJobNatureEdge',
      apiUrl: '${baseUrl}/get-job-nature',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetMenstrualCyclesEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetMenstrualCyclesEdge',
      apiUrl: '${baseUrl}/get-menstrual-cycles',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AddSmokingEntryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? smokingStartDate = '',
    String? cigarettesPerDay = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","smokingStartDate":"${smokingStartDate}","cigarettesPerDay":"${cigarettesPerDay}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AddSmokingEntryEdge',
      apiUrl: '${baseUrl}/add-smoking-entry',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AddSleepEntryEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? sleepTime = '',
    String? wakeTime = '',
    String? hoursSlept = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","sleepTime":"${sleepTime}","wakeTime":"${wakeTime}","hoursSlept":"${hoursSlept}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AddSleepEntryEdge',
      apiUrl: '${baseUrl}/add-sleep-entry',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AddMenstrualCycleEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? periodStartDate = '',
    String? periodEndDate = '',
    String? flowPadsPerDay = '',
    String? firstMensesDate = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","periodStartDate":"${periodStartDate}","periodEndDate":"${periodEndDate}","flowPadsPerDay":"${flowPadsPerDay}","firstMensesDate":"${firstMensesDate}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AddMenstrualCycleEdge',
      apiUrl: '${baseUrl}/add-menstrual-cycle',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetReportsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetReportsEdge',
      apiUrl: '${baseUrl}/get-reports',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AddReportEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? testName = '',
    String? testDate = '',
    String? fileUrl = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","testName":"${testName}","testDate":"${testDate}","fileUrl":"${fileUrl}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AddReportEdge',
      apiUrl: '${baseUrl}/add-report',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class FindLatestUploadEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'FindLatestUploadEdge',
      apiUrl: '${baseUrl}/find-latest-upload',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetReportUrlEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? path = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","path":"${path}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetReportUrlEdge',
      apiUrl: '${baseUrl}/get-report-url',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class SearchDrugsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? query = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","query":"${query}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'SearchDrugsEdge',
      apiUrl: '${baseUrl}/search-drugs',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetConsentsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetConsentsEdge',
      apiUrl: '${baseUrl}/get-consents',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GenerateDietPlanEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GenerateDietPlanEdge',
      apiUrl: '${baseUrl}/generate-diet-plan',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetDietPlansEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetDietPlansEdge',
      apiUrl: '${baseUrl}/get-diet-plans',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AnalyzeReportEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    int? reportId,
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","reportId":${reportId}}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AnalyzeReportEdge',
      apiUrl: '${baseUrl}/analyze-report',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class UpsertDoctorProfileEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? name = '',
    String? specialty = '',
    String? pmdcNumber = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","name":"${name}","specialty":"${specialty}","pmdc_number":"${pmdcNumber}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'UpsertDoctorProfileEdge',
      apiUrl: '${baseUrl}/upsert-doctor-profile',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetLinkedPatientsForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetLinkedPatientsForDoctorEdge',
      apiUrl: '${baseUrl}/get-linked-patients-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetBpHistoryForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? patientId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","patientId":"${patientId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetBpHistoryForDoctorEdge',
      apiUrl: '${baseUrl}/get-bp-history-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetSugarHistoryForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? patientId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","patientId":"${patientId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetSugarHistoryForDoctorEdge',
      apiUrl: '${baseUrl}/get-sugar-history-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetMedicationsForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? patientId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","patientId":"${patientId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetMedicationsForDoctorEdge',
      apiUrl: '${baseUrl}/get-medications-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetAllergiesForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? patientId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","patientId":"${patientId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetAllergiesForDoctorEdge',
      apiUrl: '${baseUrl}/get-allergies-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetMedicalConditionsForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? patientId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","patientId":"${patientId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetMedicalConditionsForDoctorEdge',
      apiUrl: '${baseUrl}/get-medical-conditions-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetFamilyHistoryForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? patientId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","patientId":"${patientId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetFamilyHistoryForDoctorEdge',
      apiUrl: '${baseUrl}/get-family-history-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetSurgicalHistoryForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? patientId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","patientId":"${patientId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetSurgicalHistoryForDoctorEdge',
      apiUrl: '${baseUrl}/get-surgical-history-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetReportsForDoctorEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? patientId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","patientId":"${patientId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetReportsForDoctorEdge',
      apiUrl: '${baseUrl}/get-reports-for-doctor',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class RequestPatientLinkEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? cnic = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","cnic":"${cnic}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'RequestPatientLinkEdge',
      apiUrl: '${baseUrl}/request-patient-link',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class GetPendingDoctorRequestsEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'GetPendingDoctorRequestsEdge',
      apiUrl: '${baseUrl}/get-pending-doctor-requests',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AcceptDoctorRequestEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? linkId = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","linkId":"${linkId}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AcceptDoctorRequestEdge',
      apiUrl: '${baseUrl}/accept-doctor-request',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class AddMedicationEdgeCall {
  Future<ApiCallResponse> call({
    String? token = '',
    String? nameEntered = '',
    String? dosage = '',
    String? frequency = '',
    String? status = '',
    String? scheduledTime = '',
  }) async {
    final baseUrl = SupabaseEdgeFunctionsRestGroup.getBaseUrl();

    final ffApiRequestBody = '''
{"token":"${token}","nameEntered":"${nameEntered}","dosage":"${dosage}","frequency":"${frequency}","status":"${status}","scheduledTime":"${scheduledTime}"}''';
    return ApiManager.instance.makeApiCall(
      callName: 'AddMedicationEdge',
      apiUrl: '${baseUrl}/add-medication',
      callType: ApiCallType.POST,
      headers: {
        'apikey':
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
        'Content-Type': 'application/json',
      },
      params: {},
      body: ffApiRequestBody,
      bodyType: BodyType.JSON,
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

/// End SupabaseEdgeFunctionsRest Group Code

class ApiPagingParams {
  int nextPageNumber = 0;
  int numItems = 0;
  dynamic lastResponse;

  ApiPagingParams({
    required this.nextPageNumber,
    required this.numItems,
    required this.lastResponse,
  });

  @override
  String toString() =>
      'PagingParams(nextPageNumber: $nextPageNumber, numItems: $numItems, lastResponse: $lastResponse,)';
}

String _toEncodable(dynamic item) {
  return item;
}

String _serializeList(List? list) {
  list ??= <String>[];
  try {
    return json.encode(list, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("List serialization failed. Returning empty list.");
    }
    return '[]';
  }
}

String _serializeJson(dynamic jsonVar, [bool isList = false]) {
  jsonVar ??= (isList ? [] : {});
  try {
    return json.encode(jsonVar, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("Json serialization failed. Returning empty json.");
    }
    return isList ? '[]' : '{}';
  }
}
