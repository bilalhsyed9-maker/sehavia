import '../database.dart';

class MedicationsTable extends SupabaseTable<MedicationsRow> {
  @override
  String get tableName => 'medications';

  @override
  MedicationsRow createRow(Map<String, dynamic> data) => MedicationsRow(data);
}

class MedicationsRow extends SupabaseDataRow {
  MedicationsRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => MedicationsTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  int? get drugReferenceId => getField<int>('drug_reference_id');
  set drugReferenceId(int? value) => setField<int>('drug_reference_id', value);

  String? get nameEntered => getField<String>('name_entered');
  set nameEntered(String? value) => setField<String>('name_entered', value);

  String? get dosage => getField<String>('dosage');
  set dosage(String? value) => setField<String>('dosage', value);

  String? get frequency => getField<String>('frequency');
  set frequency(String? value) => setField<String>('frequency', value);

  DateTime? get startDate => getField<DateTime>('start_date');
  set startDate(DateTime? value) => setField<DateTime>('start_date', value);

  DateTime? get endDate => getField<DateTime>('end_date');
  set endDate(DateTime? value) => setField<DateTime>('end_date', value);

  String? get status => getField<String>('status');
  set status(String? value) => setField<String>('status', value);

  DateTime? get updatedAt => getField<DateTime>('updated_at');
  set updatedAt(DateTime? value) => setField<DateTime>('updated_at', value);
}
