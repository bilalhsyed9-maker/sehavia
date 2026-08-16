import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/auth/supabase_auth/auth_util.dart';

/// Classifies a BP reading into an AHA-style alert tier
/// (normal/elevated/high/crisis) from systolic/diastolic text input.
String? calculateBpAlertTier(
  String? systolicText,
  String? diastolicText,
) {
  final systolic = int.tryParse((systolicText ?? '').trim());
  final diastolic = int.tryParse((diastolicText ?? '').trim());
  if (systolic == null || diastolic == null) return 'unknown';
  if (systolic >= 180 || diastolic >= 120) return 'crisis';
  if (systolic >= 130 || diastolic >= 80) return 'high';
  if (systolic >= 120) return 'elevated';
  return 'normal';
}
