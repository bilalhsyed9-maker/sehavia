// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct LinkedPatientEntry
class LinkedPatientEntryStruct extends BaseStruct {
  LinkedPatientEntryStruct({
    /// LinkedPatientEntry.patient_id
    String? patientId,

    /// LinkedPatientEntry.name
    String? name,

    /// LinkedPatientEntry.age
    String? age,

    /// LinkedPatientEntry.gender
    String? gender,

    /// LinkedPatientEntry.cnic
    String? cnic,
  })  : _patientId = patientId,
        _name = name,
        _age = age,
        _gender = gender,
        _cnic = cnic;

  // "patient_id" field.
  String? _patientId;
  String get patientId => _patientId ?? '';
  set patientId(String? val) => _patientId = val;

  bool hasPatientId() => _patientId != null;

  // "name" field.
  String? _name;
  String get name => _name ?? '';
  set name(String? val) => _name = val;

  bool hasName() => _name != null;

  // "age" field.
  String? _age;
  String get age => _age ?? '';
  set age(String? val) => _age = val;

  bool hasAge() => _age != null;

  // "gender" field.
  String? _gender;
  String get gender => _gender ?? '';
  set gender(String? val) => _gender = val;

  bool hasGender() => _gender != null;

  // "cnic" field.
  String? _cnic;
  String get cnic => _cnic ?? '';
  set cnic(String? val) => _cnic = val;

  bool hasCnic() => _cnic != null;

  static LinkedPatientEntryStruct fromMap(Map<String, dynamic> data) =>
      LinkedPatientEntryStruct(
        patientId: data['patient_id'] as String?,
        name: data['name'] as String?,
        age: data['age'] as String?,
        gender: data['gender'] as String?,
        cnic: data['cnic'] as String?,
      );

  static LinkedPatientEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? LinkedPatientEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'patient_id': _patientId,
        'name': _name,
        'age': _age,
        'gender': _gender,
        'cnic': _cnic,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'patient_id': serializeParam(
          _patientId,
          ParamType.String,
        ),
        'name': serializeParam(
          _name,
          ParamType.String,
        ),
        'age': serializeParam(
          _age,
          ParamType.String,
        ),
        'gender': serializeParam(
          _gender,
          ParamType.String,
        ),
        'cnic': serializeParam(
          _cnic,
          ParamType.String,
        ),
      }.withoutNulls;

  static LinkedPatientEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      LinkedPatientEntryStruct(
        patientId: deserializeParam(
          data['patient_id'],
          ParamType.String,
          false,
        ),
        name: deserializeParam(
          data['name'],
          ParamType.String,
          false,
        ),
        age: deserializeParam(
          data['age'],
          ParamType.String,
          false,
        ),
        gender: deserializeParam(
          data['gender'],
          ParamType.String,
          false,
        ),
        cnic: deserializeParam(
          data['cnic'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'LinkedPatientEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is LinkedPatientEntryStruct &&
        patientId == other.patientId &&
        name == other.name &&
        age == other.age &&
        gender == other.gender &&
        cnic == other.cnic;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([patientId, name, age, gender, cnic]);
}

LinkedPatientEntryStruct createLinkedPatientEntryStruct({
  String? patientId,
  String? name,
  String? age,
  String? gender,
  String? cnic,
}) =>
    LinkedPatientEntryStruct(
      patientId: patientId,
      name: name,
      age: age,
      gender: gender,
      cnic: cnic,
    );
