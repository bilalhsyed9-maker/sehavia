import '../database.dart';

class JobNatureTable extends SupabaseTable<JobNatureRow> {
  @override
  String get tableName => 'job_nature';

  @override
  JobNatureRow createRow(Map<String, dynamic> data) => JobNatureRow(data);
}

class JobNatureRow extends SupabaseDataRow {
  JobNatureRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => JobNatureTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  String? get category => getField<String>('category');
  set category(String? value) => setField<String>('category', value);

  String? get description => getField<String>('description');
  set description(String? value) => setField<String>('description', value);
}
