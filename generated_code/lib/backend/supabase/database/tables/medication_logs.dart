import '../database.dart';

class MedicationLogsTable extends SupabaseTable<MedicationLogsRow> {
  @override
  String get tableName => 'medication_logs';

  @override
  MedicationLogsRow createRow(Map<String, dynamic> data) =>
      MedicationLogsRow(data);
}

class MedicationLogsRow extends SupabaseDataRow {
  MedicationLogsRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => MedicationLogsTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get medicationId => getField<String>('medication_id');
  set medicationId(String? value) => setField<String>('medication_id', value);

  DateTime? get scheduledDatetime => getField<DateTime>('scheduled_datetime');
  set scheduledDatetime(DateTime? value) =>
      setField<DateTime>('scheduled_datetime', value);

  bool? get taken => getField<bool>('taken');
  set taken(bool? value) => setField<bool>('taken', value);

  DateTime? get takenAt => getField<DateTime>('taken_at');
  set takenAt(DateTime? value) => setField<DateTime>('taken_at', value);

  bool? get nextOfKinNotified => getField<bool>('next_of_kin_notified');
  set nextOfKinNotified(bool? value) =>
      setField<bool>('next_of_kin_notified', value);

  DateTime? get updatedAt => getField<DateTime>('updated_at');
  set updatedAt(DateTime? value) => setField<DateTime>('updated_at', value);
}
