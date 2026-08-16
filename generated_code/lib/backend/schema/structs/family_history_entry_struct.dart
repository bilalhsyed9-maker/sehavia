// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct FamilyHistoryEntry
class FamilyHistoryEntryStruct extends BaseStruct {
  FamilyHistoryEntryStruct({
    /// FamilyHistoryEntry.id
    int? id,

    /// FamilyHistoryEntry.relation
    String? relation,

    /// FamilyHistoryEntry.condition_text
    String? conditionText,
  })  : _id = id,
        _relation = relation,
        _conditionText = conditionText;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "relation" field.
  String? _relation;
  String get relation => _relation ?? '';
  set relation(String? val) => _relation = val;

  bool hasRelation() => _relation != null;

  // "condition_text" field.
  String? _conditionText;
  String get conditionText => _conditionText ?? '';
  set conditionText(String? val) => _conditionText = val;

  bool hasConditionText() => _conditionText != null;

  static FamilyHistoryEntryStruct fromMap(Map<String, dynamic> data) =>
      FamilyHistoryEntryStruct(
        id: castToType<int>(data['id']),
        relation: data['relation'] as String?,
        conditionText: data['condition_text'] as String?,
      );

  static FamilyHistoryEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? FamilyHistoryEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'relation': _relation,
        'condition_text': _conditionText,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'relation': serializeParam(
          _relation,
          ParamType.String,
        ),
        'condition_text': serializeParam(
          _conditionText,
          ParamType.String,
        ),
      }.withoutNulls;

  static FamilyHistoryEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      FamilyHistoryEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        relation: deserializeParam(
          data['relation'],
          ParamType.String,
          false,
        ),
        conditionText: deserializeParam(
          data['condition_text'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'FamilyHistoryEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is FamilyHistoryEntryStruct &&
        id == other.id &&
        relation == other.relation &&
        conditionText == other.conditionText;
  }

  @override
  int get hashCode => const ListEquality().hash([id, relation, conditionText]);
}

FamilyHistoryEntryStruct createFamilyHistoryEntryStruct({
  int? id,
  String? relation,
  String? conditionText,
}) =>
    FamilyHistoryEntryStruct(
      id: id,
      relation: relation,
      conditionText: conditionText,
    );
