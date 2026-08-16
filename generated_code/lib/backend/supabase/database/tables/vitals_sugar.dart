import '../database.dart';

class VitalsSugarTable extends SupabaseTable<VitalsSugarRow> {
  @override
  String get tableName => 'vitals_sugar';

  @override
  VitalsSugarRow createRow(Map<String, dynamic> data) => VitalsSugarRow(data);
}

class VitalsSugarRow extends SupabaseDataRow {
  VitalsSugarRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => VitalsSugarTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  double? get valueMgdl => getField<double>('value_mgdl');
  set valueMgdl(double? value) => setField<double>('value_mgdl', value);

  String? get readingContext => getField<String>('reading_context');
  set readingContext(String? value) =>
      setField<String>('reading_context', value);

  DateTime? get readingTime => getField<DateTime>('reading_time');
  set readingTime(DateTime? value) => setField<DateTime>('reading_time', value);

  String? get alertTier => getField<String>('alert_tier');
  set alertTier(String? value) => setField<String>('alert_tier', value);
}
