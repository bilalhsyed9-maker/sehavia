// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct PatientSummary
class PatientSummaryStruct extends BaseStruct {
  PatientSummaryStruct({
    /// PatientSummary.bmi
    double? bmi,

    /// Patient's saved name.
    String? name,

    /// Patient's saved age.
    int? age,

    /// Patient's saved gender.
    String? gender,
  })  : _bmi = bmi,
        _name = name,
        _age = age,
        _gender = gender;

  // "bmi" field.
  double? _bmi;
  double get bmi => _bmi ?? 0.0;
  set bmi(double? val) => _bmi = val;

  void incrementBmi(double amount) => bmi = bmi + amount;

  bool hasBmi() => _bmi != null;

  // "name" field.
  String? _name;
  String get name => _name ?? '';
  set name(String? val) => _name = val;

  bool hasName() => _name != null;

  // "age" field.
  int? _age;
  int get age => _age ?? 0;
  set age(int? val) => _age = val;

  void incrementAge(int amount) => age = age + amount;

  bool hasAge() => _age != null;

  // "gender" field.
  String? _gender;
  String get gender => _gender ?? '';
  set gender(String? val) => _gender = val;

  bool hasGender() => _gender != null;

  static PatientSummaryStruct fromMap(Map<String, dynamic> data) =>
      PatientSummaryStruct(
        bmi: castToType<double>(data['bmi']),
        name: data['name'] as String?,
        age: castToType<int>(data['age']),
        gender: data['gender'] as String?,
      );

  static PatientSummaryStruct? maybeFromMap(dynamic data) => data is Map
      ? PatientSummaryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'bmi': _bmi,
        'name': _name,
        'age': _age,
        'gender': _gender,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'bmi': serializeParam(
          _bmi,
          ParamType.double,
        ),
        'name': serializeParam(
          _name,
          ParamType.String,
        ),
        'age': serializeParam(
          _age,
          ParamType.int,
        ),
        'gender': serializeParam(
          _gender,
          ParamType.String,
        ),
      }.withoutNulls;

  static PatientSummaryStruct fromSerializableMap(Map<String, dynamic> data) =>
      PatientSummaryStruct(
        bmi: deserializeParam(
          data['bmi'],
          ParamType.double,
          false,
        ),
        name: deserializeParam(
          data['name'],
          ParamType.String,
          false,
        ),
        age: deserializeParam(
          data['age'],
          ParamType.int,
          false,
        ),
        gender: deserializeParam(
          data['gender'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'PatientSummaryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is PatientSummaryStruct &&
        bmi == other.bmi &&
        name == other.name &&
        age == other.age &&
        gender == other.gender;
  }

  @override
  int get hashCode => const ListEquality().hash([bmi, name, age, gender]);
}

PatientSummaryStruct createPatientSummaryStruct({
  double? bmi,
  String? name,
  int? age,
  String? gender,
}) =>
    PatientSummaryStruct(
      bmi: bmi,
      name: name,
      age: age,
      gender: gender,
    );
