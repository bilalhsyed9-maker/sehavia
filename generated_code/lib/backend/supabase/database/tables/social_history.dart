import '../database.dart';

class SocialHistoryTable extends SupabaseTable<SocialHistoryRow> {
  @override
  String get tableName => 'social_history';

  @override
  SocialHistoryRow createRow(Map<String, dynamic> data) =>
      SocialHistoryRow(data);
}

class SocialHistoryRow extends SupabaseDataRow {
  SocialHistoryRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => SocialHistoryTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  DateTime? get smokingStartDate => getField<DateTime>('smoking_start_date');
  set smokingStartDate(DateTime? value) =>
      setField<DateTime>('smoking_start_date', value);

  int? get cigarettesPerDay => getField<int>('cigarettes_per_day');
  set cigarettesPerDay(int? value) =>
      setField<int>('cigarettes_per_day', value);

  String? get alcoholType => getField<String>('alcohol_type');
  set alcoholType(String? value) => setField<String>('alcohol_type', value);

  String? get alcoholFrequency => getField<String>('alcohol_frequency');
  set alcoholFrequency(String? value) =>
      setField<String>('alcohol_frequency', value);

  int? get alcoholYears => getField<int>('alcohol_years');
  set alcoholYears(int? value) => setField<int>('alcohol_years', value);

  String? get drugSubstance => getField<String>('drug_substance');
  set drugSubstance(String? value) => setField<String>('drug_substance', value);

  String? get drugQuantity => getField<String>('drug_quantity');
  set drugQuantity(String? value) => setField<String>('drug_quantity', value);

  int? get drugYears => getField<int>('drug_years');
  set drugYears(int? value) => setField<int>('drug_years', value);
}
