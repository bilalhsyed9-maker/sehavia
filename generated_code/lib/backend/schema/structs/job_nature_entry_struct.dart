// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct JobNatureEntry
class JobNatureEntryStruct extends BaseStruct {
  JobNatureEntryStruct({
    /// JobNatureEntry.id
    int? id,

    /// JobNatureEntry.category
    String? category,

    /// JobNatureEntry.description
    String? description,
  })  : _id = id,
        _category = category,
        _description = description;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "category" field.
  String? _category;
  String get category => _category ?? '';
  set category(String? val) => _category = val;

  bool hasCategory() => _category != null;

  // "description" field.
  String? _description;
  String get description => _description ?? '';
  set description(String? val) => _description = val;

  bool hasDescription() => _description != null;

  static JobNatureEntryStruct fromMap(Map<String, dynamic> data) =>
      JobNatureEntryStruct(
        id: castToType<int>(data['id']),
        category: data['category'] as String?,
        description: data['description'] as String?,
      );

  static JobNatureEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? JobNatureEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'category': _category,
        'description': _description,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'category': serializeParam(
          _category,
          ParamType.String,
        ),
        'description': serializeParam(
          _description,
          ParamType.String,
        ),
      }.withoutNulls;

  static JobNatureEntryStruct fromSerializableMap(Map<String, dynamic> data) =>
      JobNatureEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        category: deserializeParam(
          data['category'],
          ParamType.String,
          false,
        ),
        description: deserializeParam(
          data['description'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'JobNatureEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is JobNatureEntryStruct &&
        id == other.id &&
        category == other.category &&
        description == other.description;
  }

  @override
  int get hashCode => const ListEquality().hash([id, category, description]);
}

JobNatureEntryStruct createJobNatureEntryStruct({
  int? id,
  String? category,
  String? description,
}) =>
    JobNatureEntryStruct(
      id: id,
      category: category,
      description: description,
    );
