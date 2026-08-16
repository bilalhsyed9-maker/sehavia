// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct DietPlanEntry
class DietPlanEntryStruct extends BaseStruct {
  DietPlanEntryStruct({
    /// DietPlanEntry.id
    String? id,

    /// DietPlanEntry.generated_at
    String? generatedAt,

    /// DietPlanEntry.content_text
    String? contentText,

    /// DietPlanEntry.status
    String? status,
  })  : _id = id,
        _generatedAt = generatedAt,
        _contentText = contentText,
        _status = status;

  // "id" field.
  String? _id;
  String get id => _id ?? '';
  set id(String? val) => _id = val;

  bool hasId() => _id != null;

  // "generated_at" field.
  String? _generatedAt;
  String get generatedAt => _generatedAt ?? '';
  set generatedAt(String? val) => _generatedAt = val;

  bool hasGeneratedAt() => _generatedAt != null;

  // "content_text" field.
  String? _contentText;
  String get contentText => _contentText ?? '';
  set contentText(String? val) => _contentText = val;

  bool hasContentText() => _contentText != null;

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  set status(String? val) => _status = val;

  bool hasStatus() => _status != null;

  static DietPlanEntryStruct fromMap(Map<String, dynamic> data) =>
      DietPlanEntryStruct(
        id: data['id'] as String?,
        generatedAt: data['generated_at'] as String?,
        contentText: data['content_text'] as String?,
        status: data['status'] as String?,
      );

  static DietPlanEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? DietPlanEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'generated_at': _generatedAt,
        'content_text': _contentText,
        'status': _status,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.String,
        ),
        'generated_at': serializeParam(
          _generatedAt,
          ParamType.String,
        ),
        'content_text': serializeParam(
          _contentText,
          ParamType.String,
        ),
        'status': serializeParam(
          _status,
          ParamType.String,
        ),
      }.withoutNulls;

  static DietPlanEntryStruct fromSerializableMap(Map<String, dynamic> data) =>
      DietPlanEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.String,
          false,
        ),
        generatedAt: deserializeParam(
          data['generated_at'],
          ParamType.String,
          false,
        ),
        contentText: deserializeParam(
          data['content_text'],
          ParamType.String,
          false,
        ),
        status: deserializeParam(
          data['status'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'DietPlanEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is DietPlanEntryStruct &&
        id == other.id &&
        generatedAt == other.generatedAt &&
        contentText == other.contentText &&
        status == other.status;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([id, generatedAt, contentText, status]);
}

DietPlanEntryStruct createDietPlanEntryStruct({
  String? id,
  String? generatedAt,
  String? contentText,
  String? status,
}) =>
    DietPlanEntryStruct(
      id: id,
      generatedAt: generatedAt,
      contentText: contentText,
      status: status,
    );
