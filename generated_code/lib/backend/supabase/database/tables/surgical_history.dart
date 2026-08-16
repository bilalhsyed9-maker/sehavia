import '../database.dart';

class SurgicalHistoryTable extends SupabaseTable<SurgicalHistoryRow> {
  @override
  String get tableName => 'surgical_history';

  @override
  SurgicalHistoryRow createRow(Map<String, dynamic> data) =>
      SurgicalHistoryRow(data);
}

class SurgicalHistoryRow extends SupabaseDataRow {
  SurgicalHistoryRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => SurgicalHistoryTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  int? get year => getField<int>('year');
  set year(int? value) => setField<int>('year', value);

  String? get procedureName => getField<String>('procedure_name');
  set procedureName(String? value) => setField<String>('procedure_name', value);

  String? get complications => getField<String>('complications');
  set complications(String? value) => setField<String>('complications', value);
}
