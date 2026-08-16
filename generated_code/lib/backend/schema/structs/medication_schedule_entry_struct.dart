// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct MedicationScheduleEntry
class MedicationScheduleEntryStruct extends BaseStruct {
  MedicationScheduleEntryStruct({
    /// MedicationScheduleEntry.id
    String? id,

    /// MedicationScheduleEntry.scheduled_time
    String? scheduledTime,
  })  : _id = id,
        _scheduledTime = scheduledTime;

  // "id" field.
  String? _id;
  String get id => _id ?? '';
  set id(String? val) => _id = val;

  bool hasId() => _id != null;

  // "scheduled_time" field.
  String? _scheduledTime;
  String get scheduledTime => _scheduledTime ?? '';
  set scheduledTime(String? val) => _scheduledTime = val;

  bool hasScheduledTime() => _scheduledTime != null;

  static MedicationScheduleEntryStruct fromMap(Map<String, dynamic> data) =>
      MedicationScheduleEntryStruct(
        id: data['id'] as String?,
        scheduledTime: data['scheduled_time'] as String?,
      );

  static MedicationScheduleEntryStruct? maybeFromMap(dynamic data) =>
      data is Map
          ? MedicationScheduleEntryStruct.fromMap(data.cast<String, dynamic>())
          : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'scheduled_time': _scheduledTime,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.String,
        ),
        'scheduled_time': serializeParam(
          _scheduledTime,
          ParamType.String,
        ),
      }.withoutNulls;

  static MedicationScheduleEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      MedicationScheduleEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.String,
          false,
        ),
        scheduledTime: deserializeParam(
          data['scheduled_time'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'MedicationScheduleEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is MedicationScheduleEntryStruct &&
        id == other.id &&
        scheduledTime == other.scheduledTime;
  }

  @override
  int get hashCode => const ListEquality().hash([id, scheduledTime]);
}

MedicationScheduleEntryStruct createMedicationScheduleEntryStruct({
  String? id,
  String? scheduledTime,
}) =>
    MedicationScheduleEntryStruct(
      id: id,
      scheduledTime: scheduledTime,
    );
