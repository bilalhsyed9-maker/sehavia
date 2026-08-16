// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct BpReading
class BpReadingStruct extends BaseStruct {
  BpReadingStruct({
    /// BpReading.id
    int? id,

    /// BpReading.systolic
    int? systolic,

    /// BpReading.diastolic
    int? diastolic,

    /// BpReading.arm
    String? arm,

    /// BpReading.position
    String? position,

    /// BpReading.time_of_day
    String? timeOfDay,

    /// BpReading.reading_time
    String? readingTime,

    /// BpReading.alert_tier
    String? alertTier,
  })  : _id = id,
        _systolic = systolic,
        _diastolic = diastolic,
        _arm = arm,
        _position = position,
        _timeOfDay = timeOfDay,
        _readingTime = readingTime,
        _alertTier = alertTier;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "systolic" field.
  int? _systolic;
  int get systolic => _systolic ?? 0;
  set systolic(int? val) => _systolic = val;

  void incrementSystolic(int amount) => systolic = systolic + amount;

  bool hasSystolic() => _systolic != null;

  // "diastolic" field.
  int? _diastolic;
  int get diastolic => _diastolic ?? 0;
  set diastolic(int? val) => _diastolic = val;

  void incrementDiastolic(int amount) => diastolic = diastolic + amount;

  bool hasDiastolic() => _diastolic != null;

  // "arm" field.
  String? _arm;
  String get arm => _arm ?? '';
  set arm(String? val) => _arm = val;

  bool hasArm() => _arm != null;

  // "position" field.
  String? _position;
  String get position => _position ?? '';
  set position(String? val) => _position = val;

  bool hasPosition() => _position != null;

  // "time_of_day" field.
  String? _timeOfDay;
  String get timeOfDay => _timeOfDay ?? '';
  set timeOfDay(String? val) => _timeOfDay = val;

  bool hasTimeOfDay() => _timeOfDay != null;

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

  static BpReadingStruct fromMap(Map<String, dynamic> data) => BpReadingStruct(
        id: castToType<int>(data['id']),
        systolic: castToType<int>(data['systolic']),
        diastolic: castToType<int>(data['diastolic']),
        arm: data['arm'] as String?,
        position: data['position'] as String?,
        timeOfDay: data['time_of_day'] as String?,
        readingTime: data['reading_time'] as String?,
        alertTier: data['alert_tier'] as String?,
      );

  static BpReadingStruct? maybeFromMap(dynamic data) => data is Map
      ? BpReadingStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'systolic': _systolic,
        'diastolic': _diastolic,
        'arm': _arm,
        'position': _position,
        'time_of_day': _timeOfDay,
        'reading_time': _readingTime,
        'alert_tier': _alertTier,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'systolic': serializeParam(
          _systolic,
          ParamType.int,
        ),
        'diastolic': serializeParam(
          _diastolic,
          ParamType.int,
        ),
        'arm': serializeParam(
          _arm,
          ParamType.String,
        ),
        'position': serializeParam(
          _position,
          ParamType.String,
        ),
        'time_of_day': serializeParam(
          _timeOfDay,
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

  static BpReadingStruct fromSerializableMap(Map<String, dynamic> data) =>
      BpReadingStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        systolic: deserializeParam(
          data['systolic'],
          ParamType.int,
          false,
        ),
        diastolic: deserializeParam(
          data['diastolic'],
          ParamType.int,
          false,
        ),
        arm: deserializeParam(
          data['arm'],
          ParamType.String,
          false,
        ),
        position: deserializeParam(
          data['position'],
          ParamType.String,
          false,
        ),
        timeOfDay: deserializeParam(
          data['time_of_day'],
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
  String toString() => 'BpReadingStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is BpReadingStruct &&
        id == other.id &&
        systolic == other.systolic &&
        diastolic == other.diastolic &&
        arm == other.arm &&
        position == other.position &&
        timeOfDay == other.timeOfDay &&
        readingTime == other.readingTime &&
        alertTier == other.alertTier;
  }

  @override
  int get hashCode => const ListEquality().hash([
        id,
        systolic,
        diastolic,
        arm,
        position,
        timeOfDay,
        readingTime,
        alertTier
      ]);
}

BpReadingStruct createBpReadingStruct({
  int? id,
  int? systolic,
  int? diastolic,
  String? arm,
  String? position,
  String? timeOfDay,
  String? readingTime,
  String? alertTier,
}) =>
    BpReadingStruct(
      id: id,
      systolic: systolic,
      diastolic: diastolic,
      arm: arm,
      position: position,
      timeOfDay: timeOfDay,
      readingTime: readingTime,
      alertTier: alertTier,
    );
