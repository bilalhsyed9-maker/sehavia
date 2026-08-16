import '../database.dart';

class DietPlansTable extends SupabaseTable<DietPlansRow> {
  @override
  String get tableName => 'diet_plans';

  @override
  DietPlansRow createRow(Map<String, dynamic> data) => DietPlansRow(data);
}

class DietPlansRow extends SupabaseDataRow {
  DietPlansRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => DietPlansTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  DateTime? get generatedAt => getField<DateTime>('generated_at');
  set generatedAt(DateTime? value) => setField<DateTime>('generated_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  dynamic? get content => getField<dynamic>('content');
  set content(dynamic? value) => setField<dynamic>('content', value);

  String? get status => getField<String>('status');
  set status(String? value) => setField<String>('status', value);

  String? get reviewedByDoctorId => getField<String>('reviewed_by_doctor_id');
  set reviewedByDoctorId(String? value) =>
      setField<String>('reviewed_by_doctor_id', value);

  DateTime? get reviewedAt => getField<DateTime>('reviewed_at');
  set reviewedAt(DateTime? value) => setField<DateTime>('reviewed_at', value);

  DateTime? get updatedAt => getField<DateTime>('updated_at');
  set updatedAt(DateTime? value) => setField<DateTime>('updated_at', value);
}
