// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct ConditionEntry
class ConditionEntryStruct extends BaseStruct {
  ConditionEntryStruct({
    /// ConditionEntry.id
    int? id,

    /// ConditionEntry.condition_name
    String? conditionName,

    /// ConditionEntry.year_diagnosed
    String? yearDiagnosed,
  })  : _id = id,
        _conditionName = conditionName,
        _yearDiagnosed = yearDiagnosed;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "condition_name" field.
  String? _conditionName;
  String get conditionName => _conditionName ?? '';
  set conditionName(String? val) => _conditionName = val;

  bool hasConditionName() => _conditionName != null;

  // "year_diagnosed" field.
  String? _yearDiagnosed;
  String get yearDiagnosed => _yearDiagnosed ?? '';
  set yearDiagnosed(String? val) => _yearDiagnosed = val;

  bool hasYearDiagnosed() => _yearDiagnosed != null;

  static ConditionEntryStruct fromMap(Map<String, dynamic> data) =>
      ConditionEntryStruct(
        id: castToType<int>(data['id']),
        conditionName: data['condition_name'] as String?,
        yearDiagnosed: data['year_diagnosed'] as String?,
      );

  static ConditionEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? ConditionEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'condition_name': _conditionName,
        'year_diagnosed': _yearDiagnosed,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'condition_name': serializeParam(
          _conditionName,
          ParamType.String,
        ),
        'year_diagnosed': serializeParam(
          _yearDiagnosed,
          ParamType.String,
        ),
      }.withoutNulls;

  static ConditionEntryStruct fromSerializableMap(Map<String, dynamic> data) =>
      ConditionEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        conditionName: deserializeParam(
          data['condition_name'],
          ParamType.String,
          false,
        ),
        yearDiagnosed: deserializeParam(
          data['year_diagnosed'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'ConditionEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is ConditionEntryStruct &&
        id == other.id &&
        conditionName == other.conditionName &&
        yearDiagnosed == other.yearDiagnosed;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([id, conditionName, yearDiagnosed]);
}

ConditionEntryStruct createConditionEntryStruct({
  int? id,
  String? conditionName,
  String? yearDiagnosed,
}) =>
    ConditionEntryStruct(
      id: id,
      conditionName: conditionName,
      yearDiagnosed: yearDiagnosed,
    );
