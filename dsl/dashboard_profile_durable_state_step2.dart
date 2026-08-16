library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';
import 'package:sehavia/flutterflow_project.dart' as ff;

Future<void> main(List<String> args) async {
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      dashboardProfileDurableStateStep2,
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
Step 2 of the Dashboard profile durable-state fix: reconstructs Dashboard's
ON_INIT_STATE chain verbatim (from buildOneSignalDashboardWiring) plus 3 new
SetState calls that capture name/age/gender from patientSummaryCall into
plain display state fields, then rebinds the 3 "Your Profile" Text widgets
to those fields (mirroring dbBmiDisplayText's already-proven-safe pattern --
binding a Text widget directly to a struct-field-access expression is a
known silent-no-op in this SDK build). Requires
dsl/dashboard_profile_durable_state.dart (step 1) to have already pushed and
the typed SDK to have regenerated with patientNameDisplay/patientAgeDisplay/
patientGenderDisplay available on ff.Pages.dashboard.state.

Usage:
  dart run dsl/dashboard_profile_durable_state_step2.dart [options]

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

void dashboardProfileDurableStateStep2(App app) {
  final getBpHistoryEdge = Endpoint.post(
    'GetBpHistoryEdge',
    '/get-bp-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.bpReading),
  );
  final getSugarHistoryEdge = Endpoint.post(
    'GetSugarHistoryEdge',
    '/get-sugar-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.sugarReading),
  );
  final getPatientSummaryEdge = Endpoint.post(
    'GetPatientSummaryEdge',
    '/get-patient-summary',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.patientSummary,
  );
  final getMedicationsEdge = Endpoint.post(
    'GetMedicationsEdge',
    '/get-medications',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.medicationEntry),
  );
  getBpHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getSugarHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getPatientSummaryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getMedicationsEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  final formatBmi = CustomFunctionHandle(
    name: 'formatBmi',
    args: {'bmiValue': double_},
    returnType: string,
  );

  app.editPage(ff.Pages.dashboard, (page) {
    // Reconstructed verbatim from the currently-pushed source
    // (buildOneSignalDashboardWiring) before adding the 3 new SetState
    // calls -- page.ensureActions(page.root, ON_INIT_STATE, ...) REPLACES
    // the entire trigger's action list rather than appending, a limitation
    // this project has hit and documented repeatedly.
    page.ensureActions(
      page.root,
      triggerType: FFActionTriggerType.ON_INIT_STATE,
      actions: [
        ApiCall(
          getBpHistoryEdge,
          outputAs: 'bpHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState(ff.Pages.dashboard.state.bpHistory, res)],
          onFailure: [Snackbar('Could not load blood pressure history')],
        ),
        ApiCall(
          getSugarHistoryEdge,
          outputAs: 'sugarHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState(ff.Pages.dashboard.state.sugarHistory, res)],
          onFailure: [Snackbar('Could not load blood sugar history')],
        ),
        ApiCall(
          getPatientSummaryEdge,
          outputAs: 'patientSummaryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [
            SetState(
              ff.Pages.dashboard.state.dbBmiDisplayText,
              CustomFunction(formatBmi, args: {'bmiValue': res['bmi']}),
            ),
            SetState(ff.Pages.dashboard.state.patientNameDisplay, res['name']),
            SetState(ff.Pages.dashboard.state.patientAgeDisplay, res['age']),
            SetState(ff.Pages.dashboard.state.patientGenderDisplay, res['gender']),
          ],
          onFailure: [Snackbar('Could not load profile summary')],
        ),
        ApiCall(
          getMedicationsEdge,
          outputAs: 'medicationsCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('medications', res)],
          onFailure: [Snackbar('Could not load medications')],
        ),
        CallCustomAction.named('RegisterOneSignalUser'),
      ],
    );

    final widgets = ff.Pages.dashboard.widgets;
    page.bindText(
      widgets.byKey('Text_vbhjpaw0').single,
      State(ff.Pages.dashboard.state.patientNameDisplay),
    );
    page.bindText(
      widgets.byKey('Text_aa41qzzo').single,
      State(ff.Pages.dashboard.state.patientAgeDisplay),
    );
    page.bindText(
      widgets.byKey('Text_dy0cgxk3').single,
      State(ff.Pages.dashboard.state.patientGenderDisplay),
    );
  });
}
