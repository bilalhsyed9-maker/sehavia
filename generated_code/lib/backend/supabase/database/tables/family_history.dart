import '../database.dart';

class FamilyHistoryTable extends SupabaseTable<FamilyHistoryRow> {
  @override
  String get tableName => 'family_history';

  @override
  FamilyHistoryRow createRow(Map<String, dynamic> data) =>
      FamilyHistoryRow(data);
}

class FamilyHistoryRow extends SupabaseDataRow {
  FamilyHistoryRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => FamilyHistoryTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  String? get relation => getField<String>('relation');
  set relation(String? value) => setField<String>('relation', value);

  String? get conditionText => getField<String>('condition_text');
  set conditionText(String? value) => setField<String>('condition_text', value);
}
