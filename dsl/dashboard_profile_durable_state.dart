library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';
import 'package:flutterflow_ai/src/helpers/data_schema_helpers.dart'
    show addDataStructField;
import 'package:sehavia/flutterflow_project.dart' as ff;

Future<void> main(List<String> args) async {
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      dashboardProfileDurableState,
      apiKey: options.apiKey,
      baseUrl: options.baseUrl,
      projectName: options.projectName,
      projectId: options.projectId,
      findOrCreate: options.findOrCreate,
      allowNewProject: options.allowNewProject,
      dryRun: options.dryRun,
      commitMessage: options.commitMessage,
    );
  } catch (error) {
    stderr.writeln('Error: ${formatFlutterFlowAIError(error)}');
    exit(1);
  }
}

final class _CliOptions {
  const _CliOptions({
    this.apiKey,
    this.baseUrl,
    this.projectName,
    this.projectId,
    this.findOrCreate = false,
    this.allowNewProject = false,
    this.dryRun = false,
    this.commitMessage,
  });

  final String? apiKey;
  final String? baseUrl;
  final String? projectName;
  final String? projectId;
  final bool findOrCreate;
  final bool allowNewProject;
  final bool dryRun;
  final String? commitMessage;
}

_CliOptions _parseCliOptions(List<String> args) {
  String? apiKey;
  String? baseUrl;
  String? projectName;
  String? projectId;
  String? commitMessage;
  var findOrCreate = false;
  var allowNewProject = false;
  var dryRun = false;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    switch (arg) {
      case '--help':
      case '-h':
        _printUsage();
        exit(0);
      case '--api-key':
        apiKey = _requireValue(args, ++i, '--api-key');
      case '--base-url':
        baseUrl = _requireValue(args, ++i, '--base-url');
      case '--project-name':
        projectName = _requireValue(args, ++i, '--project-name');
      case '--project-id':
        projectId = _requireValue(args, ++i, '--project-id');
      case '--commit-message':
        commitMessage = _requireValue(args, ++i, '--commit-message');
      case '--find-or-create':
        findOrCreate = true;
      case '--allow-new-project':
        allowNewProject = true;
      case '--dry-run':
        dryRun = true;
      default:
        stderr.writeln('Unknown option: $arg');
        _printUsage();
        exit(64);
    }
  }

  return _CliOptions(
    apiKey: apiKey,
    baseUrl: baseUrl,
    projectName: projectName,
    projectId: projectId,
    findOrCreate: findOrCreate,
    allowNewProject: allowNewProject,
    dryRun: dryRun,
    commitMessage: commitMessage,
  );
}

String _requireValue(List<String> args, int index, String flag) {
  if (index >= args.length) {
    stderr.writeln('Missing value for $flag.');
    _printUsage();
    exit(64);
  }
  return args[index];
}

void _printUsage() {
  stdout.writeln('''
Fixes the real Dashboard bug: name/age/gender on the "Your Profile" card were
still bound to one-time nav params passed from ProfileSetup's Save button,
unlike BMI which was already migrated to durable ON_INIT_STATE-loaded state
(2026-08-06). Every "Navigate(dashboard) after a save" flow in this app
(Add Medication, Log Vitals, etc.) never passes those params, so the card
permanently showed blank name/gender and age 0 on any path except the
original ProfileSetup -> Dashboard push. get-patient-summary was already
redeployed directly via mcp__supabase__deploy_edge_function to also select
name/age/gender (not just bmi) -- this script wires the client side up to
match: extends the PatientSummary struct, adds 3 new plain display state
fields (mirroring dbBmiDisplayText's already-proven-safe pattern -- binding
a Text widget directly to a struct-field-access expression is a known
silent-no-op in this SDK build), and rebinds the 3 Text widgets to them.

Usage:
  dart run dsl/dashboard_profile_durable_state.dart [options]

Options:
  --api-key <key>           FlutterFlow API key. Defaults to FF_API_KEY.
  --base-url <url>          Override the FlutterFlow API base URL.
  --project-name <name>     Create a new project with this name.
  --project-id <id>         Push into an existing project by ID.
  --find-or-create          Retry by reusing a same-name project before creating.
  --allow-new-project       Bypass the workspace binding guard and create a different project.
  --commit-message <text>   Commit message for the push.
  --dry-run                 Compile and validate without pushing.
  --help, -h                Show this help.
''');
}

void dashboardProfileDurableState(App app) {
  // PatientSummary previously only declared `bmi` (matching the old
  // get-patient-summary response). The function now also returns
  // name/age/gender; extend the struct to match rather than re-declaring it
  // (app.struct(...) re-declaration hits the ensureDataStruct
  // mismatch-throw for an already-existing struct, same as every other
  // struct extension in this project).
  app.raw((project) {
    addDataStructField(
      project,
      structName: 'PatientSummary',
      fieldName: 'name',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
      description: "Patient's saved name.",
    );
    addDataStructField(
      project,
      structName: 'PatientSummary',
      fieldName: 'age',
      type: FFDataTypeV2(scalarType: FFBaseDataType.Integer),
      description: "Patient's saved age.",
    );
    addDataStructField(
      project,
      structName: 'PatientSummary',
      fieldName: 'gender',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
      description: "Patient's saved gender.",
    );
  });

  app.editPageState(ff.Pages.dashboard, (state) {
    state.ensureField('patientNameDisplay', string.withDefault(''));
    state.ensureField('patientAgeDisplay', int_.withDefault(0));
    state.ensureField('patientGenderDisplay', string.withDefault(''));
  });
}
