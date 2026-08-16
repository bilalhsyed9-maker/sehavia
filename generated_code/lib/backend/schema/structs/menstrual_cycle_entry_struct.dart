// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct MenstrualCycleEntry
class MenstrualCycleEntryStruct extends BaseStruct {
  MenstrualCycleEntryStruct({
    /// MenstrualCycleEntry.id
    int? id,

    /// MenstrualCycleEntry.period_start_date
    String? periodStartDate,

    /// MenstrualCycleEntry.period_end_date
    String? periodEndDate,

    /// MenstrualCycleEntry.flow_pads_per_day
    String? flowPadsPerDay,

    /// MenstrualCycleEntry.first_menses_date
    String? firstMensesDate,
  })  : _id = id,
        _periodStartDate = periodStartDate,
        _periodEndDate = periodEndDate,
        _flowPadsPerDay = flowPadsPerDay,
        _firstMensesDate = firstMensesDate;

  // "id" field.
  int? _id;
  int get id => _id ?? 0;
  set id(int? val) => _id = val;

  void incrementId(int amount) => id = id + amount;

  bool hasId() => _id != null;

  // "period_start_date" field.
  String? _periodStartDate;
  String get periodStartDate => _periodStartDate ?? '';
  set periodStartDate(String? val) => _periodStartDate = val;

  bool hasPeriodStartDate() => _periodStartDate != null;

  // "period_end_date" field.
  String? _periodEndDate;
  String get periodEndDate => _periodEndDate ?? '';
  set periodEndDate(String? val) => _periodEndDate = val;

  bool hasPeriodEndDate() => _periodEndDate != null;

  // "flow_pads_per_day" field.
  String? _flowPadsPerDay;
  String get flowPadsPerDay => _flowPadsPerDay ?? '';
  set flowPadsPerDay(String? val) => _flowPadsPerDay = val;

  bool hasFlowPadsPerDay() => _flowPadsPerDay != null;

  // "first_menses_date" field.
  String? _firstMensesDate;
  String get firstMensesDate => _firstMensesDate ?? '';
  set firstMensesDate(String? val) => _firstMensesDate = val;

  bool hasFirstMensesDate() => _firstMensesDate != null;

  static MenstrualCycleEntryStruct fromMap(Map<String, dynamic> data) =>
      MenstrualCycleEntryStruct(
        id: castToType<int>(data['id']),
        periodStartDate: data['period_start_date'] as String?,
        periodEndDate: data['period_end_date'] as String?,
        flowPadsPerDay: data['flow_pads_per_day'] as String?,
        firstMensesDate: data['first_menses_date'] as String?,
      );

  static MenstrualCycleEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? MenstrualCycleEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'period_start_date': _periodStartDate,
        'period_end_date': _periodEndDate,
        'flow_pads_per_day': _flowPadsPerDay,
        'first_menses_date': _firstMensesDate,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.int,
        ),
        'period_start_date': serializeParam(
          _periodStartDate,
          ParamType.String,
        ),
        'period_end_date': serializeParam(
          _periodEndDate,
          ParamType.String,
        ),
        'flow_pads_per_day': serializeParam(
          _flowPadsPerDay,
          ParamType.String,
        ),
        'first_menses_date': serializeParam(
          _firstMensesDate,
          ParamType.String,
        ),
      }.withoutNulls;

  static MenstrualCycleEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      MenstrualCycleEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.int,
          false,
        ),
        periodStartDate: deserializeParam(
          data['period_start_date'],
          ParamType.String,
          false,
        ),
        periodEndDate: deserializeParam(
          data['period_end_date'],
          ParamType.String,
          false,
        ),
        flowPadsPerDay: deserializeParam(
          data['flow_pads_per_day'],
          ParamType.String,
          false,
        ),
        firstMensesDate: deserializeParam(
          data['first_menses_date'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'MenstrualCycleEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is MenstrualCycleEntryStruct &&
        id == other.id &&
        periodStartDate == other.periodStartDate &&
        periodEndDate == other.periodEndDate &&
        flowPadsPerDay == other.flowPadsPerDay &&
        firstMensesDate == other.firstMensesDate;
  }

  @override
  int get hashCode => const ListEquality().hash(
      [id, periodStartDate, periodEndDate, flowPadsPerDay, firstMensesDate]);
}

MenstrualCycleEntryStruct createMenstrualCycleEntryStruct({
  int? id,
  String? periodStartDate,
  String? periodEndDate,
  String? flowPadsPerDay,
  String? firstMensesDate,
}) =>
    MenstrualCycleEntryStruct(
      id: id,
      periodStartDate: periodStartDate,
      periodEndDate: periodEndDate,
      flowPadsPerDay: flowPadsPerDay,
      firstMensesDate: firstMensesDate,
    );
