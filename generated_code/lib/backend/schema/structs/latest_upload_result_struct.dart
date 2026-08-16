// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct LatestUploadResult
class LatestUploadResultStruct extends BaseStruct {
  LatestUploadResultStruct({
    /// LatestUploadResult.path
    String? path,
  }) : _path = path;

  // "path" field.
  String? _path;
  String get path => _path ?? '';
  set path(String? val) => _path = val;

  bool hasPath() => _path != null;

  static LatestUploadResultStruct fromMap(Map<String, dynamic> data) =>
      LatestUploadResultStruct(
        path: data['path'] as String?,
      );

  static LatestUploadResultStruct? maybeFromMap(dynamic data) => data is Map
      ? LatestUploadResultStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'path': _path,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'path': serializeParam(
          _path,
          ParamType.String,
        ),
      }.withoutNulls;

  static LatestUploadResultStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      LatestUploadResultStruct(
        path: deserializeParam(
          data['path'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'LatestUploadResultStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is LatestUploadResultStruct && path == other.path;
  }

  @override
  int get hashCode => const ListEquality().hash([path]);
}

LatestUploadResultStruct createLatestUploadResultStruct({
  String? path,
}) =>
    LatestUploadResultStruct(
      path: path,
    );
