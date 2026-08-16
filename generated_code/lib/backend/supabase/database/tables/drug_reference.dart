import '../database.dart';

class DrugReferenceTable extends SupabaseTable<DrugReferenceRow> {
  @override
  String get tableName => 'drug_reference';

  @override
  DrugReferenceRow createRow(Map<String, dynamic> data) =>
      DrugReferenceRow(data);
}

class DrugReferenceRow extends SupabaseDataRow {
  DrugReferenceRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => DrugReferenceTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  String? get brandName => getField<String>('brand_name');
  set brandName(String? value) => setField<String>('brand_name', value);

  String? get genericName => getField<String>('generic_name');
  set genericName(String? value) => setField<String>('generic_name', value);

  String? get formulation => getField<String>('formulation');
  set formulation(String? value) => setField<String>('formulation', value);

  String? get manufacturer => getField<String>('manufacturer');
  set manufacturer(String? value) => setField<String>('manufacturer', value);

  String? get drapRegistrationNo => getField<String>('drap_registration_no');
  set drapRegistrationNo(String? value) =>
      setField<String>('drap_registration_no', value);
}
