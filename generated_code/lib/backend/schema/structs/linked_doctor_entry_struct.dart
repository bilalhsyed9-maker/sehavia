// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct LinkedDoctorEntry
class LinkedDoctorEntryStruct extends BaseStruct {
  LinkedDoctorEntryStruct({
    /// LinkedDoctorEntry.link_id
    String? linkId,

    /// LinkedDoctorEntry.name
    String? name,

    /// LinkedDoctorEntry.specialty
    String? specialty,

    /// LinkedDoctorEntry.pmdc_number
    String? pmdcNumber,
  })  : _linkId = linkId,
        _name = name,
        _specialty = specialty,
        _pmdcNumber = pmdcNumber;

  // "link_id" field.
  String? _linkId;
  String get linkId => _linkId ?? '';
  set linkId(String? val) => _linkId = val;

  bool hasLinkId() => _linkId != null;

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

  static LinkedDoctorEntryStruct fromMap(Map<String, dynamic> data) =>
      LinkedDoctorEntryStruct(
        linkId: data['link_id'] as String?,
        name: data['name'] as String?,
        specialty: data['specialty'] as String?,
        pmdcNumber: data['pmdc_number'] as String?,
      );

  static LinkedDoctorEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? LinkedDoctorEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'link_id': _linkId,
        'name': _name,
        'specialty': _specialty,
        'pmdc_number': _pmdcNumber,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'link_id': serializeParam(
          _linkId,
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

  static LinkedDoctorEntryStruct fromSerializableMap(
          Map<String, dynamic> data) =>
      LinkedDoctorEntryStruct(
        linkId: deserializeParam(
          data['link_id'],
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
  String toString() => 'LinkedDoctorEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is LinkedDoctorEntryStruct &&
        linkId == other.linkId &&
        name == other.name &&
        specialty == other.specialty &&
        pmdcNumber == other.pmdcNumber;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([linkId, name, specialty, pmdcNumber]);
}

LinkedDoctorEntryStruct createLinkedDoctorEntryStruct({
  String? linkId,
  String? name,
  String? specialty,
  String? pmdcNumber,
}) =>
    LinkedDoctorEntryStruct(
      linkId: linkId,
      name: name,
      specialty: specialty,
      pmdcNumber: pmdcNumber,
    );
