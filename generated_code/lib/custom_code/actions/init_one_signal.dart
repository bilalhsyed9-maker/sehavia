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

Future<void> initOneSignal() async {
  // HOTFIX: onesignal_flutter has no Flutter Web implementation (confirmed
  // via pub.dev — iOS/Android only). Calling OneSignal.initialize(...) here
  // crashed the entire app on web (this runs before runApp() in main.dart),
  // producing a blank/white screen on both mobile and desktop. No-op until
  // replaced with a genuine web-compatible implementation (OneSignal's
  // actual JavaScript Web SDK, not this mobile-only Flutter package).
}
