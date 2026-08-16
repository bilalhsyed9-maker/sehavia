// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct ConsentEntry
class ConsentEntryStruct extends BaseStruct {
  ConsentEntryStruct({
    /// ConsentEntry.id
    String? id,

    /// ConsentEntry.consent_type
    String? consentType,

    /// ConsentEntry.status_label
    String? statusLabel,

    /// ConsentEntry.agreed_at
    String? agreedAt,
  })  : _id = id,
        _consentType = consentType,
        _statusLabel = statusLabel,
        _agreedAt = agreedAt;

  // "id" field.
  String? _id;
  String get id => _id ?? '';
  set id(String? val) => _id = val;

  bool hasId() => _id != null;

  // "consent_type" field.
  String? _consentType;
  String get consentType => _consentType ?? '';
  set consentType(String? val) => _consentType = val;

  bool hasConsentType() => _consentType != null;

  // "status_label" field.
  String? _statusLabel;
  String get statusLabel => _statusLabel ?? '';
  set statusLabel(String? val) => _statusLabel = val;

  bool hasStatusLabel() => _statusLabel != null;

  // "agreed_at" field.
  String? _agreedAt;
  String get agreedAt => _agreedAt ?? '';
  set agreedAt(String? val) => _agreedAt = val;

  bool hasAgreedAt() => _agreedAt != null;

  static ConsentEntryStruct fromMap(Map<String, dynamic> data) =>
      ConsentEntryStruct(
        id: data['id'] as String?,
        consentType: data['consent_type'] as String?,
        statusLabel: data['status_label'] as String?,
        agreedAt: data['agreed_at'] as String?,
      );

  static ConsentEntryStruct? maybeFromMap(dynamic data) => data is Map
      ? ConsentEntryStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'consent_type': _consentType,
        'status_label': _statusLabel,
        'agreed_at': _agreedAt,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'id': serializeParam(
          _id,
          ParamType.String,
        ),
        'consent_type': serializeParam(
          _consentType,
          ParamType.String,
        ),
        'status_label': serializeParam(
          _statusLabel,
          ParamType.String,
        ),
        'agreed_at': serializeParam(
          _agreedAt,
          ParamType.String,
        ),
      }.withoutNulls;

  static ConsentEntryStruct fromSerializableMap(Map<String, dynamic> data) =>
      ConsentEntryStruct(
        id: deserializeParam(
          data['id'],
          ParamType.String,
          false,
        ),
        consentType: deserializeParam(
          data['consent_type'],
          ParamType.String,
          false,
        ),
        statusLabel: deserializeParam(
          data['status_label'],
          ParamType.String,
          false,
        ),
        agreedAt: deserializeParam(
          data['agreed_at'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'ConsentEntryStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is ConsentEntryStruct &&
        id == other.id &&
        consentType == other.consentType &&
        statusLabel == other.statusLabel &&
        agreedAt == other.agreedAt;
  }

  @override
  int get hashCode =>
      const ListEquality().hash([id, consentType, statusLabel, agreedAt]);
}

ConsentEntryStruct createConsentEntryStruct({
  String? id,
  String? consentType,
  String? statusLabel,
  String? agreedAt,
}) =>
    ConsentEntryStruct(
      id: id,
      consentType: consentType,
      statusLabel: statusLabel,
      agreedAt: agreedAt,
    );
