// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct SocialHistoryEntry
class SocialHistoryEntryStruct extends BaseStruct {
  SocialHistoryEntryStruct({
    /// SocialHistoryEntry.id
    int? id,

    /// SocialHistoryEntry.summary
    String? summary,
  })  : _id = id,
        _summary = summary;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "summary" field.
  String? _summary;
  String get summary => _summary ?? '';
  set summary(String? val) => _summary = val;

  bool hasSummary() => _summary != null;

  static SocialHistoryEntryStruct fromMap(Map<String, dynamic> data) =>
      SocialHistoryEntryStruct(
        id: castToType<int>(data['id']),
        summary: data['summary'] as String?,
      );

  static SocialHistoryEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? SocialHistoryEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'summary': _summary,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'summary': serializeParam(
          _summary,
          ParamType.String,
        ),
      }.withoutNulls;

  static SocialHistoryEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      SocialHistoryEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        summary: deserializeParam(
          data['summary'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'SocialHistoryEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is SocialHistoryEntryStruct &&
        id == other.id &&
        summary == other.summary;
  }

  @override
  int get hashCode => const ListEquality().hash([id, summary]);
}

SocialHistoryEntryStruct createSocialHistoryEntryStruct({
  int? id,
  String? summary,
}) =>
    SocialHistoryEntryStruct(
      id: id,
      summary: summary,
    );
