import '../database.dart';

class SleepHistoryTable extends SupabaseTable<SleepHistoryRow> {
  @override
  String get tableName => 'sleep_history';

  @override
  SleepHistoryRow createRow(Map<String, dynamic> data) => SleepHistoryRow(data);
}

class SleepHistoryRow extends SupabaseDataRow {
  SleepHistoryRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => SleepHistoryTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  PostgresTime? get sleepTime => getField<PostgresTime>('sleep_time');
  set sleepTime(PostgresTime? value) =>
      setField<PostgresTime>('sleep_time', value);

  PostgresTime? get wakeTime => getField<PostgresTime>('wake_time');
  set wakeTime(PostgresTime? value) =>
      setField<PostgresTime>('wake_time', value);

  double? get hoursSlept => getField<double>('hours_slept');
  set hoursSlept(double? value) => setField<double>('hours_slept', value);

  bool? get disturbed => getField<bool>('disturbed');
  set disturbed(bool? value) => setField<bool>('disturbed', value);

  String? get medicationName => getField<String>('medication_name');
  set medicationName(String? value) =>
      setField<String>('medication_name', value);

  String? get medicationDose => getField<String>('medication_dose');
  set medicationDose(String? value) =>
      setField<String>('medication_dose', value);

  String? get medicationFrequency => getField<String>('medication_frequency');
  set medicationFrequency(String? value) =>
      setField<String>('medication_frequency', value);
}
