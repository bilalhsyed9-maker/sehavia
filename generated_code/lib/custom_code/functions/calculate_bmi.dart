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

/// Computes BMI from weight (kg) and height (cm) form text input.
///
/// Returns 0 if either input is missing/invalid.
double? calculateBmi(
  String? weightText,
  String? heightText,
) {
  final weight = double.tryParse((weightText ?? '').trim());
  final heightCm = double.tryParse((heightText ?? '').trim());
  if (weight == null || heightCm == null || heightCm <= 0) return 0.0;
  final heightM = heightCm / 100;
  final bmi = weight / (heightM * heightM);
  return double.parse(bmi.toStringAsFixed(1));
}
