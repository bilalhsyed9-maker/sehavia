// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct ExerciseRoutineEntry
class ExerciseRoutineEntryStruct extends BaseStruct {
  ExerciseRoutineEntryStruct({
    /// ExerciseRoutineEntry.id
    int? id,

    /// ExerciseRoutineEntry.activity_type
    String? activityType,

    /// ExerciseRoutineEntry.duration_minutes
    String? durationMinutes,

    /// ExerciseRoutineEntry.frequency_per_week
    String? frequencyPerWeek,
  })  : _id = id,
        _activityType = activityType,
        _durationMinutes = durationMinutes,
        _frequencyPerWeek = frequencyPerWeek;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "activity_type" field.
  String? _activityType;
  String get activityType => _activityType ?? '';
  set activityType(String? val) => _activityType = val;

  bool hasActivityType() => _activityType != null;

  // "duration_minutes" field.
  String? _durationMinutes;
  String get durationMinutes => _durationMinutes ?? '';
  set durationMinutes(String? val) => _durationMinutes = val;

  bool hasDurationMinutes() => _durationMinutes != null;

  // "frequency_per_week" field.
  String? _frequencyPerWeek;
  String get frequencyPerWeek => _frequencyPerWeek ?? '';
  set frequencyPerWeek(String? val) => _frequencyPerWeek = val;

  bool hasFrequencyPerWeek() => _frequencyPerWeek != null;

  static ExerciseRoutineEntryStruct fromMap(Map<String, dynamic> data) =>
      ExerciseRoutineEntryStruct(
        id: castToType<int>(data['id']),
        activityType: data['activity_type'] as String?,
        durationMinutes: data['duration_minutes'] as String?,
        frequencyPerWeek: data['frequency_per_week'] as String?,
      );

  static ExerciseRoutineEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? ExerciseRoutineEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'activity_type': _activityType,
        'duration_minutes': _durationMinutes,
        'frequency_per_week': _frequencyPerWeek,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'activity_type': serializeParam(
          _activityType,
          ParamType.String,
        ),
        'duration_minutes': serializeParam(
          _durationMinutes,
          ParamType.String,
        ),
        'frequency_per_week': serializeParam(
          _frequencyPerWeek,
          ParamType.String,
        ),
      }.withoutNulls;

  static ExerciseRoutineEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      ExerciseRoutineEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        activityType: deserializeParam(
          data['activity_type'],
          ParamType.String,
          false,
        ),
        durationMinutes: deserializeParam(
          data['duration_minutes'],
          ParamType.String,
          false,
        ),
        frequencyPerWeek: deserializeParam(
          data['frequency_per_week'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'ExerciseRoutineEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is ExerciseRoutineEntryStruct &&
        id == other.id &&
        activityType == other.activityType &&
        durationMinutes == other.durationMinutes &&
        frequencyPerWeek == other.frequencyPerWeek;
  }

  @override
  int get hashCode => const ListEquality()
      .hash([id, activityType, durationMinutes, frequencyPerWeek]);
}

ExerciseRoutineEntryStruct createExerciseRoutineEntryStruct({
  int? id,
  String? activityType,
  String? durationMinutes,
  String? frequencyPerWeek,
}) =>
    ExerciseRoutineEntryStruct(
      id: id,
      activityType: activityType,
      durationMinutes: durationMinutes,
      frequencyPerWeek: frequencyPerWeek,
    );
