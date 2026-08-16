// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// DSL struct SignedUrlResult
class SignedUrlResultStruct extends BaseStruct {
  SignedUrlResultStruct({
    /// SignedUrlResult.url
    String? url,
  }) : _url = url;

  // "url" field.
  String? _url;
  String get url => _url ?? '';
  set url(String? val) => _url = val;

  bool hasUrl() => _url != null;

  static SignedUrlResultStruct fromMap(Map<String, dynamic> data) =>
      SignedUrlResultStruct(
        url: data['url'] as String?,
      );

  static SignedUrlResultStruct? maybeFromMap(dynamic data) => data is Map
      ? SignedUrlResultStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'url': _url,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'url': serializeParam(
          _url,
          ParamType.String,
        ),
      }.withoutNulls;

  static SignedUrlResultStruct fromSerializableMap(Map<String, dynamic> data) =>
      SignedUrlResultStruct(
        url: deserializeParam(
          data['url'],
          ParamType.String,
          false,
        ),
      );

  @override
  String toString() => 'SignedUrlResultStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is SignedUrlResultStruct && url == other.url;
  }

  @override
  int get hashCode => const ListEquality().hash([url]);
}

SignedUrlResultStruct createSignedUrlResultStruct({
  String? url,
}) =>
    SignedUrlResultStruct(
      url: url,
    );
