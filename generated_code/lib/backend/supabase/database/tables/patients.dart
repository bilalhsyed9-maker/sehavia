import '../database.dart';

class PatientsTable extends SupabaseTable<PatientsRow> {
  @override
  String get tableName => 'patients';

  @override
  PatientsRow createRow(Map<String, dynamic> data) => PatientsRow(data);
}

class PatientsRow extends SupabaseDataRow {
  PatientsRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => PatientsTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  String? get authUserId => getField<String>('auth_user_id');
  set authUserId(String? value) => setField<String>('auth_user_id', value);

  String? get name => getField<String>('name');
  set name(String? value) => setField<String>('name', value);

  int? get age => getField<int>('age');
  set age(int? value) => setField<int>('age', value);

  String? get gender => getField<String>('gender');
  set gender(String? value) => setField<String>('gender', value);

  String? get cnic => getField<String>('cnic');
  set cnic(String? value) => setField<String>('cnic', value);

  String? get address => getField<String>('address');
  set address(String? value) => setField<String>('address', value);

  double? get weightKg => getField<double>('weight_kg');
  set weightKg(double? value) => setField<double>('weight_kg', value);

  double? get heightCm => getField<double>('height_cm');
  set heightCm(double? value) => setField<double>('height_cm', value);

  double? get bmi => getField<double>('bmi');
  set bmi(double? value) => setField<double>('bmi', value);

  String? get nextOfKinName => getField<String>('next_of_kin_name');
  set nextOfKinName(String? value) =>
      setField<String>('next_of_kin_name', value);

  String? get nextOfKinRelation => getField<String>('next_of_kin_relation');
  set nextOfKinRelation(String? value) =>
      setField<String>('next_of_kin_relation', value);

  String? get nextOfKinWhatsapp => getField<String>('next_of_kin_whatsapp');
  set nextOfKinWhatsapp(String? value) =>
      setField<String>('next_of_kin_whatsapp', value);

  DateTime? get createdAt => getField<DateTime>('created_at');
  set createdAt(DateTime? value) => setField<DateTime>('created_at', value);
}
