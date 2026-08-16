// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct LinkRequestResult
class LinkRequestResultStruct extends BaseStruct {
  LinkRequestResultStruct({
    /// LinkRequestResult.status
    String? status,

    /// LinkRequestResult.message
    String? message,
  })  : _status = status,
        _message = message;

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  set status(String? val) => _status = val;

  bool hasStatus() => _status != null;

  // "message" field.
  String? _message;
  String get message => _message ?? '';
  set message(String? val) => _message = val;

  bool hasMessage() => _message != null;

  static LinkRequestResultStruct fromMap(Map<String, dynamic> data) =>
      LinkRequestResultStruct(
        status: data['status'] as String?,
        message: data['message'] as String?,
      );

  static LinkRequestResultStruct? maybeFromMap(dynamic data) => data is Map
      ? LinkRequestResultStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'status': _status,
        'message': _message,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'status': serializeParam(
          _status,
          ParamType.String,
        ),
        'message': serializeParam(
          _message,
          ParamType.String,
        ),
      }.withoutNulls;

  static LinkRequestResultStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      LinkRequestResultStruct(
        status: deserializeParam(
          data['status'],
          ParamType.String,
          false,
        ),
        message: deserializeParam(
          data['message'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'LinkRequestResultStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is LinkRequestResultStruct &&
        status == other.status &&
        message == other.message;
  }

  @override
  int get hashCode => const ListEquality().hash([status, message]);
}

LinkRequestResultStruct createLinkRequestResultStruct({
  String? status,
  String? message,
}) =>
    LinkRequestResultStruct(
      status: status,
      message: message,
    );
