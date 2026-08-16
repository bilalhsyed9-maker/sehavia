// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct DoctorEntry
class DoctorEntryStruct extends BaseStruct {
  DoctorEntryStruct({
    /// DoctorEntry.id
    String? id,

    /// DoctorEntry.name
    String? name,

    /// DoctorEntry.specialty
    String? specialty,

    /// DoctorEntry.pmdc_number
    String? pmdcNumber,
  })  : _id = id,
        _name = name,
        _specialty = specialty,
        _pmdcNumber = pmdcNumber;

  // "id" field.
  String? _id;
  String get id => _id ?? '';
  set id(String? val) => _id = val;

  bool hasId() => _id != null;

  // "name" field.
  String? _name;
  String get name => _name ?? '';
  set name(String? val) => _name = val;

  bool hasName() => _name != null;

  // "specialty" field.
  String? _specialty;
  String get specialty => _specialty ?? '';
  set specialty(String? val) => _specialty = val;

  bool hasSpecialty() => _specialty != null;

  // "pmdc_number" field.
  String? _pmdcNumber;
  String get pmdcNumber => _pmdcNumber ?? '';
  set pmdcNumber(String? val) => _pmdcNumber = val;

  bool hasPmdcNumber() => _pmdcNumber != null;

  static DoctorEntryStruct fromMap(Map<String, dynamic> data) =>
      DoctorEntryStruct(
        id: data['id'] as String?,
        name: data['name'] as String?,
        specialty: data['specialty'] as String?,
        pmdcNumber: data['pmdc_number'] as String?,
      );

  static DoctorEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? DoctorEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'name': _name,
        'specialty': _specialty,
        'pmdc_number': _pmdcNumber,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.String,
        ),
        'name': serializeParam(
          _name,
          ParamType.String,
        ),
        'specialty': serializeParam(
          _specialty,
          ParamType.String,
        ),
        'pmdc_number': serializeParam(
          _pmdcNumber,
          ParamType.String,
        ),
      }.withoutNulls;

  static DoctorEntryStruct fromSerializableMap(Map<String, dynamic> data) =>
      DoctorEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.String,
          false,
        ),
        name: deserializeParam(
          data['name'],
          ParamType.String,
          false,
        ),
        specialty: deserializeParam(
          data['specialty'],
          ParamType.String,
          false,
        ),
        pmdcNumber: deserializeParam(
          data['pmdc_number'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'DoctorEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is DoctorEntryStruct &&
        id == other.id &&
        name == other.name &&
        specialty == other.specialty &&
        pmdcNumber == other.pmdcNumber;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([id, name, specialty, pmdcNumber]);
}

DoctorEntryStruct createDoctorEntryStruct({
  String? id,
  String? name,
  String? specialty,
  String? pmdcNumber,
}) =>
    DoctorEntryStruct(
      id: id,
      name: name,
      specialty: specialty,
      pmdcNumber: pmdcNumber,
    );
