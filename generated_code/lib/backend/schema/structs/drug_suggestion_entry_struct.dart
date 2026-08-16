// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct DrugSuggestionEntry
class DrugSuggestionEntryStruct extends BaseStruct {
  DrugSuggestionEntryStruct({
    /// DrugSuggestionEntry.id
    int? id,

    /// DrugSuggestionEntry.brand_name
    String? brandName,

    /// DrugSuggestionEntry.generic_name
    String? genericName,
  })  : _id = id,
        _brandName = brandName,
        _genericName = genericName;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "brand_name" field.
  String? _brandName;
  String get brandName => _brandName ?? '';
  set brandName(String? val) => _brandName = val;

  bool hasBrandName() => _brandName != null;

  // "generic_name" field.
  String? _genericName;
  String get genericName => _genericName ?? '';
  set genericName(String? val) => _genericName = val;

  bool hasGenericName() => _genericName != null;

  static DrugSuggestionEntryStruct fromMap(Map<String, dynamic> data) =>
      DrugSuggestionEntryStruct(
        id: castToType<int>(data['id']),
        brandName: data['brand_name'] as String?,
        genericName: data['generic_name'] as String?,
      );

  static DrugSuggestionEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? DrugSuggestionEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'brand_name': _brandName,
        'generic_name': _genericName,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'brand_name': serializeParam(
          _brandName,
          ParamType.String,
        ),
        'generic_name': serializeParam(
          _genericName,
          ParamType.String,
        ),
      }.withoutNulls;

  static DrugSuggestionEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      DrugSuggestionEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        brandName: deserializeParam(
          data['brand_name'],
          ParamType.String,
          false,
        ),
        genericName: deserializeParam(
          data['generic_name'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'DrugSuggestionEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is DrugSuggestionEntryStruct &&
        id == other.id &&
        brandName == other.brandName &&
        genericName == other.genericName;
  }

  @override
  int get hashCode => const ListEquality().hash([id, brandName, genericName]);
}

DrugSuggestionEntryStruct createDrugSuggestionEntryStruct({
  int? id,
  String? brandName,
  String? genericName,
}) =>
    DrugSuggestionEntryStruct(
      id: id,
      brandName: brandName,
      genericName: genericName,
    );
