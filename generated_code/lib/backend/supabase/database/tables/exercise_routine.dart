import '../database.dart';

class ExerciseRoutineTable extends SupabaseTable<ExerciseRoutineRow> {
  @override
  String get tableName => 'exercise_routine';

  @override
  ExerciseRoutineRow createRow(Map<String, dynamic> data) =>
      ExerciseRoutineRow(data);
}

class ExerciseRoutineRow extends SupabaseDataRow {
  ExerciseRoutineRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => ExerciseRoutineTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  String? get activityType => getField<String>('activity_type');
  set activityType(String? value) => setField<String>('activity_type', value);

  int? get durationMinutes => getField<int>('duration_minutes');
  set durationMinutes(int? value) => setField<int>('duration_minutes', value);

  int? get frequencyPerWeek => getField<int>('frequency_per_week');
  set frequencyPerWeek(int? value) =>
      setField<int>('frequency_per_week', value);
}
