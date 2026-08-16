import '../database.dart';

class MedicationScheduleTable extends SupabaseTable<MedicationScheduleRow> {
  @override
  String get tableName => 'medication_schedule';

  @override
  MedicationScheduleRow createRow(Map<String, dynamic> data) =>
      MedicationScheduleRow(data);
}

class MedicationScheduleRow extends SupabaseDataRow {
  MedicationScheduleRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => MedicationScheduleTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get medicationId => getField<String>('medication_id');
  set medicationId(String? value) => setField<String>('medication_id', value);

  PostgresTime? get scheduledTime => getField<PostgresTime>('scheduled_time');
  set scheduledTime(PostgresTime? value) =>
      setField<PostgresTime>('scheduled_time', value);
}
