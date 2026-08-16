import '../database.dart';

class MedicalConditionsTable extends SupabaseTable<MedicalConditionsRow> {
  @override
  String get tableName => 'medical_conditions';

  @override
  MedicalConditionsRow createRow(Map<String, dynamic> data) =>
      MedicalConditionsRow(data);
}

class MedicalConditionsRow extends SupabaseDataRow {
  MedicalConditionsRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => MedicalConditionsTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  int? get conditionId => getField<int>('condition_id');
  set conditionId(int? value) => setField<int>('condition_id', value);

  String? get otherConditionText => getField<String>('other_condition_text');
  set otherConditionText(String? value) =>
      setField<String>('other_condition_text', value);

  int? get yearDiagnosed => getField<int>('year_diagnosed');
  set yearDiagnosed(int? value) => setField<int>('year_diagnosed', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);
}
