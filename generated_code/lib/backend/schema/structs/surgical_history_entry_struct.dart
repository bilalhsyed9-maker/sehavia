// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct SurgicalHistoryEntry
class SurgicalHistoryEntryStruct extends BaseStruct {
  SurgicalHistoryEntryStruct({
    /// SurgicalHistoryEntry.id
    int? id,

    /// SurgicalHistoryEntry.procedure_name
    String? procedureName,

    /// SurgicalHistoryEntry.year
    String? year,

    /// SurgicalHistoryEntry.complications
    String? complications,
  })  : _id = id,
        _procedureName = procedureName,
        _year = year,
        _complications = complications;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "procedure_name" field.
  String? _procedureName;
  String get procedureName => _procedureName ?? '';
  set procedureName(String? val) => _procedureName = val;

  bool hasProcedureName() => _procedureName != null;

  // "year" field.
  String? _year;
  String get year => _year ?? '';
  set year(String? val) => _year = val;

  bool hasYear() => _year != null;

  // "complications" field.
  String? _complications;
  String get complications => _complications ?? '';
  set complications(String? val) => _complications = val;

  bool hasComplications() => _complications != null;

  static SurgicalHistoryEntryStruct fromMap(Map<String, dynamic> data) =>
      SurgicalHistoryEntryStruct(
        id: castToType<int>(data['id']),
        procedureName: data['procedure_name'] as String?,
        year: data['year'] as String?,
        complications: data['complications'] as String?,
      );

  static SurgicalHistoryEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? SurgicalHistoryEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'procedure_name': _procedureName,
        'year': _year,
        'complications': _complications,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'procedure_name': serializeParam(
          _procedureName,
          ParamType.String,
        ),
        'year': serializeParam(
          _year,
          ParamType.String,
        ),
        'complications': serializeParam(
          _complications,
          ParamType.String,
        ),
      }.withoutNulls;

  static SurgicalHistoryEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      SurgicalHistoryEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        procedureName: deserializeParam(
          data['procedure_name'],
          ParamType.String,
          false,
        ),
        year: deserializeParam(
          data['year'],
          ParamType.String,
          false,
        ),
        complications: deserializeParam(
          data['complications'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'SurgicalHistoryEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is SurgicalHistoryEntryStruct &&
        id == other.id &&
        procedureName == other.procedureName &&
        year == other.year &&
        complications == other.complications;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([id, procedureName, year, complications]);
}

SurgicalHistoryEntryStruct createSurgicalHistoryEntryStruct({
  int? id,
  String? procedureName,
  String? year,
  String? complications,
}) =>
    SurgicalHistoryEntryStruct(
      id: id,
      procedureName: procedureName,
      year: year,
      complications: complications,
    );
