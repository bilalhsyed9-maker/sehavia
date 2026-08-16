// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct SugarReading
class SugarReadingStruct extends BaseStruct {
  SugarReadingStruct({
    /// SugarReading.id
    int? id,

    /// SugarReading.value_mgdl
    double? valueMgdl,

    /// SugarReading.reading_context
    String? readingContext,

    /// SugarReading.reading_time
    String? readingTime,

    /// SugarReading.alert_tier
    String? alertTier,
  })  : _id = id,
        _valueMgdl = valueMgdl,
        _readingContext = readingContext,
        _readingTime = readingTime,
        _alertTier = alertTier;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "value_mgdl" field.
  double? _valueMgdl;
  double get valueMgdl => _valueMgdl ?? 0.0;
  set valueMgdl(double? val) => _valueMgdl = val;

  void incrementValueMgdl(double amount) => valueMgdl = valueMgdl + amount;

  bool hasValueMgdl() => _valueMgdl != null;

  // "reading_context" field.
  String? _readingContext;
  String get readingContext => _readingContext ?? '';
  set readingContext(String? val) => _readingContext = val;

  bool hasReadingContext() => _readingContext != null;

  // "reading_time" field.
  String? _readingTime;
  String get readingTime => _readingTime ?? '';
  set readingTime(String? val) => _readingTime = val;

  bool hasReadingTime() => _readingTime != null;

  // "alert_tier" field.
  String? _alertTier;
  String get alertTier => _alertTier ?? '';
  set alertTier(String? val) => _alertTier = val;

  bool hasAlertTier() => _alertTier != null;

  static SugarReadingStruct fromMap(Map<String, dynamic> data) =>
      SugarReadingStruct(
        id: castToType<int>(data['id']),
        valueMgdl: castToType<double>(data['value_mgdl']),
        readingContext: data['reading_context'] as String?,
        readingTime: data['reading_time'] as String?,
        alertTier: data['alert_tier'] as String?,
      );

  static SugarReadingStruct? maybeFromMap(dynamic data) => data is Map
      ? SugarReadingStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'value_mgdl': _valueMgdl,
        'reading_context': _readingContext,
        'reading_time': _readingTime,
        'alert_tier': _alertTier,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'value_mgdl': serializeParam(
          _valueMgdl,
          ParamType.double,
        ),
        'reading_context': serializeParam(
          _readingContext,
          ParamType.String,
        ),
        'reading_time': serializeParam(
          _readingTime,
          ParamType.String,
        ),
        'alert_tier': serializeParam(
          _alertTier,
          ParamType.String,
        ),
      }.withoutNulls;

  static SugarReadingStruct fromSerializableMap(Map<String, dynamic> data) =>
      SugarReadingStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        valueMgdl: deserializeParam(
          data['value_mgdl'],
          ParamType.double,
          false,
        ),
        readingContext: deserializeParam(
          data['reading_context'],
          ParamType.String,
          false,
        ),
        readingTime: deserializeParam(
          data['reading_time'],
          ParamType.String,
          false,
        ),
        alertTier: deserializeParam(
          data['alert_tier'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'SugarReadingStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is SugarReadingStruct &&
        id == other.id &&
        valueMgdl == other.valueMgdl &&
        readingContext == other.readingContext &&
        readingTime == other.readingTime &&
        alertTier == other.alertTier;
  }

  @override
  int get hashCode => const ListEquality()
      .hash([id, valueMgdl, readingContext, readingTime, alertTier]);
}

SugarReadingStruct createSugarReadingStruct({
  int? id,
  double? valueMgdl,
  String? readingContext,
  String? readingTime,
  String? alertTier,
}) =>
    SugarReadingStruct(
      id: id,
      valueMgdl: valueMgdl,
      readingContext: readingContext,
      readingTime: readingTime,
      alertTier: alertTier,
    );
