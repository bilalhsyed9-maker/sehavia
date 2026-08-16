import '../database.dart';

class ConditionsListTable extends SupabaseTable<ConditionsListRow> {
  @override
  String get tableName => 'conditions_list';

  @override
  ConditionsListRow createRow(Map<String, dynamic> data) =>
      ConditionsListRow(data);
}

class ConditionsListRow extends SupabaseDataRow {
  ConditionsListRow(Map<String, dynamic> data) : super(data);

  @override
  SupabaseTable get table => ConditionsListTable();

  int get id => getField<int>('id')!;
  set id(int value) => setField<int>('id', value);

  String? get name => getField<String>('name');
  set name(String? value) => setField<String>('name', value);

  String? get category => getField<String>('category');
  set category(String? value) => setField<String>('category', value);
}
