// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct SleepHistoryEntry
class SleepHistoryEntryStruct extends BaseStruct {
  SleepHistoryEntryStruct({
    /// SleepHistoryEntry.id
    int? id,

    /// SleepHistoryEntry.sleep_time
    String? sleepTime,

    /// SleepHistoryEntry.wake_time
    String? wakeTime,

    /// SleepHistoryEntry.hours_slept
    String? hoursSlept,

    /// SleepHistoryEntry.disturbed
    String? disturbed,
  })  : _id = id,
        _sleepTime = sleepTime,
        _wakeTime = wakeTime,
        _hoursSlept = hoursSlept,
        _disturbed = disturbed;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "sleep_time" field.
  String? _sleepTime;
  String get sleepTime => _sleepTime ?? '';
  set sleepTime(String? val) => _sleepTime = val;

  bool hasSleepTime() => _sleepTime != null;

  // "wake_time" field.
  String? _wakeTime;
  String get wakeTime => _wakeTime ?? '';
  set wakeTime(String? val) => _wakeTime = val;

  bool hasWakeTime() => _wakeTime != null;

  // "hours_slept" field.
  String? _hoursSlept;
  String get hoursSlept => _hoursSlept ?? '';
  set hoursSlept(String? val) => _hoursSlept = val;

  bool hasHoursSlept() => _hoursSlept != null;

  // "disturbed" field.
  String? _disturbed;
  String get disturbed => _disturbed ?? '';
  set disturbed(String? val) => _disturbed = val;

  bool hasDisturbed() => _disturbed != null;

  static SleepHistoryEntryStruct fromMap(Map<String, dynamic> data) =>
      SleepHistoryEntryStruct(
        id: castToType<int>(data['id']),
        sleepTime: data['sleep_time'] as String?,
        wakeTime: data['wake_time'] as String?,
        hoursSlept: data['hours_slept'] as String?,
        disturbed: data['disturbed'] as String?,
      );

  static SleepHistoryEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? SleepHistoryEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'sleep_time': _sleepTime,
        'wake_time': _wakeTime,
        'hours_slept': _hoursSlept,
        'disturbed': _disturbed,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'sleep_time': serializeParam(
          _sleepTime,
          ParamType.String,
        ),
        'wake_time': serializeParam(
          _wakeTime,
          ParamType.String,
        ),
        'hours_slept': serializeParam(
          _hoursSlept,
          ParamType.String,
        ),
        'disturbed': serializeParam(
          _disturbed,
          ParamType.String,
        ),
      }.withoutNulls;

  static SleepHistoryEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      SleepHistoryEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        sleepTime: deserializeParam(
          data['sleep_time'],
          ParamType.String,
          false,
        ),
        wakeTime: deserializeParam(
          data['wake_time'],
          ParamType.String,
          false,
        ),
        hoursSlept: deserializeParam(
          data['hours_slept'],
          ParamType.String,
          false,
        ),
        disturbed: deserializeParam(
          data['disturbed'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'SleepHistoryEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is SleepHistoryEntryStruct &&
        id == other.id &&
        sleepTime == other.sleepTime &&
        wakeTime == other.wakeTime &&
        hoursSlept == other.hoursSlept &&
        disturbed == other.disturbed;
  }

  @override
  int get hashCode => const ListEquality()
      .hash([id, sleepTime, wakeTime, hoursSlept, disturbed]);
}

SleepHistoryEntryStruct createSleepHistoryEntryStruct({
  int? id,
  String? sleepTime,
  String? wakeTime,
  String? hoursSlept,
  String? disturbed,
}) =>
    SleepHistoryEntryStruct(
      id: id,
      sleepTime: sleepTime,
      wakeTime: wakeTime,
      hoursSlept: hoursSlept,
      disturbed: disturbed,
    );
