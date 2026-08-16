// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct UpsertProfileResult
class UpsertProfileResultStruct extends BaseStruct {
  UpsertProfileResultStruct({
    /// UpsertProfileResult.status
    String? status,
  }) : _status = status;

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  set status(String? val) => _status = val;

  bool hasStatus() => _status != null;

  static UpsertProfileResultStruct fromMap(Map<String, dynamic> data) =>
      UpsertProfileResultStruct(
        status: data['status'] as String?,
      );

  static UpsertProfileResultStruct? maybeFromMap(dynamic data) => data is Map
      ? UpsertProfileResultStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'status': _status,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'status': serializeParam(
          _status,
          ParamType.String,
        ),
      }.withoutNulls;

  static UpsertProfileResultStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      UpsertProfileResultStruct(
        status: deserializeParam(
          data['status'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'UpsertProfileResultStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is UpsertProfileResultStruct && status == other.status;
  }

  @override
  int get hashCode => const ListEquality().hash([status]);
}

UpsertProfileResultStruct createUpsertProfileResultStruct({
  String? status,
}) =>
    UpsertProfileResultStruct(
      status: status,
    );
