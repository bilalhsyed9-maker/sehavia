library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';
import 'package:sehavia/flutterflow_project.dart' as ff;

Future<void> main(List<String> args) async {
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      fixAddMedicationButtonWiring,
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
Fixes a real bug from the previous AddMedication push: combining
page.ensureInsertedBefore(saveButton, newDropdown) with
page.ensureActions(saveButton, ...) in the SAME push caused the new
ApiCall(AddMedicationEdge) to land on the newly-inserted
medScheduleTimeField Dropdown instead of saveMedicationButton -- confirmed
via a fresh `flutterflow ai inspect --page AddMedication --tree`:
saveMedicationButton still had its old plain `medications` insert (no
schedule logic at all), and medScheduleTimeField had the misattached
ApiCall on its ON_TAP (which Dropdowns never fire in practice -- zero
add-medication invocations ever appeared in the edge function logs,
confirming the reminder-time picker has been silently non-functional).

This script re-targets saveButton IN ISOLATION (no accompanying insert
operation in the same push, avoiding the same selector-staleness issue)
and clears the errant action off medScheduleTimeField.

Usage:
  dart run dsl/fix_add_medication_button_wiring.dart [options]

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

void fixAddMedicationButtonWiring(App app) {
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
  addMedicationEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPage(ff.Pages.addMedication, (page) {
    final widgets = ff.Pages.addMedication.widgets;

    // Clear the errant action off the Dropdown first.
    page.mutateNode(
      widgets.byKey('DropDown_otaruc8l').single,
      (node) => node.triggerActions.clear(),
    );

    page.ensureActions(
      widgets.byKey('Button_de4mabw0').single,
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
            Navigate(ff.Pages.dashboard),
          ],
          onFailure: [Snackbar('Could not save medication')],
        ),
      ],
    );
  });
}
