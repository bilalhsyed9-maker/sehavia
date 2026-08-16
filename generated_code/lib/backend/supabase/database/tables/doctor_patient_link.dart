import '../database.dart';

class DoctorPatientLinkTable extends SupabaseTable<DoctorPatientLinkRow> {
  @override
  String get tableName => 'doctor_patient_link';

  @override
  DoctorPatientLinkRow createRow(Map<String, dynamic> data) =>
      DoctorPatientLinkRow(data);
}

class DoctorPatientLinkRow extends SupabaseDataRow {
  DoctorPatientLinkRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => DoctorPatientLinkTable();

  String? get id => getField<String>('id');
  set id(String? value) => setField<String>('id', value);

  String? get doctorId => getField<String>('doctor_id');
  set doctorId(String? value) => setField<String>('doctor_id', value);

  String? get patientId => getField<String>('patient_id');
  set patientId(String? value) => setField<String>('patient_id', value);

  DateTime? get linkedAt => getField<DateTime>('linked_at');
  set linkedAt(DateTime? value) => setField<DateTime>('linked_at', value);
}
