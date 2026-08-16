import '../database.dart';

class ConsentsTable extends SupabaseTable<ConsentsRow> {
  @override
  String get tableName => 'consents';

  @override
  ConsentsRow createRow(Map<String, dynamic> data) => ConsentsRow(data);
}

class ConsentsRow extends SupabaseDataRow {
  ConsentsRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => ConsentsTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  String? get consentType => getField<String>('consent_type');
  set consentType(String? value) => setField<String>('consent_type', value);

  bool? get agreed => getField<bool>('agreed');
  set agreed(bool? value) => setField<bool>('agreed', value);

  DateTime? get agreedAt => getField<DateTime>('agreed_at');
  set agreedAt(DateTime? value) => setField<DateTime>('agreed_at', value);
}
