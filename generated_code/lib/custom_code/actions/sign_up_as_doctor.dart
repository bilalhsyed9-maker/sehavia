// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'package:sehavia/backend/supabase/supabase.dart';

Future<void> signUpAsDoctor(String email, String password) async {
  await SupaFlow.client.auth.signUp(
    email: email,
    password: password,
    data: {'role': 'doctor'},
  );
}
