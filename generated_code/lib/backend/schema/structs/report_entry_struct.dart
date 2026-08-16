// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct ReportEntry
class ReportEntryStruct extends BaseStruct {
  ReportEntryStruct({
    /// ReportEntry.id
    int? id,

    /// ReportEntry.test_name
    String? testName,

    /// ReportEntry.test_date
    String? testDate,

    /// ReportEntry.file_url
    String? fileUrl,

    /// True once AI analysis has been generated for this report.
    bool? hasAnalysis,

    /// Flattened "key: value" lines from the AI-extracted report values.
    String? extractedValuesText,

    /// Plain-language AI explanation of the report.
    String? aiExplanation,

    /// Formatted confidence percentage, e.g.
    ///
    /// 'Confidence: 82%'.
    String? confidenceText,

    /// Whether the patient has confirmed the AI-extracted values look correct.
    bool? verifiedByPatient,

    /// True when analysis exists but the patient has not yet confirmed it —
    /// computed server-side (has_analysis && !verified_by_patient) since this DSL
    /// has no boolean-AND expression for widget `visible:` conditions (only
    /// `Not`/`Equals` exist).
    bool? needsVerification,
  })  : _id = id,
        _testName = testName,
        _testDate = testDate,
        _fileUrl = fileUrl,
        _hasAnalysis = hasAnalysis,
        _extractedValuesText = extractedValuesText,
        _aiExplanation = aiExplanation,
        _confidenceText = confidenceText,
        _verifiedByPatient = verifiedByPatient,
        _needsVerification = needsVerification;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "test_name" field.
  String? _testName;
  String get testName => _testName ?? '';
  set testName(String? val) => _testName = val;

  bool hasTestName() => _testName != null;

  // "test_date" field.
  String? _testDate;
  String get testDate => _testDate ?? '';
  set testDate(String? val) => _testDate = val;

  bool hasTestDate() => _testDate != null;

  // "file_url" field.
  String? _fileUrl;
  String get fileUrl => _fileUrl ?? '';
  set fileUrl(String? val) => _fileUrl = val;

  bool hasFileUrl() => _fileUrl != null;

  // "has_analysis" field.
  bool? _hasAnalysis;
  bool get hasAnalysis => _hasAnalysis ?? false;
  set hasAnalysis(bool? val) => _hasAnalysis = val;

  bool hasHasAnalysis() => _hasAnalysis != null;

  // "extracted_values_text" field.
  String? _extractedValuesText;
  String get extractedValuesText => _extractedValuesText ?? '';
  set extractedValuesText(String? val) => _extractedValuesText = val;

  bool hasExtractedValuesText() => _extractedValuesText != null;

  // "ai_explanation" field.
  String? _aiExplanation;
  String get aiExplanation => _aiExplanation ?? '';
  set aiExplanation(String? val) => _aiExplanation = val;

  bool hasAiExplanation() => _aiExplanation != null;

  // "confidence_text" field.
  String? _confidenceText;
  String get confidenceText => _confidenceText ?? '';
  set confidenceText(String? val) => _confidenceText = val;

  bool hasConfidenceText() => _confidenceText != null;

  // "verified_by_patient" field.
  bool? _verifiedByPatient;
  bool get verifiedByPatient => _verifiedByPatient ?? false;
  set verifiedByPatient(bool? val) => _verifiedByPatient = val;

  bool hasVerifiedByPatient() => _verifiedByPatient != null;

  // "needs_verification" field.
  bool? _needsVerification;
  bool get needsVerification => _needsVerification ?? false;
  set needsVerification(bool? val) => _needsVerification = val;

  bool hasNeedsVerification() => _needsVerification != null;

  static ReportEntryStruct fromMap(Map<String, dynamic> data) =>
      ReportEntryStruct(
        id: castToType<int>(data['id']),
        testName: data['test_name'] as String?,
        testDate: data['test_date'] as String?,
        fileUrl: data['file_url'] as String?,
        hasAnalysis: data['has_analysis'] as bool?,
        extractedValuesText: data['extracted_values_text'] as String?,
        aiExplanation: data['ai_explanation'] as String?,
        confidenceText: data['confidence_text'] as String?,
        verifiedByPatient: data['verified_by_patient'] as bool?,
        needsVerification: data['needs_verification'] as bool?,
      );

  static ReportEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? ReportEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'test_name': _testName,
        'test_date': _testDate,
        'file_url': _fileUrl,
        'has_analysis': _hasAnalysis,
        'extracted_values_text': _extractedValuesText,
        'ai_explanation': _aiExplanation,
        'confidence_text': _confidenceText,
        'verified_by_patient': _verifiedByPatient,
        'needs_verification': _needsVerification,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'test_name': serializeParam(
          _testName,
          ParamType.String,
        ),
        'test_date': serializeParam(
          _testDate,
          ParamType.String,
        ),
        'file_url': serializeParam(
          _fileUrl,
          ParamType.String,
        ),
        'has_analysis': serializeParam(
          _hasAnalysis,
          ParamType.bool,
        ),
        'extracted_values_text': serializeParam(
          _extractedValuesText,
          ParamType.String,
        ),
        'ai_explanation': serializeParam(
          _aiExplanation,
          ParamType.String,
        ),
        'confidence_text': serializeParam(
          _confidenceText,
          ParamType.String,
        ),
        'verified_by_patient': serializeParam(
          _verifiedByPatient,
          ParamType.bool,
        ),
        'needs_verification': serializeParam(
          _needsVerification,
          ParamType.bool,
        ),
      }.withoutNulls;

  static ReportEntryStruct fromSerializableMap(Map<String, dynamic> data) =>
      ReportEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        testName: deserializeParam(
          data['test_name'],
          ParamType.String,
          false,
        ),
        testDate: deserializeParam(
          data['test_date'],
          ParamType.String,
          false,
        ),
        fileUrl: deserializeParam(
          data['file_url'],
          ParamType.String,
          false,
        ),
        hasAnalysis: deserializeParam(
          data['has_analysis'],
          ParamType.bool,
          false,
        ),
        extractedValuesText: deserializeParam(
          data['extracted_values_text'],
          ParamType.String,
          false,
        ),
        aiExplanation: deserializeParam(
          data['ai_explanation'],
          ParamType.String,
          false,
        ),
        confidenceText: deserializeParam(
          data['confidence_text'],
          ParamType.String,
          false,
        ),
        verifiedByPatient: deserializeParam(
          data['verified_by_patient'],
          ParamType.bool,
          false,
        ),
        needsVerification: deserializeParam(
          data['needs_verification'],
          ParamType.bool,
          false,
        ),
      );

  @override
  String toString() => 'ReportEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is ReportEntryStruct &&
        id == other.id &&
        testName == other.testName &&
        testDate == other.testDate &&
        fileUrl == other.fileUrl &&
        hasAnalysis == other.hasAnalysis &&
        extractedValuesText == other.extractedValuesText &&
        aiExplanation == other.aiExplanation &&
        confidenceText == other.confidenceText &&
        verifiedByPatient == other.verifiedByPatient &&
        needsVerification == other.needsVerification;
  }

  @override
  int get hashCode => const ListEquality().hash([
        id,
        testName,
        testDate,
        fileUrl,
        hasAnalysis,
        extractedValuesText,
        aiExplanation,
        confidenceText,
        verifiedByPatient,
        needsVerification
      ]);
}

ReportEntryStruct createReportEntryStruct({
  int? id,
  String? testName,
  String? testDate,
  String? fileUrl,
  bool? hasAnalysis,
  String? extractedValuesText,
  String? aiExplanation,
  String? confidenceText,
  bool? verifiedByPatient,
  bool? needsVerification,
}) =>
    ReportEntryStruct(
      id: id,
      testName: testName,
      testDate: testDate,
      fileUrl: fileUrl,
      hasAnalysis: hasAnalysis,
      extractedValuesText: extractedValuesText,
      aiExplanation: aiExplanation,
      confidenceText: confidenceText,
      verifiedByPatient: verifiedByPatient,
      needsVerification: needsVerification,
    );
