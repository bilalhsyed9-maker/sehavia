// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct MedicationLogEntry
class MedicationLogEntryStruct extends BaseStruct {
  MedicationLogEntryStruct({
    /// MedicationLogEntry.id
    String? id,

    /// MedicationLogEntry.taken
    bool? taken,

    /// MedicationLogEntry.taken_at
    String? takenAt,

    /// The slot this entry corresponds to, for missed doses (empty for real 'Mark
    /// as Taken Now' entries, which have no fixed slot).
    String? scheduledDatetime,
  })  : _id = id,
        _taken = taken,
        _takenAt = takenAt,
        _scheduledDatetime = scheduledDatetime;

  // "id" field.
  String? _id;
  String get id => _id ?? '';
  set id(String? val) => _id = val;

  bool hasId() => _id != null;

  // "taken" field.
  bool? _taken;
  bool get taken => _taken ?? false;
  set taken(bool? val) => _taken = val;

  bool hasTaken() => _taken != null;

  // "taken_at" field.
  String? _takenAt;
  String get takenAt => _takenAt ?? '';
  set takenAt(String? val) => _takenAt = val;

  bool hasTakenAt() => _takenAt != null;

  // "scheduled_datetime" field.
  String? _scheduledDatetime;
  String get scheduledDatetime => _scheduledDatetime ?? '';
  set scheduledDatetime(String? val) => _scheduledDatetime = val;

  bool hasScheduledDatetime() => _scheduledDatetime != null;

  static MedicationLogEntryStruct fromMap(Map<String, dynamic> data) =>
      MedicationLogEntryStruct(
        id: data['id'] as String?,
        taken: data['taken'] as bool?,
        takenAt: data['taken_at'] as String?,
        scheduledDatetime: data['scheduled_datetime'] as String?,
      );

  static MedicationLogEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? MedicationLogEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'taken': _taken,
        'taken_at': _takenAt,
        'scheduled_datetime': _scheduledDatetime,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.String,
        ),
        'taken': serializeParam(
          _taken,
          ParamType.bool,
        ),
        'taken_at': serializeParam(
          _takenAt,
          ParamType.String,
        ),
        'scheduled_datetime': serializeParam(
          _scheduledDatetime,
          ParamType.String,
        ),
      }.withoutNulls;

  static MedicationLogEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      MedicationLogEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.String,
          false,
        ),
        taken: deserializeParam(
          data['taken'],
          ParamType.bool,
          false,
        ),
        takenAt: deserializeParam(
          data['taken_at'],
          ParamType.String,
          false,
        ),
        scheduledDatetime: deserializeParam(
          data['scheduled_datetime'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'MedicationLogEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is MedicationLogEntryStruct &&
        id == other.id &&
        taken == other.taken &&
        takenAt == other.takenAt &&
        scheduledDatetime == other.scheduledDatetime;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([id, taken, takenAt, scheduledDatetime]);
}

MedicationLogEntryStruct createMedicationLogEntryStruct({
  String? id,
  bool? taken,
  String? takenAt,
  String? scheduledDatetime,
}) =>
    MedicationLogEntryStruct(
      id: id,
      taken: taken,
      takenAt: takenAt,
      scheduledDatetime: scheduledDatetime,
    );
