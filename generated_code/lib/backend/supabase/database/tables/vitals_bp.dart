import '../database.dart';

class VitalsBpTable extends SupabaseTable<VitalsBpRow> {
  @override
  String get tableName => 'vitals_bp';

  @override
  VitalsBpRow createRow(Map<String, dynamic> data) => VitalsBpRow(data);
}

class VitalsBpRow extends SupabaseDataRow {
  VitalsBpRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => VitalsBpTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  int? get systolic => getField<int>('systolic');
  set systolic(int? value) => setField<int>('systolic', value);

  int? get diastolic => getField<int>('diastolic');
  set diastolic(int? value) => setField<int>('diastolic', value);

  DateTime? get readingTime => getField<DateTime>('reading_time');
  set readingTime(DateTime? value) => setField<DateTime>('reading_time', value);

  String? get timeOfDay => getField<String>('time_of_day');
  set timeOfDay(String? value) => setField<String>('time_of_day', value);

  String? get arm => getField<String>('arm');
  set arm(String? value) => setField<String>('arm', value);

  String? get position => getField<String>('position');
  set position(String? value) => setField<String>('position', value);

  String? get location => getField<String>('location');
  set location(String? value) => setField<String>('location', value);

  String? get alertTier => getField<String>('alert_tier');
  set alertTier(String? value) => setField<String>('alert_tier', value);
}
