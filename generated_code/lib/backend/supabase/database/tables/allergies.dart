import '../database.dart';

class AllergiesTable extends SupabaseTable<AllergiesRow> {
  @override
  String get tableName => 'allergies';

  @override
  AllergiesRow createRow(Map<String, dynamic> data) => AllergiesRow(data);
}

class AllergiesRow extends SupabaseDataRow {
  AllergiesRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => AllergiesTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  int? get drugReferenceId => getField<int>('drug_reference_id');
  set drugReferenceId(int? value) => setField<int>('drug_reference_id', value);

  String? get drugNameEntered => getField<String>('drug_name_entered');
  set drugNameEntered(String? value) =>
      setField<String>('drug_name_entered', value);

  String? get reaction => getField<String>('reaction');
  set reaction(String? value) => setField<String>('reaction', value);

  bool? get verified => getField<bool>('verified');
  set verified(bool? value) => setField<bool>('verified', value);
}
