import '../database.dart';

class DoctorsTable extends SupabaseTable<DoctorsRow> {
  @override
  String get tableName => 'doctors';

  @override
  DoctorsRow createRow(Map<String, dynamic> data) => DoctorsRow(data);
}

class DoctorsRow extends SupabaseDataRow {
  DoctorsRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => DoctorsTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  String? get name => getField<String>('name');
  set name(String? value) => setField<String>('name', value);

  String? get pmdcNumber => getField<String>('pmdc_number');
  set pmdcNumber(String? value) => setField<String>('pmdc_number', value);

  String? get specialty => getField<String>('specialty');
  set specialty(String? value) => setField<String>('specialty', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);
}
