library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';
import 'package:sehavia/flutterflow_project.dart' as ff;

Future<void> main(List<String> args) async {
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      addMedicationScheduleAndReportAi,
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
Add an optional reminder-time picker directly to Add Medication (instead of
requiring a separate Edit -> Manage Schedule trip), and register the new
add-medication edge function (source of truth only -- pushing this does NOT
deploy the function code to Supabase; deploy separately via the Dashboard or
mcp__supabase__deploy_edge_function).

Usage:
  dart run dsl/add_medication_schedule_and_report_ai.dart [options]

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

// Companion to the add-medication.ts / add-report.ts source files deployed
// separately to Supabase (DSL push never deploys edge function code — same
// documented limitation as every other edge function in this project).
//
// AddMedication previously only wrote to `medications`; setting a reminder
// time required a second trip (Edit Medication -> "Manage Schedule & Log").
// The new `add-medication` edge function does the medications insert AND an
// optional medication_schedule insert in one call, mirroring the existing
// add-medication-schedule endpoint's shape (same variables/response type).
void addMedicationScheduleAndReportAi(App app) {
  final addMedicationEdge = Endpoint.post(
    'AddMedicationEdge',
    '/add-medication',
    variables: {
      'token': string,
      'nameEntered': string,
      'dosage': string,
      'frequency': string,
      'status': string,
      'scheduledTime': string,
    },
    body: const {
      'token': '<token>',
      'nameEntered': '<nameEntered>',
      'dosage': '<dosage>',
      'frequency': '<frequency>',
      'status': '<status>',
      'scheduledTime': '<scheduledTime>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );
  // Genuinely new endpoint -- attachToGroup only does client-side reference
  // resolution and assumes the endpoint already exists server-side (safe
  // for endpoints created by an earlier push). A brand-new one needs the
  // full app.apiGroup(...) ensure-create call instead, reproducing the
  // group's exact existing baseUrl/headers (read via `flutterflow ai
  // inspect ... --api-group SupabaseEdgeFunctionsRest` equivalent — copied
  // from the group's most recent declaration in this file) so the
  // equality check no-ops for the other endpoints and only the new one is
  // added.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [addMedicationEdge],
  );

  app.editPage(ff.Pages.addMedication, (page) {
    final saveButton = ff.Pages.addMedication.widgets
        .byKey('Button_de4mabw0')
        .single;

    page.ensureInsertedBefore(
      saveButton,
      Dropdown(
        name: 'medScheduleTimeField',
        label: 'Reminder time (optional)',
        hint: 'No reminder',
        options: const [
          'No reminder',
          '06:00',
          '08:00',
          '12:00',
          '14:00',
          '18:00',
          '20:00',
          '22:00',
        ],
      ),
    );

    page.ensureActions(
      saveButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        ApiCall(
          addMedicationEdge,
          outputAs: 'newMedicationCall',
          params: {
            'token': const AuthUser(AuthUserField.jwtToken),
            'nameEntered': WidgetState('medNameField', WidgetStateProperty.text),
            'dosage': WidgetState('medDosageField', WidgetStateProperty.text),
            'frequency': WidgetState(
              'medFrequencyField',
              WidgetStateProperty.value,
            ),
            'status': WidgetState('medStatusField', WidgetStateProperty.value),
            'scheduledTime': WidgetState(
              'medScheduleTimeField',
              WidgetStateProperty.value,
            ),
          },
          onSuccess: (res) => [
            Snackbar('Medication saved'),
            // Navigate (not context.pop()) so Dashboard's ON_INIT_STATE
            // reruns and the new medication shows up immediately — same
            // trade-off already accepted throughout this app.
            Navigate(ff.Pages.dashboard),
          ],
          onFailure: [Snackbar('Could not save medication')],
        ),
      ],
    );
  });
}
