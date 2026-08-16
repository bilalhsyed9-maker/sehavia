import '../database.dart';

class MenstrualCyclesTable extends SupabaseTable<MenstrualCyclesRow> {
  @override
  String get tableName => 'menstrual_cycles';

  @override
  MenstrualCyclesRow createRow(Map<String, dynamic> data) =>
      MenstrualCyclesRow(data);
}

class MenstrualCyclesRow extends SupabaseDataRow {
  MenstrualCyclesRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => MenstrualCyclesTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  DateTime? get periodStartDate => getField<DateTime>('period_start_date');
  set periodStartDate(DateTime? value) =>
      setField<DateTime>('period_start_date', value);

  DateTime? get periodEndDate => getField<DateTime>('period_end_date');
  set periodEndDate(DateTime? value) =>
      setField<DateTime>('period_end_date', value);

  int? get flowPadsPerDay => getField<int>('flow_pads_per_day');
  set flowPadsPerDay(int? value) => setField<int>('flow_pads_per_day', value);

  DateTime? get firstMensesDate => getField<DateTime>('first_menses_date');
  set firstMensesDate(DateTime? value) =>
      setField<DateTime>('first_menses_date', value);
}
