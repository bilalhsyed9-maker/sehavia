// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct AllergyEntry
class AllergyEntryStruct extends BaseStruct {
  AllergyEntryStruct({
    /// AllergyEntry.id
    int? id,

    /// AllergyEntry.drug_name_entered
    String? drugNameEntered,

    /// AllergyEntry.reaction
    String? reaction,
  })  : _id = id,
        _drugNameEntered = drugNameEntered,
        _reaction = reaction;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "drug_name_entered" field.
  String? _drugNameEntered;
  String get drugNameEntered => _drugNameEntered ?? '';
  set drugNameEntered(String? val) => _drugNameEntered = val;

  bool hasDrugNameEntered() => _drugNameEntered != null;

  // "reaction" field.
  String? _reaction;
  String get reaction => _reaction ?? '';
  set reaction(String? val) => _reaction = val;

  bool hasReaction() => _reaction != null;

  static AllergyEntryStruct fromMap(Map<String, dynamic> data) =>
      AllergyEntryStruct(
        id: castToType<int>(data['id']),
        drugNameEntered: data['drug_name_entered'] as String?,
        reaction: data['reaction'] as String?,
      );

  static AllergyEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? AllergyEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'drug_name_entered': _drugNameEntered,
        'reaction': _reaction,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'drug_name_entered': serializeParam(
          _drugNameEntered,
          ParamType.String,
        ),
        'reaction': serializeParam(
          _reaction,
          ParamType.String,
        ),
      }.withoutNulls;

  static AllergyEntryStruct fromSerializableMap(Map<String, dynamic> data) =>
      AllergyEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        drugNameEntered: deserializeParam(
          data['drug_name_entered'],
          ParamType.String,
          false,
        ),
        reaction: deserializeParam(
          data['reaction'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'AllergyEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is AllergyEntryStruct &&
        id == other.id &&
        drugNameEntered == other.drugNameEntered &&
        reaction == other.reaction;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([id, drugNameEntered, reaction]);
}

AllergyEntryStruct createAllergyEntryStruct({
  int? id,
  String? drugNameEntered,
  String? reaction,
}) =>
    AllergyEntryStruct(
      id: id,
      drugNameEntered: drugNameEntered,
      reaction: reaction,
    );
