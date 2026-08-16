// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct MedicationEntry
class MedicationEntryStruct extends BaseStruct {
  MedicationEntryStruct({
    /// MedicationEntry.id
    String? id,

    /// MedicationEntry.name_entered
    String? nameEntered,

    /// MedicationEntry.dosage
    String? dosage,

    /// MedicationEntry.frequency
    String? frequency,

    /// MedicationEntry.status
    String? status,

    /// 'Overdue' if a scheduled dose for today hasn't been logged yet, else
    /// empty.
    String? dueStatus,
  })  : _id = id,
        _nameEntered = nameEntered,
        _dosage = dosage,
        _frequency = frequency,
        _status = status,
        _dueStatus = dueStatus;

  // "id" field.
  String? _id;
  String get id => _id ?? '';
  set id(String? val) => _id = val;

  bool hasId() => _id != null;

  // "name_entered" field.
  String? _nameEntered;
  String get nameEntered => _nameEntered ?? '';
  set nameEntered(String? val) => _nameEntered = val;

  bool hasNameEntered() => _nameEntered != null;

  // "dosage" field.
  String? _dosage;
  String get dosage => _dosage ?? '';
  set dosage(String? val) => _dosage = val;

  bool hasDosage() => _dosage != null;

  // "frequency" field.
  String? _frequency;
  String get frequency => _frequency ?? '';
  set frequency(String? val) => _frequency = val;

  bool hasFrequency() => _frequency != null;

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  set status(String? val) => _status = val;

  bool hasStatus() => _status != null;

  // "due_status" field.
  String? _dueStatus;
  String get dueStatus => _dueStatus ?? '';
  set dueStatus(String? val) => _dueStatus = val;

  bool hasDueStatus() => _dueStatus != null;

  static MedicationEntryStruct fromMap(Map<String, dynamic> data) =>
      MedicationEntryStruct(
        id: data['id'] as String?,
        nameEntered: data['name_entered'] as String?,
        dosage: data['dosage'] as String?,
        frequency: data['frequency'] as String?,
        status: data['status'] as String?,
        dueStatus: data['due_status'] as String?,
      );

  static MedicationEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? MedicationEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'name_entered': _nameEntered,
        'dosage': _dosage,
        'frequency': _frequency,
        'status': _status,
        'due_status': _dueStatus,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.String,
        ),
        'name_entered': serializeParam(
          _nameEntered,
          ParamType.String,
        ),
        'dosage': serializeParam(
          _dosage,
          ParamType.String,
        ),
        'frequency': serializeParam(
          _frequency,
          ParamType.String,
        ),
        'status': serializeParam(
          _status,
          ParamType.String,
        ),
        'due_status': serializeParam(
          _dueStatus,
          ParamType.String,
        ),
      }.withoutNulls;

  static MedicationEntryStruct fromSerializableMap(Map<String, dynamic> data) =>
      MedicationEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.String,
          false,
        ),
        nameEntered: deserializeParam(
          data['name_entered'],
          ParamType.String,
          false,
        ),
        dosage: deserializeParam(
          data['dosage'],
          ParamType.String,
          false,
        ),
        frequency: deserializeParam(
          data['frequency'],
          ParamType.String,
          false,
        ),
        status: deserializeParam(
          data['status'],
          ParamType.String,
          false,
        ),
        dueStatus: deserializeParam(
          data['due_status'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'MedicationEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is MedicationEntryStruct &&
        id == other.id &&
        nameEntered == other.nameEntered &&
        dosage == other.dosage &&
        frequency == other.frequency &&
        status == other.status &&
        dueStatus == other.dueStatus;
  }

  @override
  int get hashCode => const ListEquality()
      .hash([id, nameEntered, dosage, frequency, status, dueStatus]);
}

MedicationEntryStruct createMedicationEntryStruct({
  String? id,
  String? nameEntered,
  String? dosage,
  String? frequency,
  String? status,
  String? dueStatus,
}) =>
    MedicationEntryStruct(
      id: id,
      nameEntered: nameEntered,
      dosage: dosage,
      frequency: frequency,
      status: status,
      dueStatus: dueStatus,
    );
