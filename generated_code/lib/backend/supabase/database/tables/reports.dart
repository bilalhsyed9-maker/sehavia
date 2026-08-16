import '../database.dart';

class ReportsTable extends SupabaseTable<ReportsRow> {
  @override
  String get tableName => 'reports';

  @override
  ReportsRow createRow(Map<String, dynamic> data) => ReportsRow(data);
}

class ReportsRow extends SupabaseDataRow {
  ReportsRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => ReportsTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  String? get fileUrl => getField<String>('file_url');
  set fileUrl(String? value) => setField<String>('file_url', value);

  String? get testName => getField<String>('test_name');
  set testName(String? value) => setField<String>('test_name', value);

  DateTime? get testDate => getField<DateTime>('test_date');
  set testDate(DateTime? value) => setField<DateTime>('test_date', value);

  dynamic? get extractedValues => getField<dynamic>('extracted_values');
  set extractedValues(dynamic? value) =>
      setField<dynamic>('extracted_values', value);

  String? get aiExplanation => getField<String>('ai_explanation');
  set aiExplanation(String? value) => setField<String>('ai_explanation', value);

  double? get confidenceScore => getField<double>('confidence_score');
  set confidenceScore(double? value) =>
      setField<double>('confidence_score', value);

  bool? get verifiedByPatient => getField<bool>('verified_by_patient');
  set verifiedByPatient(bool? value) =>
      setField<bool>('verified_by_patient', value);

  DateTime? get uploadedAt => getField<DateTime>('uploaded_at');
  set uploadedAt(DateTime? value) => setField<DateTime>('uploaded_at', value);
}
