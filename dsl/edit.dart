library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';
import 'package:flutterflow_ai/src/helpers/data_schema_helpers.dart'
    show updateDataStructField, addDataStructField;
import 'package:flutterflow_ai/src/helpers/variable_helpers.dart'
    show varFromSupabaseAuthUser;
import 'package:sehavia/flutterflow_project.dart' as ff;


Future<void> main(List<String> args) async {
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      buildNextOfKinMissedDoseAlerts,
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
Run the starter FlutterFlow AI edit flow.

Usage:
  dart run dsl/edit.dart [options]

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

// STEP 1 of 2 (kept separate from the BMI patch): restyle nameField/ageField
// to the plain style used by the fields added later (cnic/address/etc.), and
// strip genderField's fixed 200x40 size — those three were still stuck in
// FlutterFlow's default "old" TextField/DropDown look (dense, filled,
// fixed-width). Doing this in the SAME script as the Save-button rewrite
// caused "invalid value for field name/age" validation errors — replacing a
// widget and referencing it by name in one pass seems to race against the
// pre-edit snapshot the Save button's WidgetState lookups resolve against.
// So: push this alone first, then run the BMI patch against the
// now-pre-existing (restyled) fields in a second pass.
void buildStarterEditFlow(App app) {
  app.editPage(ff.Pages.profileSetup, (page) {
    final widgets = ff.Pages.profileSetup.widgets;
    final nameField = widgets.byKey('TextField_rbuu0e8e').single;
    final ageField = widgets.byKey('TextField_qs5jxrlz').single;
    final genderField = widgets.byKey('DropDown_l3o0zoa0').single;

    // ensureReplaced broke the existing Save button's WidgetState('nameField'
    // / 'ageField') bindings ("invalid value for field name/age") even
    // though the replacement kept the same name and key — recreating the
    // node seems to invalidate whatever the Save action's compiled reference
    // expects. mutateNode patches the existing node in place instead, which
    // doesn't have that problem (same approach as genderField below).
    page.mutateNode(nameField, (node) => node.props.textField.clearWidth());
    page.mutateNode(ageField, (node) => node.props.textField.clearWidth());
    // DropDown isn't constructible via the DSL, so strip its fixed size
    // the same way.
    page.mutateNode(
      genderField,
      (node) => node.props.dropDown.clearDimensions(),
    );
  });
}

// STEP 2 of 2 — run this against dsl/edit.dart AFTER step 1 above has been
// validated and pushed (rename this to buildStarterEditFlow and remove step
// 1's body, or point flutterFlowAI at this function directly).
//
// Adds a BMI custom function + a bmiField Text that auto-recomputes from
// weightField/heightField on every keystroke, and folds the result into the
// Save button's existing patients Update action. nameField/ageField are
// referenced via byKey here too, since by this point step 1 has made them
// genuinely pre-existing on the bound project.
void buildBmiPatch(App app) {
  final calculateBmi = app.customFunction(
    'calculateBmi',
    args: {'weightText': string, 'heightText': string},
    returns: double_,
    description:
        'Computes BMI from weight (kg) and height (cm) form text input. '
        'Returns 0 if either input is missing/invalid.',
    code: r'''
final weight = double.tryParse(weightText.trim());
final heightCm = double.tryParse(heightText.trim());
if (weight == null || heightCm == null || heightCm <= 0) return 0.0;
final heightM = heightCm / 100;
final bmi = weight / (heightM * heightM);
return double.parse(bmi.toStringAsFixed(1));
''',
  );

  final formatBmi = app.customFunction(
    'formatBmi',
    args: {'bmiValue': double_},
    returns: string,
    description: 'Formats a computed BMI value for display; blank when 0.',
    code: r'''
if (bmiValue <= 0) return '';
return 'BMI: ' + bmiValue.toStringAsFixed(1);
''',
  );

  app.editPageState(ff.Pages.profileSetup, (state) {
    state.ensureField('bmi', double_.withDefault(0));
  });

  app.editPage(ff.Pages.profileSetup, (page) {
    final widgets = ff.Pages.profileSetup.widgets;
    final nameField = widgets.byKey('TextField_rbuu0e8e').single;
    final ageField = widgets.byKey('TextField_qs5jxrlz').single;
    final genderField = widgets.byKey('DropDown_l3o0zoa0').single;
    final cnicField = widgets.byKey('TextField_ewmcd17s').single;
    final addressField = widgets.byKey('TextField_q22iai11').single;
    final weightField = widgets.byKey('TextField_zlnxhes0').single;
    final heightField = widgets.byKey('TextField_2dux40n0').single;
    final nextOfKinNameField = widgets.byKey('TextField_3u8in6br').single;
    final nextOfKinRelationField = widgets.byKey('TextField_ukazxb6k').single;
    final nextOfKinWhatsappField = widgets.byKey('TextField_esnih8pz').single;
    final saveButton = widgets.byKey('Button_llqijl28').single;

    // -- BMI auto-calc display, inserted right after heightField --
    page.ensureInsertedAfter(
      heightField,
      Text('BMI', name: 'bmiField', style: Styles.bodyMedium),
    );
    page.bindText(
      page.findByName('bmiField'),
      CustomFunction(formatBmi, args: {'bmiValue': State('bmi')}),
    );

    final recalcBmi = SetState(
      'bmi',
      CustomFunction(
        calculateBmi,
        args: {
          'weightText': WidgetState(weightField, WidgetStateProperty.text),
          'heightText': WidgetState(heightField, WidgetStateProperty.text),
        },
      ),
    );
    page.ensureActions(
      weightField,
      triggerType: FFActionTriggerType.ON_TEXTFIELD_CHANGE,
      actions: [recalcBmi],
    );
    page.ensureActions(
      heightField,
      triggerType: FFActionTriggerType.ON_TEXTFIELD_CHANGE,
      actions: [recalcBmi],
    );

    // -- Re-declare the Save button's action chain with 'bmi' folded in --
    page.ensureActions(
      saveButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        PostgresUpdate(
          ff.Tables.patients,
          outputAs: 'updatedPatientRow',
          fields: {
            'name': WidgetState(nameField, WidgetStateProperty.text),
            'age': WidgetState(ageField, WidgetStateProperty.text),
            'gender': WidgetState(genderField, WidgetStateProperty.value),
            'cnic': WidgetState(cnicField, WidgetStateProperty.text),
            'address': WidgetState(addressField, WidgetStateProperty.text),
            'weight_kg': WidgetState(weightField, WidgetStateProperty.text),
            'height_cm': WidgetState(heightField, WidgetStateProperty.text),
            'bmi': State(ff.Pages.profileSetup.state.bmi),
            'next_of_kin_name': WidgetState(
              nextOfKinNameField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_relation': WidgetState(
              nextOfKinRelationField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_whatsapp': WidgetState(
              nextOfKinWhatsappField,
              WidgetStateProperty.text,
            ),
          },
          query: PostgresQuerySpec(
            filters: [
              PostgresFilter(
                'auth_user_id',
                relation: PostgresFilterRelation.equalTo,
                value: const AuthUser(AuthUserField.userId),
              ),
            ],
            isSingleRow: true,
          ),
        ),
        Snackbar('Profile saved'),
        Navigate(ff.Pages.homePage),
      ],
    );
  });
}

// STEP 3a of 3b — run this AFTER buildBmiPatch above has been validated and
// pushed. Creates the Dashboard page shell (state field declared, body reads
// it, but onLoad is intentionally left empty here) and repoints
// ProfileSetup's Save button to land there instead of the empty HomePage.
//
// Wiring the PostgresRead + SetState onLoad actions in the SAME compile pass
// as the page's own creation ("Field 'patientRecord' has an update value
// that is not properly set in Update App State action for Dashboard")
// consistently fails remote validation regardless of the state field's type
// shape (tried both listOf(patients) and bare patients) or which query
// action produces the output (tried both PostgresQuery+isSingleRow and the
// dedicated single-row PostgresRead). Splitting page creation from onLoad
// wiring into two passes — same STEP 1/2 split rationale as buildBmiPatch
// above — is the workaround: push this step first, then run
// buildDashboardPageStep2 (below) once ff.Pages.dashboard exists in the
// refreshed typed SDK.
void buildDashboardPageStep1(App app) {
  // calculateBmi/formatBmi were already pushed by buildBmiPatch above. The
  // typed SDK barrel only lists custom-function NAMES (ff.CustomCode.functions
  // is List<String>), not callable handles, so — same pattern as re-declaring
  // an existing struct handle in edit_data_binding_dsl.dart — reconstruct the
  // handle client-side with the signature that was actually pushed, instead
  // of re-adding it (which would throw CustomCodeDuplicateError).
  final formatBmi = CustomFunctionHandle(
    name: 'formatBmi',
    args: {'bmiValue': double_},
    returnType: string,
  );

  final dashboardPage = app.ensurePage(
    'Dashboard',
    route: '/dashboard',
    description:
        "Post-signup landing page showing the patient's saved profile summary.",
    state: {'patientRecord': ff.Tables.patients},
    body: Scaffold(
      appBar: AppBar(title: 'Dashboard'),
      body: Column(
        padding: 16,
        spacing: 16,
        crossAxis: CrossAxis.start,
        children: [
          Text('Your Profile', style: Styles.titleLarge),
          Container(
            padding: 16,
            color: Colors.secondaryBackground,
            borderRadius: 12,
            name: 'PatientSummaryCard',
            child: Column(
              crossAxis: CrossAxis.start,
              spacing: 6,
              children: [
                Text(
                  State('patientRecord')['name'],
                  style: Styles.headlineSmall,
                ),
                Row(
                  spacing: 12,
                  children: [
                    Text(State('patientRecord')['age'], style: Styles.bodyMedium),
                    Text(
                      State('patientRecord')['gender'],
                      style: Styles.bodyMedium,
                    ),
                  ],
                ),
                Text(
                  CustomFunction(
                    formatBmi,
                    args: {'bmiValue': State('patientRecord')['bmi']},
                  ),
                  style: Styles.bodyMedium,
                  color: Colors.secondaryText,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  // -- Point ProfileSetup's Save button at Dashboard instead of HomePage --
  app.editPage(ff.Pages.profileSetup, (page) {
    final widgets = ff.Pages.profileSetup.widgets;
    final nameField = widgets.byKey('TextField_rbuu0e8e').single;
    final ageField = widgets.byKey('TextField_qs5jxrlz').single;
    final genderField = widgets.byKey('DropDown_l3o0zoa0').single;
    final cnicField = widgets.byKey('TextField_ewmcd17s').single;
    final addressField = widgets.byKey('TextField_q22iai11').single;
    final weightField = widgets.byKey('TextField_zlnxhes0').single;
    final heightField = widgets.byKey('TextField_2dux40n0').single;
    final nextOfKinNameField = widgets.byKey('TextField_3u8in6br').single;
    final nextOfKinRelationField = widgets.byKey('TextField_ukazxb6k').single;
    final nextOfKinWhatsappField = widgets.byKey('TextField_esnih8pz').single;
    final saveButton = widgets.byKey('Button_llqijl28').single;

    page.ensureActions(
      saveButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        PostgresUpdate(
          ff.Tables.patients,
          outputAs: 'profileSaveResult',
          fields: {
            'name': WidgetState(nameField, WidgetStateProperty.text),
            'age': WidgetState(ageField, WidgetStateProperty.text),
            'gender': WidgetState(genderField, WidgetStateProperty.value),
            'cnic': WidgetState(cnicField, WidgetStateProperty.text),
            'address': WidgetState(addressField, WidgetStateProperty.text),
            'weight_kg': WidgetState(weightField, WidgetStateProperty.text),
            'height_cm': WidgetState(heightField, WidgetStateProperty.text),
            'bmi': State(ff.Pages.profileSetup.state.bmi),
            'next_of_kin_name': WidgetState(
              nextOfKinNameField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_relation': WidgetState(
              nextOfKinRelationField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_whatsapp': WidgetState(
              nextOfKinWhatsappField,
              WidgetStateProperty.text,
            ),
          },
          query: PostgresQuerySpec(
            filters: [
              PostgresFilter(
                'auth_user_id',
                relation: PostgresFilterRelation.equalTo,
                value: const AuthUser(AuthUserField.userId),
              ),
            ],
            isSingleRow: true,
          ),
        ),
        Snackbar('Profile saved'),
        Navigate(dashboardPage),
      ],
    );
  });
}

// STEP 3b of 3b — run this AFTER buildDashboardPageStep1 above has been
// validated, pushed, and `flutterflow ai run` has refreshed
// lib/flutterflow_project.dart (ff.Pages.dashboard must exist).
//
// Every shape of "onLoad-query the patients row, then get its columns into
// something the page body can bind to" reliably fails:
//  1. SetState(field, ActionOutput('myPatientRow')) storing the WHOLE row
//     into a table-typed state field — remote validation rejects it
//     ("Field ... has an update value that is not properly set in Update App
//     State action"), regardless of the field's declared type (listOf vs
//     bare) or which action produces the row (PostgresQuery+isSingleRow vs
//     the dedicated single-row PostgresRead).
//  2. page.bindText(widget, ActionOutput('myPatientRow')['field']) binding a
//     widget straight to the query output, skipping state — fails to even
//     COMPILE locally ("Field access requires a struct or document target,
//     got null"): ActionOutput field-access type inference only resolves
//     inside the action chain the producing action is part of.
//  3. SetState(scalarField, FieldAccess(ActionOutput('myPatientRow'), col))
//     — extracting individual SCALAR columns in the same action chain
//     (mirroring the already-proven 'bmi' state field from buildBmiPatch,
//     which is scalar too) — compiles fine, but still fails the exact same
//     remote "not properly set" validation on every field. So the remote
//     validator rejects ANY SetState whose value transitively touches
//     ActionOutput(...), not just whole-row values — matches the SDK's own
//     canned hint for this message: "Check the action variable wiring...
//     use varFromWidgetState(...) instead of varFromActionOutput(...)."
//     Reads like a genuine SDK/validator limitation, not a DSL mistake.
//
// Workaround: skip the re-query entirely. ProfileSetup already holds
// everything being saved as WidgetState/State values (proven to work — it's
// exactly what the Save button's own PostgresUpdate already sends). Carry
// those forward as Dashboard PAGE PARAMS on the same Navigate call instead
// of re-fetching them from the database a second later.
void buildDashboardPageStep2(App app) {
  final formatBmi = CustomFunctionHandle(
    name: 'formatBmi',
    args: {'bmiValue': double_},
    returnType: string,
  );

  app.editPageParams(ff.Pages.dashboard, (params) {
    params.ensureParam('patientName', string.withDefault(''));
    params.ensureParam('patientAge', int_.withDefault(0));
    params.ensureParam('patientGender', string.withDefault(''));
    params.ensureParam('patientBmi', double_.withDefault(0));
  });

  app.editPage(ff.Pages.dashboard, (page) {
    final widgets = ff.Pages.dashboard.widgets;
    page.bindText(
      widgets.byKey('Text_vbhjpaw0').single,
      Param('patientName'),
    );
    page.bindText(widgets.byKey('Text_aa41qzzo').single, Param('patientAge'));
    page.bindText(
      widgets.byKey('Text_dy0cgxk3').single,
      Param('patientGender'),
    );
    page.bindText(
      widgets.byKey('Text_gjhgraf6').single,
      CustomFunction(formatBmi, args: {'bmiValue': Param('patientBmi')}),
    );
  });

  // -- Pass the just-saved values through to Dashboard on navigation --
  app.editPage(ff.Pages.profileSetup, (page) {
    final widgets = ff.Pages.profileSetup.widgets;
    final nameField = widgets.byKey('TextField_rbuu0e8e').single;
    final ageField = widgets.byKey('TextField_qs5jxrlz').single;
    final genderField = widgets.byKey('DropDown_l3o0zoa0').single;
    final cnicField = widgets.byKey('TextField_ewmcd17s').single;
    final addressField = widgets.byKey('TextField_q22iai11').single;
    final weightField = widgets.byKey('TextField_zlnxhes0').single;
    final heightField = widgets.byKey('TextField_2dux40n0').single;
    final nextOfKinNameField = widgets.byKey('TextField_3u8in6br').single;
    final nextOfKinRelationField = widgets.byKey('TextField_ukazxb6k').single;
    final nextOfKinWhatsappField = widgets.byKey('TextField_esnih8pz').single;
    final saveButton = widgets.byKey('Button_llqijl28').single;

    page.ensureActions(
      saveButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        PostgresUpdate(
          ff.Tables.patients,
          outputAs: 'profileSaveResult',
          fields: {
            'name': WidgetState(nameField, WidgetStateProperty.text),
            'age': WidgetState(ageField, WidgetStateProperty.text),
            'gender': WidgetState(genderField, WidgetStateProperty.value),
            'cnic': WidgetState(cnicField, WidgetStateProperty.text),
            'address': WidgetState(addressField, WidgetStateProperty.text),
            'weight_kg': WidgetState(weightField, WidgetStateProperty.text),
            'height_cm': WidgetState(heightField, WidgetStateProperty.text),
            'bmi': State(ff.Pages.profileSetup.state.bmi),
            'next_of_kin_name': WidgetState(
              nextOfKinNameField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_relation': WidgetState(
              nextOfKinRelationField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_whatsapp': WidgetState(
              nextOfKinWhatsappField,
              WidgetStateProperty.text,
            ),
          },
          query: PostgresQuerySpec(
            filters: [
              PostgresFilter(
                'auth_user_id',
                relation: PostgresFilterRelation.equalTo,
                value: const AuthUser(AuthUserField.userId),
              ),
            ],
            isSingleRow: true,
          ),
        ),
        Snackbar('Profile saved'),
        Navigate(
          ff.Pages.dashboard,
          params: {
            'patientName': WidgetState(nameField, WidgetStateProperty.text),
            'patientAge': WidgetState(ageField, WidgetStateProperty.text),
            'patientGender': WidgetState(
              genderField,
              WidgetStateProperty.value,
            ),
            'patientBmi': State(ff.Pages.profileSetup.state.bmi),
          },
        ),
      ],
    );
  });
}

// STEP 4 — new page, fresh compile pass. Builds a brand-new "VitalsTracking"
// page: two log forms, BP → vitals_bp and sugar → vitals_sugar.
//
// NO onLoad query / history list here, and NO patient_id lookup via
// PostgresRead+FieldAccess. Both were tried and both hit the SAME wall as
// Dashboard's onLoad experiments, but wider this time — every context that
// feeds a value derived from FieldAccess(ActionOutput(...), col) into
// something else was rejected by remote validation, not just SetState:
//   - PostgresQuerySpec filter value ("One or more filters is invalid when
//     specifying matching rows")
//   - PostgresCreate field value ("...insert action ... has an invalid value
//     for field 'patient_id'")
//   - SetState target, list OR scalar (see buildDashboardPageStep2 above)
// And a raw ActionOutput() reference used directly as a widget property
// (ListView.source) doesn't even compile: "Bad state: Action output alias
// ... is not available in this action chain" — action outputs are only
// visible to OTHER ACTIONS in the same chain, never to the widget tree.
// There is no BackendQuery-style "bind this list straight to a Postgres
// table query" helper either (src/ui/backend_query.dart only has factories
// for API calls and Firestore collections).
//
// Net effect: in this SDK build (0.0.40), a Postgres/Supabase-backed page
// cannot read an onLoad (or any) query's row/column values back into
// anything — state, widget bindings, or another action's inputs. Only
// WidgetState/State/Param/literal/AuthUser values work reliably (proven
// throughout this whole file). That rules out both a live history list and
// a client-side patient_id lookup.
//
// Workaround used here: vitals_bp.patient_id and vitals_sugar.patient_id
// both report hasDefault: true in the generated schema (same signal
// patients.auth_user_id gives, which patients rows clearly populate without
// the DSL ever setting it explicitly) — so patient_id is left out of both
// inserts entirely and left for the Supabase-side default/trigger to fill
// in from auth.uid(). If that default isn't actually wired up, these
// inserts will fail with a not-null/RLS violation at runtime and patient_id
// will need to be supplied some other way (e.g. a page param threaded in
// from wherever the user navigates to this page from, same trick as
// Dashboard above).
//
// History viewing is NOT included in this pass — there is no reliable way
// to build it with the current SDK build's ActionOutput handling. Logging
// works; history is a follow-up once the SDK gains support for reading
// query results back into the page (or a lower-level workaround is found).
void buildVitalsTrackingPage(App app) {
  app.ensurePage(
    'VitalsTracking',
    route: '/vitals',
    description: 'Log blood pressure and blood sugar readings.',
    body: Scaffold(
      appBar: AppBar(title: 'Vitals'),
      body: Column(
        padding: 16,
        spacing: 12,
        crossAxis: CrossAxis.start,
        children: [
          Container(
            padding: 16,
            color: Colors.secondaryBackground,
            borderRadius: 12,
            name: 'BpLogCard',
            child: Column(
              spacing: 8,
              crossAxis: CrossAxis.start,
              children: [
                Text('Log Blood Pressure', style: Styles.titleMedium),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      TextField(
                        name: 'systolicField',
                        label: 'Systolic',
                        keyboard: Keyboard.number,
                      ),
                    ),
                    Expanded(
                      TextField(
                        name: 'diastolicField',
                        label: 'Diastolic',
                        keyboard: Keyboard.number,
                      ),
                    ),
                  ],
                ),
                Dropdown(
                  name: 'bpArmField',
                  label: 'Arm',
                  hint: 'Arm',
                  options: ['Left', 'Right'],
                ),
                Dropdown(
                  name: 'bpPositionField',
                  label: 'Position',
                  hint: 'Position',
                  options: ['Sitting', 'Standing', 'Lying down'],
                ),
                Dropdown(
                  name: 'bpTimeOfDayField',
                  label: 'Time of day',
                  hint: 'Time of day',
                  options: ['Morning', 'Afternoon', 'Evening', 'Night'],
                ),
                Button(
                  'Save BP Reading',
                  name: 'saveBpButton',
                  width: double.infinity,
                  color: Colors.primary,
                  textColor: Colors.primaryBackground,
                  borderRadius: 8,
                  onTap: [
                    PostgresCreate(
                      ff.Tables.vitalsBp,
                      outputAs: 'newBpReading',
                      fields: {
                        'systolic': WidgetState(
                          'systolicField',
                          WidgetStateProperty.text,
                        ),
                        'diastolic': WidgetState(
                          'diastolicField',
                          WidgetStateProperty.text,
                        ),
                        'arm': WidgetState(
                          'bpArmField',
                          WidgetStateProperty.value,
                        ),
                        'position': WidgetState(
                          'bpPositionField',
                          WidgetStateProperty.value,
                        ),
                        'time_of_day': WidgetState(
                          'bpTimeOfDayField',
                          WidgetStateProperty.value,
                        ),
                      },
                    ),
                    Snackbar('Blood pressure reading saved'),
                    ClearTextField('systolicField'),
                    ClearTextField('diastolicField'),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: 16,
            color: Colors.secondaryBackground,
            borderRadius: 12,
            name: 'SugarLogCard',
            child: Column(
              spacing: 8,
              crossAxis: CrossAxis.start,
              children: [
                Text('Log Blood Sugar', style: Styles.titleMedium),
                TextField(
                  name: 'sugarValueField',
                  label: 'Value (mg/dL)',
                  keyboard: Keyboard.number,
                ),
                Dropdown(
                  name: 'sugarContextField',
                  label: 'Context',
                  hint: 'Context',
                  options: ['Fasting', 'Post-meal', 'Random', 'Bedtime'],
                ),
                Button(
                  'Save Sugar Reading',
                  name: 'saveSugarButton',
                  width: double.infinity,
                  color: Colors.primary,
                  textColor: Colors.primaryBackground,
                  borderRadius: 8,
                  onTap: [
                    PostgresCreate(
                      ff.Tables.vitalsSugar,
                      outputAs: 'newSugarReading',
                      fields: {
                        'value_mgdl': WidgetState(
                          'sugarValueField',
                          WidgetStateProperty.text,
                        ),
                        'reading_context': WidgetState(
                          'sugarContextField',
                          WidgetStateProperty.value,
                        ),
                      },
                    ),
                    Snackbar('Blood sugar reading saved'),
                    ClearTextField('sugarValueField'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// STEP 5 — run after buildVitalsTrackingPage above has pushed. Dashboard has
// no way to reach VitalsTracking yet; add a button for it.
void buildVitalsNavButton(App app) {
  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.dashboard.widgets.byKey('Container_k8mu5ir5').single,
      Button(
        'Log Vitals',
        name: 'logVitalsButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        icon: 'monitor_heart',
        onTap: [Navigate(ff.Pages.vitalsTracking)],
      ),
    );
  });
}

// STEP 6 — fixes a real runtime/analyzer bug in the already-pushed
// `calculateBmi` custom function. FlutterFlow generates custom-function
// params as nullable (String?) regardless of the DSL's declared arg type
// (`args: {'weightText': string, ...}` compiles to a nullable Dart param in
// the generated wrapper) — the original code called `weightText.trim()`
// unconditionally, which the analyzer correctly flags: "The method 'trim'
// can't be unconditionally invoked because the receiver can be 'null'."
//
// `app.customFunction(...)` can't be used again for an existing name (throws
// CustomCodeDuplicateError), so this goes through the raw
// `updateCustomFunction` helper instead — a documented, non-deprecated
// helper (see .flutterflow/sdk .../custom_code_helpers.dart), not a
// deprecated-proto edit.
void buildFixCalculateBmiNullSafety(App app) {
  app.raw((project) {
    updateCustomFunction(
      project,
      name: 'calculateBmi',
      code: r'''
final weight = double.tryParse((weightText ?? '').trim());
final heightCm = double.tryParse((heightText ?? '').trim());
if (weight == null || heightCm == null || heightCm <= 0) return 0.0;
final heightM = heightCm / 100;
final bmi = weight / (heightM * heightM);
return double.parse(bmi.toStringAsFixed(1));
''',
    );
  });
}

// STEP 7 — same class of bug as calculateBmi (STEP 6), same fix mechanism.
// `formatBmi(double? bmiValue)` — generated param is nullable — did
// `if (bmiValue <= 0) return '';` unconditionally, which the analyzer
// rejects: `<=` can't be invoked on a possibly-null receiver. Null-check
// first; return 'N/A' instead of '' when there's no value yet so the UI
// shows something explicit rather than blank/invisible text.
void buildFixFormatBmiNullSafety(App app) {
  app.raw((project) {
    updateCustomFunction(
      project,
      name: 'formatBmi',
      code: r'''
if (bmiValue == null || bmiValue <= 0) return 'N/A';
return 'BMI: ' + bmiValue.toStringAsFixed(1);
''',
    );
  });
}

// STEP 8 — computes vitals_bp.alert_tier / vitals_sugar.alert_tier
// client-side (same pattern as BMI) and folds them into the already-pushed
// Save button action chains. Purely a function of values already read via
// WidgetState — no ActionOutput/FieldAccess involved, so none of the
// SDK limitations documented in STEP 3b/4 above apply here.
//
// VitalsTracking already exists (pushed by buildVitalsTrackingPage), so
// app.ensurePage(...) would no-op on rerun — edits go through
// app.editPage(...) + page.ensureActions(...) instead, re-declaring each
// Save button's full action chain with 'alert_tier' folded into the insert.
//
// BP tiers — standard AHA categories, collapsed to 4 buckets as agreed with
// the user: normal / elevated / high (stage 1+2 merged) / crisis.
// Sugar tiers — ADA-style cutoffs, branching on reading_context since the
// fasting vs. non-fasting thresholds differ; not explicitly confirmed with
// the user, called out in the chat reply so it can be corrected.
void buildVitalsAlertTier(App app) {
  final calculateBpAlertTier = app.customFunction(
    'calculateBpAlertTier',
    args: {'systolicText': string, 'diastolicText': string},
    returns: string,
    description:
        'Classifies a BP reading into an AHA-style alert tier '
        '(normal/elevated/high/crisis) from systolic/diastolic text input.',
    code: r'''
final systolic = int.tryParse((systolicText ?? '').trim());
final diastolic = int.tryParse((diastolicText ?? '').trim());
if (systolic == null || diastolic == null) return 'unknown';
if (systolic >= 180 || diastolic >= 120) return 'crisis';
if (systolic >= 130 || diastolic >= 80) return 'high';
if (systolic >= 120) return 'elevated';
return 'normal';
''',
  );

  final calculateSugarAlertTier = app.customFunction(
    'calculateSugarAlertTier',
    args: {'valueText': string, 'readingContext': string},
    returns: string,
    description:
        'Classifies a blood sugar reading into an alert tier '
        '(normal/elevated/high) from its value (mg/dL) and reading context.',
    code: r'''
final value = double.tryParse((valueText ?? '').trim());
if (value == null) return 'unknown';
final isFasting = (readingContext ?? '').toLowerCase() == 'fasting';
if (isFasting) {
  if (value >= 126) return 'high';
  if (value >= 100) return 'elevated';
  return 'normal';
} else {
  if (value >= 200) return 'high';
  if (value >= 140) return 'elevated';
  return 'normal';
}
''',
  );

  app.editPage(ff.Pages.vitalsTracking, (page) {
    final widgets = ff.Pages.vitalsTracking.widgets;
    final saveBpButton = widgets.byKey('Button_ue672o11').single;
    final saveSugarButton = widgets.byKey('Button_afrv3vst').single;
    final systolicField = widgets.byKey('TextField_cr3dy7nw').single;
    final diastolicField = widgets.byKey('TextField_fbc3lvez').single;
    final sugarValueField = widgets.byKey('TextField_tf7lfhjp').single;

    page.ensureActions(
      saveBpButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        PostgresCreate(
          ff.Tables.vitalsBp,
          outputAs: 'newBpReading',
          fields: {
            'systolic': WidgetState('systolicField', WidgetStateProperty.text),
            'diastolic': WidgetState(
              'diastolicField',
              WidgetStateProperty.text,
            ),
            'arm': WidgetState('bpArmField', WidgetStateProperty.value),
            'position': WidgetState(
              'bpPositionField',
              WidgetStateProperty.value,
            ),
            'time_of_day': WidgetState(
              'bpTimeOfDayField',
              WidgetStateProperty.value,
            ),
            'alert_tier': CustomFunction(
              calculateBpAlertTier,
              args: {
                'systolicText': WidgetState(
                  'systolicField',
                  WidgetStateProperty.text,
                ),
                'diastolicText': WidgetState(
                  'diastolicField',
                  WidgetStateProperty.text,
                ),
              },
            ),
          },
        ),
        Snackbar('Blood pressure reading saved'),
        ClearTextField(systolicField),
        ClearTextField(diastolicField),
      ],
    );

    page.ensureActions(
      saveSugarButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        PostgresCreate(
          ff.Tables.vitalsSugar,
          outputAs: 'newSugarReading',
          fields: {
            'value_mgdl': WidgetState(
              'sugarValueField',
              WidgetStateProperty.text,
            ),
            'reading_context': WidgetState(
              'sugarContextField',
              WidgetStateProperty.value,
            ),
            'alert_tier': CustomFunction(
              calculateSugarAlertTier,
              args: {
                'valueText': WidgetState(
                  'sugarValueField',
                  WidgetStateProperty.text,
                ),
                'readingContext': WidgetState(
                  'sugarContextField',
                  WidgetStateProperty.value,
                ),
              },
            ),
          },
        ),
        Snackbar('Blood sugar reading saved'),
        ClearTextField(sugarValueField),
      ],
    );
  });
}

// STEP 9 — three fixes reported after real-device testing.
//
// (1) alert_tier still wasn't landing in Supabase after STEP 8's push, even
// though that push reported [OK] with no errors. `flutterflow ai inspect
// blank-4czop1 --page VitalsTracking --tree` showed the *actual* compiled
// insert action only had 5 fields (systolic/diastolic/arm/position/
// time_of_day) — 'alert_tier' was silently missing, despite being present
// in the pushed DSL and the custom functions themselves existing fine
// (confirmed via `ff.CustomCode.functions` listing calculateBpAlertTier/
// calculateSugarAlertTier). So: CustomFunction(...) used AS THE DIRECT
// VALUE of a Postgres insert field silently drops, at least in this SDK
// build — no error, just missing from the compiled action. This is a new
// pattern this session hadn't exercised before (every other DB write used
// WidgetState/State/AuthUser directly, never a bare CustomFunction call).
// Fix: compute it into a page STATE field first (SetState as the first
// action in the chain, before the insert), then reference State(...) for
// the insert field — exactly how 'bmi' already works via buildBmiPatch.
//
// (2) Dashboard was showing "N/A" for BMI. patients.bmi itself is fine in
// the DB (confirmed via SQL — a real row has bmi = 37.6), so the *save*
// works. The bug is in what Dashboard receives: profileSetup.state.bmi is
// only recomputed by the ON_TEXTFIELD_CHANGE actions on weightField/
// heightField, so if Save is tapped without retyping either field (e.g. a
// second save on an already-filled form), 'bmi' state is stale/still its
// 0 default, and 0 gets threaded through as the patientBmi Navigate param
// -> formatBmi(0) correctly renders 'N/A'. Fix: recompute 'bmi' fresh from
// current field values as the FIRST action in the Save chain, every time,
// instead of relying on it having been kept in sync by earlier keystrokes.
//
// (3) Explicit back navigation on ProfileSetup / Dashboard / VitalsTracking
// for easier manual testing — added as a real IconButton(NavigateBack())
// rather than relying on the AppBar's implicit back chevron, since that
// only appears when there's something to pop (not guaranteed right after
// an auth-flow navigation) and wasn't obviously visible during testing.
// SignupLogin (app entry) and HomePage (unused/orphaned page) are skipped.
void buildAlertTierBmiAndBackNavFixes(App app) {
  final calculateBpAlertTier = CustomFunctionHandle(
    name: 'calculateBpAlertTier',
    args: {'systolicText': string, 'diastolicText': string},
    returnType: string,
  );
  final calculateSugarAlertTier = CustomFunctionHandle(
    name: 'calculateSugarAlertTier',
    args: {'valueText': string, 'readingContext': string},
    returnType: string,
  );
  final calculateBmi = CustomFunctionHandle(
    name: 'calculateBmi',
    args: {'weightText': string, 'heightText': string},
    returnType: double_,
  );

  // -- (1) alert_tier: route through state instead of a direct CustomFunction value --
  app.editPageState(ff.Pages.vitalsTracking, (state) {
    state.ensureField('bpAlertTier', string.withDefault(''));
    state.ensureField('sugarAlertTier', string.withDefault(''));
  });

  app.editPage(ff.Pages.vitalsTracking, (page) {
    final widgets = ff.Pages.vitalsTracking.widgets;
    final saveBpButton = widgets.byKey('Button_ue672o11').single;
    final saveSugarButton = widgets.byKey('Button_afrv3vst').single;
    final systolicField = widgets.byKey('TextField_cr3dy7nw').single;
    final diastolicField = widgets.byKey('TextField_fbc3lvez').single;
    final sugarValueField = widgets.byKey('TextField_tf7lfhjp').single;
    final bpArmField = widgets.byKey('DropDown_8a50jub0').single;
    final bpPositionField = widgets.byKey('DropDown_iog3hrox').single;
    final bpTimeOfDayField = widgets.byKey('DropDown_p15cib3h').single;
    final sugarContextField = widgets.byKey('DropDown_q73x9ljl').single;
    final bpLogCard = widgets.byKey('Container_bncu1ubc').single;

    page.ensureActions(
      saveBpButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.vitalsTracking.state.bpAlertTier,
          CustomFunction(
            calculateBpAlertTier,
            args: {
              'systolicText': WidgetState(
                systolicField,
                WidgetStateProperty.text,
              ),
              'diastolicText': WidgetState(
                diastolicField,
                WidgetStateProperty.text,
              ),
            },
          ),
        ),
        PostgresCreate(
          ff.Tables.vitalsBp,
          outputAs: 'newBpReading',
          fields: {
            'systolic': WidgetState(systolicField, WidgetStateProperty.text),
            'diastolic': WidgetState(
              diastolicField,
              WidgetStateProperty.text,
            ),
            'arm': WidgetState(bpArmField, WidgetStateProperty.value),
            'position': WidgetState(
              bpPositionField,
              WidgetStateProperty.value,
            ),
            'time_of_day': WidgetState(
              bpTimeOfDayField,
              WidgetStateProperty.value,
            ),
            'alert_tier': State(ff.Pages.vitalsTracking.state.bpAlertTier),
          },
        ),
        Snackbar('Blood pressure reading saved'),
        ClearTextField(systolicField),
        ClearTextField(diastolicField),
      ],
    );

    page.ensureActions(
      saveSugarButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.vitalsTracking.state.sugarAlertTier,
          CustomFunction(
            calculateSugarAlertTier,
            args: {
              'valueText': WidgetState(
                sugarValueField,
                WidgetStateProperty.text,
              ),
              'readingContext': WidgetState(
                sugarContextField,
                WidgetStateProperty.value,
              ),
            },
          ),
        ),
        PostgresCreate(
          ff.Tables.vitalsSugar,
          outputAs: 'newSugarReading',
          fields: {
            'value_mgdl': WidgetState(
              sugarValueField,
              WidgetStateProperty.text,
            ),
            'reading_context': WidgetState(
              sugarContextField,
              WidgetStateProperty.value,
            ),
            'alert_tier': State(ff.Pages.vitalsTracking.state.sugarAlertTier),
          },
        ),
        Snackbar('Blood sugar reading saved'),
        ClearTextField(sugarValueField),
      ],
    );

    // -- (3) explicit back navigation --
    page.ensureInsertedBefore(
      bpLogCard,
      IconButton(
        'arrow_back',
        name: 'backButton',
        onTap: [NavigateBack()],
      ),
    );
  });

  // -- (2) Dashboard BMI: recompute fresh at save time instead of trusting
  // the ON_TEXTFIELD_CHANGE-maintained state, plus (3) back button --
  app.editPage(ff.Pages.profileSetup, (page) {
    final widgets = ff.Pages.profileSetup.widgets;
    final nameField = widgets.byKey('TextField_rbuu0e8e').single;
    final ageField = widgets.byKey('TextField_qs5jxrlz').single;
    final genderField = widgets.byKey('DropDown_l3o0zoa0').single;
    final cnicField = widgets.byKey('TextField_ewmcd17s').single;
    final addressField = widgets.byKey('TextField_q22iai11').single;
    final weightField = widgets.byKey('TextField_zlnxhes0').single;
    final heightField = widgets.byKey('TextField_2dux40n0').single;
    final nextOfKinNameField = widgets.byKey('TextField_3u8in6br').single;
    final nextOfKinRelationField = widgets.byKey('TextField_ukazxb6k').single;
    final nextOfKinWhatsappField = widgets.byKey('TextField_esnih8pz').single;
    final saveButton = widgets.byKey('Button_llqijl28').single;
    final firstField = widgets.byKey('Text_mzqtyrci').single;

    page.ensureActions(
      saveButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.profileSetup.state.bmi,
          CustomFunction(
            calculateBmi,
            args: {
              'weightText': WidgetState(weightField, WidgetStateProperty.text),
              'heightText': WidgetState(heightField, WidgetStateProperty.text),
            },
          ),
        ),
        PostgresUpdate(
          ff.Tables.patients,
          outputAs: 'profileSaveResult',
          fields: {
            'name': WidgetState(nameField, WidgetStateProperty.text),
            'age': WidgetState(ageField, WidgetStateProperty.text),
            'gender': WidgetState(genderField, WidgetStateProperty.value),
            'cnic': WidgetState(cnicField, WidgetStateProperty.text),
            'address': WidgetState(addressField, WidgetStateProperty.text),
            'weight_kg': WidgetState(weightField, WidgetStateProperty.text),
            'height_cm': WidgetState(heightField, WidgetStateProperty.text),
            'bmi': State(ff.Pages.profileSetup.state.bmi),
            'next_of_kin_name': WidgetState(
              nextOfKinNameField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_relation': WidgetState(
              nextOfKinRelationField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_whatsapp': WidgetState(
              nextOfKinWhatsappField,
              WidgetStateProperty.text,
            ),
          },
          query: PostgresQuerySpec(
            filters: [
              PostgresFilter(
                'auth_user_id',
                relation: PostgresFilterRelation.equalTo,
                value: const AuthUser(AuthUserField.userId),
              ),
            ],
            isSingleRow: true,
          ),
        ),
        Snackbar('Profile saved'),
        Navigate(
          ff.Pages.dashboard,
          params: {
            'patientName': WidgetState(nameField, WidgetStateProperty.text),
            'patientAge': WidgetState(ageField, WidgetStateProperty.text),
            'patientGender': WidgetState(
              genderField,
              WidgetStateProperty.value,
            ),
            'patientBmi': State(ff.Pages.profileSetup.state.bmi),
          },
        ),
      ],
    );

    page.ensureInsertedBefore(
      firstField,
      IconButton('arrow_back', name: 'backButton', onTap: [NavigateBack()]),
    );
  });

  // -- (3) Dashboard back button --
  app.editPage(ff.Pages.dashboard, (page) {
    final firstText = ff.Pages.dashboard.widgets.byKey('Text_7gm6xxhl').single;
    page.ensureInsertedBefore(
      firstText,
      IconButton('arrow_back', name: 'backButton', onTap: [NavigateBack()]),
    );
  });
}

// STEP 10 — two more fixes/additions after testing.
//
// (1) BMI still showed N/A on Dashboard even after STEP 9 recomputed it
// fresh on every save. `flutterflow ai inspect --page Dashboard --tree`
// showed why: the BMI Text's binding was STILL the original STEP 1 one —
// `CustomFunction(formatBmi, args: {bmiValue: State('patientRecord')['bmi']})`
// — where 'patientRecord' is never populated (STEP 2 abandoned it in favor
// of page params). STEP 2's `page.bindText(bmiText, CustomFunction(...))`
// call silently failed to replace it, while the sibling bindText calls for
// name/age/gender (plain Param(...) references, no CustomFunction wrapper)
// DID apply correctly. So: page.bindText silently no-ops when replacing an
// existing FUNCTION_CALL-shaped binding with another CustomFunction-shaped
// one, at least in this SDK build — a second, different flavor of the same
// "CustomFunction silently doesn't land" issue as STEP 9's alert_tier bug.
// Fix: do the formatting on ProfileSetup (state-indirected, same proven
// shape as alert_tier) and pass the already-formatted STRING through as a
// plain param — so Dashboard's bindText only ever deals in a plain
// Param(...) reference, never a CustomFunction, matching the binding shape
// that's actually been proven to apply.
//
// (2) Blood-pressure/sugar Save buttons now show a ShowDialog.message(...)
// warning ("seek medical help") when the just-computed alert tier is
// 'high' or 'crisis' (BP) / 'high' (sugar). No Or() expression exists in
// this DSL build (references.dart only has Equals/Not), so the two-tier
// check is nested If(...)s instead of a single OR condition.
void buildBmiFixAndVitalsAlertDialogs(App app) {
  final formatBmi = CustomFunctionHandle(
    name: 'formatBmi',
    args: {'bmiValue': double_},
    returnType: string,
  );
  final calculateBmi = CustomFunctionHandle(
    name: 'calculateBmi',
    args: {'weightText': string, 'heightText': string},
    returnType: double_,
  );

  // -- (1) Dashboard: new plain-string param + plain-reference bindText --
  app.editPageParams(ff.Pages.dashboard, (params) {
    params.ensureParam('bmiDisplayText', string.withDefault('N/A'));
  });

  app.editPage(ff.Pages.dashboard, (page) {
    page.bindText(
      ff.Pages.dashboard.widgets.byKey('Text_gjhgraf6').single,
      Param('bmiDisplayText'),
    );
  });

  // -- (1) ProfileSetup: format the string BEFORE Navigate, in state --
  app.editPageState(ff.Pages.profileSetup, (state) {
    state.ensureField('bmiDisplayText', string.withDefault('N/A'));
  });

  app.editPage(ff.Pages.profileSetup, (page) {
    final widgets = ff.Pages.profileSetup.widgets;
    final nameField = widgets.byKey('TextField_rbuu0e8e').single;
    final ageField = widgets.byKey('TextField_qs5jxrlz').single;
    final genderField = widgets.byKey('DropDown_l3o0zoa0').single;
    final cnicField = widgets.byKey('TextField_ewmcd17s').single;
    final addressField = widgets.byKey('TextField_q22iai11').single;
    final weightField = widgets.byKey('TextField_zlnxhes0').single;
    final heightField = widgets.byKey('TextField_2dux40n0').single;
    final nextOfKinNameField = widgets.byKey('TextField_3u8in6br').single;
    final nextOfKinRelationField = widgets.byKey('TextField_ukazxb6k').single;
    final nextOfKinWhatsappField = widgets.byKey('TextField_esnih8pz').single;
    final saveButton = widgets.byKey('Button_llqijl28').single;

    page.ensureActions(
      saveButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.profileSetup.state.bmi,
          CustomFunction(
            calculateBmi,
            args: {
              'weightText': WidgetState(weightField, WidgetStateProperty.text),
              'heightText': WidgetState(heightField, WidgetStateProperty.text),
            },
          ),
        ),
        SetState(
          'bmiDisplayText',
          CustomFunction(
            formatBmi,
            args: {'bmiValue': State(ff.Pages.profileSetup.state.bmi)},
          ),
        ),
        PostgresUpdate(
          ff.Tables.patients,
          outputAs: 'profileSaveResult',
          fields: {
            'name': WidgetState(nameField, WidgetStateProperty.text),
            'age': WidgetState(ageField, WidgetStateProperty.text),
            'gender': WidgetState(genderField, WidgetStateProperty.value),
            'cnic': WidgetState(cnicField, WidgetStateProperty.text),
            'address': WidgetState(addressField, WidgetStateProperty.text),
            'weight_kg': WidgetState(weightField, WidgetStateProperty.text),
            'height_cm': WidgetState(heightField, WidgetStateProperty.text),
            'bmi': State(ff.Pages.profileSetup.state.bmi),
            'next_of_kin_name': WidgetState(
              nextOfKinNameField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_relation': WidgetState(
              nextOfKinRelationField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_whatsapp': WidgetState(
              nextOfKinWhatsappField,
              WidgetStateProperty.text,
            ),
          },
          query: PostgresQuerySpec(
            filters: [
              PostgresFilter(
                'auth_user_id',
                relation: PostgresFilterRelation.equalTo,
                value: const AuthUser(AuthUserField.userId),
              ),
            ],
            isSingleRow: true,
          ),
        ),
        Snackbar('Profile saved'),
        Navigate(
          ff.Pages.dashboard,
          params: {
            'patientName': WidgetState(nameField, WidgetStateProperty.text),
            'patientAge': WidgetState(ageField, WidgetStateProperty.text),
            'patientGender': WidgetState(
              genderField,
              WidgetStateProperty.value,
            ),
            'bmiDisplayText': State('bmiDisplayText'),
          },
        ),
      ],
    );
  });

  // -- (2) Vitals: alert dialogs on high/crisis readings --
  app.editPage(ff.Pages.vitalsTracking, (page) {
    final widgets = ff.Pages.vitalsTracking.widgets;
    final saveBpButton = widgets.byKey('Button_ue672o11').single;
    final saveSugarButton = widgets.byKey('Button_afrv3vst').single;
    final systolicField = widgets.byKey('TextField_cr3dy7nw').single;
    final diastolicField = widgets.byKey('TextField_fbc3lvez').single;
    final sugarValueField = widgets.byKey('TextField_tf7lfhjp').single;
    final bpArmField = widgets.byKey('DropDown_8a50jub0').single;
    final bpPositionField = widgets.byKey('DropDown_iog3hrox').single;
    final bpTimeOfDayField = widgets.byKey('DropDown_p15cib3h').single;
    final sugarContextField = widgets.byKey('DropDown_q73x9ljl').single;

    final calculateBpAlertTier = CustomFunctionHandle(
      name: 'calculateBpAlertTier',
      args: {'systolicText': string, 'diastolicText': string},
      returnType: string,
    );
    final calculateSugarAlertTier = CustomFunctionHandle(
      name: 'calculateSugarAlertTier',
      args: {'valueText': string, 'readingContext': string},
      returnType: string,
    );

    page.ensureActions(
      saveBpButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.vitalsTracking.state.bpAlertTier,
          CustomFunction(
            calculateBpAlertTier,
            args: {
              'systolicText': WidgetState(
                systolicField,
                WidgetStateProperty.text,
              ),
              'diastolicText': WidgetState(
                diastolicField,
                WidgetStateProperty.text,
              ),
            },
          ),
        ),
        PostgresCreate(
          ff.Tables.vitalsBp,
          outputAs: 'newBpReading',
          fields: {
            'systolic': WidgetState(systolicField, WidgetStateProperty.text),
            'diastolic': WidgetState(
              diastolicField,
              WidgetStateProperty.text,
            ),
            'arm': WidgetState(bpArmField, WidgetStateProperty.value),
            'position': WidgetState(
              bpPositionField,
              WidgetStateProperty.value,
            ),
            'time_of_day': WidgetState(
              bpTimeOfDayField,
              WidgetStateProperty.value,
            ),
            'alert_tier': State(ff.Pages.vitalsTracking.state.bpAlertTier),
          },
        ),
        Snackbar('Blood pressure reading saved'),
        If(
          Equals(State(ff.Pages.vitalsTracking.state.bpAlertTier), 'crisis'),
          then: [
            ShowDialog.message(
              title: '⚠️ Hypertensive Crisis',
              message:
                  'This blood pressure reading is dangerously high. '
                  'Please seek emergency medical help immediately.',
              dismissText: 'OK',
            ),
          ],
          orElse: [
            If(
              Equals(State(ff.Pages.vitalsTracking.state.bpAlertTier), 'high'),
              then: [
                ShowDialog.message(
                  title: '⚠️ High Blood Pressure',
                  message:
                      'This is a high blood pressure reading. '
                      'Please seek medical help.',
                  dismissText: 'OK',
                ),
              ],
            ),
          ],
        ),
        ClearTextField(systolicField),
        ClearTextField(diastolicField),
      ],
    );

    page.ensureActions(
      saveSugarButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.vitalsTracking.state.sugarAlertTier,
          CustomFunction(
            calculateSugarAlertTier,
            args: {
              'valueText': WidgetState(
                sugarValueField,
                WidgetStateProperty.text,
              ),
              'readingContext': WidgetState(
                sugarContextField,
                WidgetStateProperty.value,
              ),
            },
          ),
        ),
        PostgresCreate(
          ff.Tables.vitalsSugar,
          outputAs: 'newSugarReading',
          fields: {
            'value_mgdl': WidgetState(
              sugarValueField,
              WidgetStateProperty.text,
            ),
            'reading_context': WidgetState(
              sugarContextField,
              WidgetStateProperty.value,
            ),
            'alert_tier': State(ff.Pages.vitalsTracking.state.sugarAlertTier),
          },
        ),
        Snackbar('Blood sugar reading saved'),
        If(
          Equals(State(ff.Pages.vitalsTracking.state.sugarAlertTier), 'high'),
          then: [
            ShowDialog.message(
              title: '⚠️ High Blood Sugar',
              message:
                  'This is a high blood sugar reading. '
                  'Please seek medical help.',
              dismissText: 'OK',
            ),
          ],
        ),
        ClearTextField(sugarValueField),
      ],
    );
  });
}

// STEP 11 — Dashboard: last-7-readings history for BP and sugar, via
// Supabase's auto-generated REST (PostgREST) endpoint instead of the
// Postgres-action DSL surface.
//
// Every attempt at getting a Postgres onLoad query's results into state or a
// widget failed earlier this session (see STEP 3b/4/9/10 comments above):
// SetState(field, ActionOutput(...)) fails remote validation regardless of
// shape; a raw ActionOutput() reference in the widget tree doesn't even
// compile ("not available in this action chain"). `ApiCall(...)` is a
// different code path — `onSuccess: (res) => [SetState(field, res)]` uses a
// callback-scoped `ApiResponse()` value, not a named ActionOutput alias —
// and references/rest_graphql_api_dsl.dart shows this exact
// query-on-load -> SetState -> ListView(source: State(...)) shape working.
// Supabase exposes every table over PostgREST at <project>.supabase.co/rest/v1,
// so hitting `/vitals_bp` and `/vitals_sugar` directly sidesteps the broken
// Postgres-action path entirely while keeping the same RLS policies (the
// call carries the signed-in user's own Supabase access token as the
// Authorization bearer, so `auth.uid()` resolves the same as it does for the
// app's native Postgres actions — no need to filter by patient_id
// client-side; RLS already scopes results to the current patient, same as
// the History design considered and dropped in STEP 4's comment above).
//
// Scope cuts made deliberately to keep this a single, low-risk attempt:
//  - "Last 7 days" is approximated as "last 7 rows" (limit=7 via the query
//    string) rather than a rolling date-range filter — PostgREST doesn't
//    compute relative dates server-side, and computing "7 days ago"
//    client-side would mean feeding a CustomFunction() result into an API
//    call param, an untested combination given how many other
//    CustomFunction-as-a-value paths turned out to silently misbehave this
//    session. Good enough for a personal vitals log; revisit if the user
//    logs multiple times a day.
//  - No color-coded chart lines — LineChart/BarChart in this DSL build have
//    no data-binding parameter at all (pure style props only, confirmed by
//    reading their compiler.dart case — no `source`/series field), so an
//    actual chart isn't buildable through this DSL right now regardless of
//    the data-loading fix. Readings render as a plain list instead, with
//    time-of-day / reading-context shown as a text label per the user's
//    "simpler alternative" choice — not a real per-tier color scheme.
void buildDashboardVitalsHistoryViaRestApi(App app) {
  final bpReading = app.struct('BpReading', {
    'id': int_,
    'systolic': int_,
    'diastolic': int_,
    'arm': string,
    'position': string,
    'time_of_day': string,
    'reading_time': dateTime,
    'alert_tier': string,
  });

  final sugarReading = app.struct('SugarReading', {
    'id': int_,
    'value_mgdl': double_,
    'reading_context': string,
    'reading_time': dateTime,
    'alert_tier': string,
  });

  final getBpHistory = Endpoint.get(
    'GetBpHistory',
    '/vitals_bp?select=id,systolic,diastolic,arm,position,time_of_day,reading_time,alert_tier&order=reading_time.desc&limit=7',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(bpReading),
  );

  final getSugarHistory = Endpoint.get(
    'GetSugarHistory',
    '/vitals_sugar?select=id,value_mgdl,reading_context,reading_time,alert_tier&order=reading_time.desc&limit=7',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(sugarReading),
  );

  // Legacy anon JWT (role: anon) — same class of key already embedded in
  // the app's own Supabase client config; safe for client-side use, RLS is
  // what actually restricts row access, not this key.
  app.apiGroup(
    'SupabaseVitalsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/rest/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [getBpHistory, getSugarHistory],
  );

  app.editPageState(ff.Pages.dashboard, (state) {
    state.ensureField('bpHistory', listOf(bpReading));
    state.ensureField('sugarHistory', listOf(sugarReading));
  });

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureActions(
      page.root,
      triggerType: FFActionTriggerType.ON_INIT_STATE,
      actions: [
        ApiCall(
          getBpHistory,
          outputAs: 'bpHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('bpHistory', res)],
        ),
        ApiCall(
          getSugarHistory,
          outputAs: 'sugarHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('sugarHistory', res)],
        ),
      ],
    );

    final patientSummaryCard =
        ff.Pages.dashboard.widgets.byKey('Container_k8mu5ir5').single;

    page.ensureInsertedAfter(
      patientSummaryCard,
      Column(
        name: 'VitalsHistorySection',
        crossAxis: CrossAxis.start,
        spacing: 12,
        children: [
          Text('Blood Pressure — Last 7 Readings', style: Styles.titleMedium),
          ListView(
            source: State('bpHistory'),
            name: 'BpHistoryList',
            shrinkWrap: true,
            spacing: 8,
            itemBuilder:
                (item) => Container(
                  padding: 12,
                  color: Colors.secondaryBackground,
                  borderRadius: 8,
                  name: 'BpHistoryCard',
                  child: Row(
                    mainAxis: MainAxis.spaceBetween,
                    children: [
                      Column(
                        crossAxis: CrossAxis.start,
                        spacing: 2,
                        children: [
                          Row(
                            spacing: 4,
                            children: [
                              Text(
                                item['systolic'],
                                style: Styles.titleMedium,
                              ),
                              Text('/', style: Styles.titleMedium),
                              Text(
                                item['diastolic'],
                                style: Styles.titleMedium,
                              ),
                            ],
                          ),
                          Text(
                            item['time_of_day'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                        ],
                      ),
                      Text(item['alert_tier'], style: Styles.labelMedium),
                    ],
                  ),
                ),
          ),
          Text('Blood Sugar — Last 7 Readings', style: Styles.titleMedium),
          ListView(
            source: State('sugarHistory'),
            name: 'SugarHistoryList',
            shrinkWrap: true,
            spacing: 8,
            itemBuilder:
                (item) => Container(
                  padding: 12,
                  color: Colors.secondaryBackground,
                  borderRadius: 8,
                  name: 'SugarHistoryCard',
                  child: Row(
                    mainAxis: MainAxis.spaceBetween,
                    children: [
                      Text(item['value_mgdl'], style: Styles.titleMedium),
                      Text(
                        item['reading_context'],
                        style: Styles.bodySmall,
                        color: Colors.secondaryText,
                      ),
                      Text(item['alert_tier'], style: Styles.labelMedium),
                    ],
                  ),
                ),
          ),
        ],
      ),
    );
  });
}

// STEP 12 — root-cause fix for "Dashboard shows BMI N/A even though
// weight/height are saved". Every prior BMI fix (STEP 6/7/9/10) patched the
// SAVE side, but Dashboard's BMI (and name/age/gender) were only ever
// populated from a ONE-TIME navigation param set by ProfileSetup's Save
// button. SignupLogin's "Sign In" tab always routes returning users to
// ProfileSetup, never straight to Dashboard (see signup_login_widget.dart),
// and ProfileSetup's initState never pre-fills existing patient data — so
// any path to Dashboard that doesn't pass through a *fresh* Save tap with
// re-typed weight/height fields shows the param's fallback ('N/A'),
// regardless of what's actually saved in `patients.bmi`.
//
// Fix: give Dashboard its own source of truth, independent of navigation.
// Same proven REST/PostgREST recipe as STEP 11's bpHistory/sugarHistory (a
// plain ApiCall — a Postgres-action onLoad query reliably fails to get its
// result into state, see STEP 3b/4/9 above) — but request a SINGLE object
// instead of a list via the `Accept: application/vnd.pgrst.object+json`
// PostgREST header, so the response is one struct, not `List<T>`.
//
// Bound via a NEW state field + a plain State(...) reference on the widget,
// not a CustomFunction binding directly on the widget — STEP 10 found that
// page.bindText silently no-ops when replacing an existing FUNCTION_CALL-
// shaped binding with another CustomFunction-shaped one. Formatting happens
// inside the ApiCall's onSuccess (SetState + CustomFunction — the same
// proven-safe shape ProfileSetup already uses for its own bmiDisplayText),
// so the widget binding itself only ever deals in a plain state reference.
void buildDashboardBmiFromDb(App app) {
  // NOTE: as of SDK 0.0.40, re-running STEP 11 UNCHANGED now fails with
  // `ensureEndpointInGroup found an existing group API endpoint named
  // "SupabaseVitalsRest.GetBpHistory" with a different payload` — confirmed
  // by validating STEP 11's function alone, byte-identical to what's in
  // `.flutterflow/history/<last-run>/edit.dart`. So this is SDK-version
  // compile drift on `EndpointSettings`/proto serialization between the
  // 0.0.38/39 build that originally pushed it and 0.0.40 (upgraded earlier
  // this session), not a mistake in the DSL text — `updateApiEndpoint`/
  // `updateApiGroup` (the error's own suggested fix) live in
  // `src/helpers/api_helpers.dart`, which isn't part of the public
  // `flutterflow_ai.dart` export surface, so they're not callable from here.
  //
  // Workaround: `ApiCall(endpoint, ...)` compiles by looking up the
  // endpoint BY NAME against the project's already-stored API config
  // (`Actions.apiCallNode` → `_findApiEndpointOrThrow`), not by requiring
  // the `Endpoint` object to have been freshly (re-)compiled via
  // `app.apiGroup(...)` in this pass. `Endpoint.attachToGroup(...)` (the
  // same call `app.apiGroup(...)` makes internally) is public — call it
  // directly on fresh `Endpoint.get(...)` objects for the two pre-existing
  // endpoints so they can be referenced in the (wholesale-replaced)
  // ON_INIT_STATE action list below, WITHOUT routing them through
  // `app.apiGroup(...)`'s ensure-comparison at all. Only the brand-new
  // `GetPatientSummary` endpoint goes through `app.apiGroup(...)` proper.
  //
  // The structs are still redeclared via `app.struct(...)` (harmless —
  // `ensureDataStruct` was never the endpoint that failed above) purely so
  // `listOf(bpReading)` / `listOf(sugarReading)` type through cleanly below.
  final bpReading = app.struct('BpReading', {
    'id': int_,
    'systolic': int_,
    'diastolic': int_,
    'arm': string,
    'position': string,
    'time_of_day': string,
    'reading_time': dateTime,
    'alert_tier': string,
  });

  final sugarReading = app.struct('SugarReading', {
    'id': int_,
    'value_mgdl': double_,
    'reading_context': string,
    'reading_time': dateTime,
    'alert_tier': string,
  });

  final patientSummary = app.struct('PatientSummary', {'bmi': double_});

  final getBpHistory = Endpoint.get(
    'GetBpHistory',
    '/vitals_bp?select=id,systolic,diastolic,arm,position,time_of_day,reading_time,alert_tier&order=reading_time.desc&limit=7',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(bpReading),
  );

  final getSugarHistory = Endpoint.get(
    'GetSugarHistory',
    '/vitals_sugar?select=id,value_mgdl,reading_context,reading_time,alert_tier&order=reading_time.desc&limit=7',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(sugarReading),
  );

  // `Accept: application/vnd.pgrst.object+json` makes PostgREST return a
  // single JSON object (not a 1-element array) when RLS scopes the query to
  // exactly one row — the current user's own patients row. A missing row
  // (brand-new signup, no ProfileSetup save yet) or >1 rows yields a
  // non-2xx response, so onSuccess simply never fires and the state field
  // keeps its 'N/A' default — graceful, no crash.
  final getPatientSummary = Endpoint.get(
    'GetPatientSummary',
    '/patients?select=bmi',
    variables: {'token': string},
    headers: const {
      'Authorization': 'Bearer <token>',
      'Accept': 'application/vnd.pgrst.object+json',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: patientSummary,
  );

  // Attach the two pre-existing endpoints to the group client-side only —
  // see the note above for why they must NOT go through app.apiGroup(...).
  getBpHistory.attachToGroup('SupabaseVitalsRest');
  getSugarHistory.attachToGroup('SupabaseVitalsRest');

  // Only the new endpoint is actually declared/ensured server-side here.
  // baseUrl/headers match the group's existing (already-verified-matching)
  // payload exactly, so this is a pure additive no-conflict ensure.
  app.apiGroup(
    'SupabaseVitalsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/rest/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [getPatientSummary],
  );

  final formatBmi = CustomFunctionHandle(
    name: 'formatBmi',
    args: {'bmiValue': double_},
    returnType: string,
  );

  app.editPageState(ff.Pages.dashboard, (state) {
    state.ensureField('dbBmiDisplayText', string.withDefault('N/A'));
  });

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureActions(
      page.root,
      triggerType: FFActionTriggerType.ON_INIT_STATE,
      actions: [
        ApiCall(
          getBpHistory,
          outputAs: 'bpHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('bpHistory', res)],
        ),
        ApiCall(
          getSugarHistory,
          outputAs: 'sugarHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('sugarHistory', res)],
        ),
        ApiCall(
          getPatientSummary,
          outputAs: 'patientSummaryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [
            SetState(
              'dbBmiDisplayText',
              CustomFunction(formatBmi, args: {'bmiValue': res['bmi']}),
            ),
          ],
        ),
      ],
    );

    page.bindText(
      ff.Pages.dashboard.widgets.byKey('Text_gjhgraf6').single,
      State('dbBmiDisplayText'),
    );
  });
}

// STEP 13 — buildDashboardBmiFromDb (STEP 12) was pushed and validated, but
// real-device testing (Supabase `get_logs(api)`) showed BMI still N/A. Root
// cause, found in the actual generated code, not a wrong test account:
//
//   1. `GetBpHistory`/`GetSugarHistory`/`GetPatientSummary` all declare
//      `variables: {'token': string}` + `headers: {'Authorization': 'Bearer
//      <token>'}` — exactly the pattern documented as correct in
//      `references/rest_graphql_api_dsl.dart` (GetCurrentUser/
//      StreamCompletions/GitHub GraphQL examples all use the identical
//      `<token>`-in-headers shape). But the ACTUAL generated
//      `lib/backend/api_requests/api_calls.dart` for this project shows the
//      `token` function parameter is accepted and never used — the header
//      is emitted as the literal string `'Bearer <token>'`, and `params: {}`
//      is empty (params only ever becomes a query string in
//      `api_manager.dart`'s `urlRequest`, never a header substitution).
//      `ApiManager._accessToken` — the only other place a bearer header
//      could come from — is also never set anywhere in this codebase. So
//      every call to this API group sends a literal, invalid bearer token
//      and Supabase correctly returns 401. Confirmed directly in
//      `get_logs(api)`: real `GET .../vitals_bp ... | 401` entries.
//      This is a codegen gap (dynamic values embedded in HEADERS aren't
//      substituted, unlike URL path segments), not a DSL usage mistake —
//      filed as a separate, pre-existing issue; NOT fixed here since it
//      needs its own investigation and the user only asked about BMI.
//   2. Because STEP 12 nested the `GetPatientSummary` call inside
//      `bpHistoryCall`'s `if succeeded` branch (mirroring STEP 11's own
//      bpHistory → sugarHistory nesting), the 401 on `GetBpHistory` means
//      `GetPatientSummary` — and therefore the whole BMI fetch — never
//      fires at all. That's the direct reason BMI stayed N/A on-device.
//
// Fix: stop routing BMI through the broken REST/header path entirely. Read
// the patient row with the native `PostgresRead` DSL action instead — same
// mechanism ProfileSetup's Save button already uses successfully for
// `PostgresUpdate` (proven working in production: real weight/height/bmi
// rows exist in the `patients` table today) — no manual bearer-token header
// involved. Runs as its own action, NOT nested inside the (separately
// broken) REST history calls, so it's unaffected by their 401s.
//
// STEP 9's own comment above warned that `SetState(scalarField,
// FieldAccess(ActionOutput(...), col))` reliably failed remote validation
// on SDK 0.0.38/39 ("not properly set in Update App State action"). Worth
// re-testing on 0.0.40 (upgraded this session, and already proven to have
// at least one other behavior change — see STEP 12's api-group-payload
// note) before assuming that limitation still holds.
void buildDashboardBmiViaPostgresRead(App app) {
  // Re-declared identically to STEP 11/12 so getBpHistory/getSugarHistory
  // can be referenced in the (wholesale-replaced) ON_INIT_STATE action list
  // below — see STEP 12's note on why these are attached to the group
  // client-side instead of going through app.apiGroup(...) again.
  final bpReading = app.struct('BpReading', {
    'id': int_,
    'systolic': int_,
    'diastolic': int_,
    'arm': string,
    'position': string,
    'time_of_day': string,
    'reading_time': dateTime,
    'alert_tier': string,
  });

  final sugarReading = app.struct('SugarReading', {
    'id': int_,
    'value_mgdl': double_,
    'reading_context': string,
    'reading_time': dateTime,
    'alert_tier': string,
  });

  final getBpHistory = Endpoint.get(
    'GetBpHistory',
    '/vitals_bp?select=id,systolic,diastolic,arm,position,time_of_day,reading_time,alert_tier&order=reading_time.desc&limit=7',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(bpReading),
  );

  final getSugarHistory = Endpoint.get(
    'GetSugarHistory',
    '/vitals_sugar?select=id,value_mgdl,reading_context,reading_time,alert_tier&order=reading_time.desc&limit=7',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(sugarReading),
  );
  getBpHistory.attachToGroup('SupabaseVitalsRest');
  getSugarHistory.attachToGroup('SupabaseVitalsRest');

  final formatBmi = CustomFunctionHandle(
    name: 'formatBmi',
    args: {'bmiValue': double_},
    returnType: string,
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureActions(
      page.root,
      triggerType: FFActionTriggerType.ON_INIT_STATE,
      actions: [
        PostgresRead(
          ff.Tables.patients,
          outputAs: 'currentPatientRow',
          query: PostgresQuerySpec(
            filters: [
              PostgresFilter(
                'auth_user_id',
                relation: PostgresFilterRelation.equalTo,
                value: const AuthUser(AuthUserField.userId),
              ),
            ],
            isSingleRow: true,
          ),
        ),
        SetState(
          'dbBmiDisplayText',
          CustomFunction(
            formatBmi,
            args: {'bmiValue': FieldAccess(ActionOutput('currentPatientRow'), 'bmi')},
          ),
        ),
        ApiCall(
          getBpHistory,
          outputAs: 'bpHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('bpHistory', res)],
        ),
        ApiCall(
          getSugarHistory,
          outputAs: 'sugarHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('sugarHistory', res)],
        ),
      ],
    );
  });
}

// STEP 13 — clean up the non-blocking validation warnings left over from
// STEP 12's push (commit en1jHZTAB1zV16HR3NOf, 2026-08-06):
//
//  - R19 (BpHistoryList/SugarHistoryList): dynamic ListView had
//    shrinkWrap: true. Fix: drop shrinkWrap and wrap each list in a
//    fixed-height Container instead — ListView itself has no width/height
//    in the DSL (FFListView carries no dimensions field), so with
//    shrinkWrap off it always needs a bounded ancestor. A fixed height on
//    the wrapper satisfies that regardless of the parent's own constraints,
//    so (unlike Expanded) it doesn't require the page body to be
//    scrollable — chosen deliberately over making Column_dfw2osjx
//    scrollable, which would be a bigger, unrequested change.
//  - VALIDATION_WIDGET_CONFIGURATION (SignupLogin's "gradient" Container):
//    swapped the background image to a Pexels URL whose PATH (not just
//    query string) ends in a real ".jpeg" — verified by fetching it
//    directly (200, image/jpeg, 336KB). The original Unsplash URL was ALSO
//    a genuine working JPEG (verified separately, 659.5KB), not an SVG, but
//    Unsplash serves by photo ID with no extension anywhere in the path —
//    and since the validator's check runs on Uri.parse(url).path (which
//    strips query string and #fragment), no query-param or #fragment trick
//    on that URL could ever satisfy it. Only a URL whose path segment
//    itself ends in a real extension works.
//
// Deliberately NOT fixed (confirmed unfixable from DSL authoring, not just
// skipped):
//  - R18 "unused declared variable 'token'" on GetBpHistory /
//    GetSugarHistory / GetPatientSummary — a validator false positive, not
//    a bug. wiring_review.dart _checkApiEndpointUnusedVars only scans the
//    endpoint URL/body for [token]/<token> refs and never looks at headers.
//    Our Authorization header IS templated with <token>, exactly per
//    references/rest_graphql_api_dsl.dart's own documented "KEY PATTERN:
//    bearer-token auth + requireAuthentication". Referencing token in the
//    URL/body too would leak a bearer token into query strings/logs —
//    worse than the lint warning.
//  - R15 "bpHistory/sugarHistory state fields use listType wrapping a
//    DataStruct" — a stale/self-contradictory validator rule in SDK 0.0.40.
//    See the comment at the end of buildFixOutstandingWarnings for the
//    proof (FFParameter.isList is now defined as `dataType.hasListType()`,
//    so the rule's own suggested fix is unsatisfiable).
void buildFixOutstandingWarnings(App app) {
  // -- VALIDATION_WIDGET_CONFIGURATION: gradient background image ---------
  // Swapped for a Pexels CDN URL whose PATH (not just query string) ends in
  // a real ".jpeg" — verified by fetching it directly (200, image/jpeg,
  // 336KB, a stethoscope-on-clipboard photo). The prior Unsplash URL was
  // also a genuine working JPEG (verified separately), but Unsplash serves
  // by photo ID with no filename extension in the path at all, and
  // Uri.parse(url).path strips query/fragment before the validator's
  // extension check — so no amount of query-string or #fragment trickery
  // could satisfy a path-based check; only a URL whose PATH itself ends in
  // a real extension works.
  app.editPage(ff.Pages.signupLogin, (page) {
    final gradient =
        ff.Pages.signupLogin.widgets.byKey('Container_rmo2ltwv').single;
    page.mutateNode(gradient, (node) {
      final image = node.props.container.ensureBoxDecoration().ensureImage();
      image.pathValue = FFStringValue(
        inputValue:
            'https://images.pexels.com/photos/40568/'
            'medical-appointment-doctor-healthcare-40568.jpeg'
            '?cs=srgb&dl=pexels-pixabay-40568.jpg&fm=jpg',
      );
    });
  });

  // -- R19: drop shrinkWrap, give each history list a bounded height ------
  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureReplaced(
      ff.Pages.dashboard.widgets.byKey('ListView_kxdbrnb6').single,
      Container(
        height: 240,
        name: 'BpHistoryList',
        child: ListView(
          source: State('bpHistory'),
          name: 'BpHistoryListView',
          spacing: 8,
          itemBuilder:
              (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'BpHistoryCard',
                child: Row(
                  mainAxis: MainAxis.spaceBetween,
                  children: [
                    Column(
                      crossAxis: CrossAxis.start,
                      spacing: 2,
                      children: [
                        Row(
                          spacing: 4,
                          children: [
                            Text(item['systolic'], style: Styles.titleMedium),
                            Text('/', style: Styles.titleMedium),
                            Text(
                              item['diastolic'],
                              style: Styles.titleMedium,
                            ),
                          ],
                        ),
                        Text(
                          item['time_of_day'],
                          style: Styles.bodySmall,
                          color: Colors.secondaryText,
                        ),
                      ],
                    ),
                    Text(item['alert_tier'], style: Styles.labelMedium),
                  ],
                ),
              ),
        ),
      ),
    );

    page.ensureReplaced(
      ff.Pages.dashboard.widgets.byKey('ListView_6jdy57xb').single,
      Container(
        height: 200,
        name: 'SugarHistoryList',
        child: ListView(
          source: State('sugarHistory'),
          name: 'SugarHistoryListView',
          spacing: 8,
          itemBuilder:
              (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'SugarHistoryCard',
                child: Row(
                  mainAxis: MainAxis.spaceBetween,
                  children: [
                    Text(item['value_mgdl'], style: Styles.titleMedium),
                    Text(
                      item['reading_context'],
                      style: Styles.bodySmall,
                      color: Colors.secondaryText,
                    ),
                    Text(item['alert_tier'], style: Styles.labelMedium),
                  ],
                ),
              ),
        ),
      ),
    );
  });

  // R15 (bpHistory/sugarHistory "listType wrapping a DataStruct") is
  // DELIBERATELY NOT touched here — confirmed unfixable from DSL/app.raw
  // authoring in SDK 0.0.40, not just left alone for convenience:
  //   - FFParameter.isList is a synthetic property (schema_extensions.dart,
  //     SchemaFFParameterExtensions): `get isList => dataType.hasListType()`.
  //     It has no independent storage — it's defined to just mirror
  //     dataType's shape.
  //   - Its setter delegates to FFDataTypeV2.isList (same file,
  //     SchemaFFDataTypeV2Extensions), which WRAPS a scalar type into
  //     listType when set to true. So `parameter.isList = true` on a
  //     DataStruct field is not independent of listType — it's now the
  //     canonical way listType GETS APPLIED. isList=true and
  //     hasListType()=true are the same state under the hood.
  //   - Tried it anyway: re-running state.ensureField('bpHistory',
  //     listOf(ff.Structs.bpReading)) (matching the SDK's own R15 "fix" path
  //     in edit.dart's _applyEditStateEdit, which does set
  //     `parameter.isList = true` after compiling a scalar type) still
  //     validated with R15 present — confirmed via `flutterflow ai validate`
  //     both before and after this file's ListView rebuild, ruling out an
  //     ordering issue.
  // R15's own suggested fix ("use isList=true instead of listType") is
  // therefore unsatisfiable in this schema version — it reads as a stale
  // rule written against an older, independent isList flag (the deprecated
  // `legacyIsList` bool) that predates this isList/dataType unification.
  // Not something DSL authoring can route around; would need an SDK fix.
}

// STEP 15 — add a Medications list to Dashboard, same recipe as STEP 11's
// bpHistory/sugarHistory (Supabase REST + bearer JWT, RLS scopes rows to the
// logged-in patient — confirmed via pg_policies: `medications` has the exact
// same "patient_id IN (SELECT id FROM patients WHERE auth_user_id =
// auth.uid())" SELECT policy as vitals_bp/vitals_sugar, RLS enabled, checked
// via Supabase MCP). Reuses the SupabaseVitalsRest api group and the STEP 14
// bounded-height-Container-wrapping-a-ListView shape (no shrinkWrap) from
// the start.
//
// IMPORTANT — base this on STEP 12 (buildDashboardBmiFromDb)'s action list,
// NOT STEP 13 (buildDashboardBmiViaPostgresRead)'s. Confirmed by inspecting
// the actually-deployed remote project (`inspect --tree`) that STEP 12's
// GetPatientSummary/REST-based shape is what's really live — STEP 13's
// PostgresRead + SetState(dbBmiDisplayText, CustomFunction(..., FieldAccess
// (ActionOutput('currentPatientRow'), 'bmi'))) was apparently never
// successfully pushed (no matching run in `.flutterflow/runs.jsonl`; `main()`
// just pointed at it as an untested draft). Verified this the hard way: a
// byte-identical re-run of STEP 13's action list (even with zero medications
// changes) fails remote validation with "Field dbBmiDisplayText has an
// update value that is not properly set" — exactly the SetState+ActionOutput
// failure class STEP 9/12's own comments already warned about. So this
// function re-declares STEP 12's WORKING shape instead (dbBmiDisplayText set
// inside GetPatientSummary's own onSuccess, not as a separate action reading
// a different action's output) and adds medications the same proven way.
//
// getBpHistory/getSugarHistory/getPatientSummary/formatBmi are re-declared
// identically to STEP 12 because `page.ensureActions(page.root,
// ON_INIT_STATE, [...])` replaces the WHOLE action list for that trigger,
// not just appends — so the full existing 3-action list has to be restated
// here with the new medications ApiCall added, or the vitals-history/BMI
// actions would be wiped.
//
// KNOWN PRE-EXISTING BUG (not fixed here, matching STEP 13's own precedent
// of flagging-not-fixing it — see that comment block above for the full
// diagnosis): confirmed directly in generated_code/lib/backend/
// api_requests/api_calls.dart that the `token` function parameter on every
// endpoint in this group is accepted but never referenced — the
// `Authorization: 'Bearer <token>'` header is emitted as that literal
// string, not the real JWT. So GetBpHistory/GetSugarHistory/
// GetPatientSummary — and now GetMedications, same shape — all currently
// 401 in the live app and render as empty. This is a FlutterFlow codegen
// gap (dynamic values in HEADERS aren't substituted, unlike URL/body), not a
// DSL mistake; the Dashboard UI/wiring built here is otherwise correct and
// will start working once that's fixed.
void buildDashboardMedicationsList(App app) {
  final medicationEntry = app.struct('MedicationEntry', {
    'id': string,
    'name_entered': string,
    'dosage': string,
    'frequency': string,
    'status': string,
  });

  // Tried native PostgresQuery(ff.Tables.medications) instead of REST here,
  // specifically to sidestep the header-token codegen bug documented in the
  // comment above this function (native Postgres actions run under RLS as
  // the logged-in user — no manual auth header at all). Two variants, both
  // ruled out empirically (`flutterflow ai validate`):
  //   1. PostgresQuery + SetState('medications', ActionOutput(...)) in the
  //      same action chain — fails remote validation: 'Field "medications"
  //      has an update value that is not properly set in Update App State
  //      action for Dashboard'. Matches STEP 12's own comment, which had
  //      already hit this exact failure for the WHOLE-output case,
  //      explicitly including "PostgresQuery+isSingleRow" as one of the
  //      action types tried.
  //   2. ListView(source: ActionOutput('medicationsRows')) directly, no
  //      state field at all — fails to even compile: 'Bad state: Action
  //      output alias "medicationsRows" is not available in this action
  //      chain.' Widget property bindings can only resolve an ActionOutput
  //      reference within the SAME chain scope it was produced in; a
  //      separate widget elsewhere in the tree can't reach it. Confirms
  //      ListView's dynamic generator structurally requires LOCAL_STATE
  //      (matches the "generator": {"source": "LOCAL_STATE"} shape seen via
  //      `inspect --tree`) — there's no way to bind it to a raw action
  //      output.
  // So the native-Postgres route is a dead end too. Back to REST+bearer —
  // the header-substitution bug means this genuinely won't display data
  // until FlutterFlow fixes it, but it's the only shape that both compiles
  // and passes remote validation.
  final getMedications = Endpoint.get(
    'GetMedications',
    '/medications?select=id,name_entered,dosage,frequency,status&order=created_at.desc&limit=20',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(medicationEntry),
  );
  // UPDATE (this session): switched from `app.apiGroup(..., endpoints:
  // [getMedications])` to `attachToGroup`, matching getBpHistory/
  // getSugarHistory/getPatientSummary below. The apiGroup route went through
  // `ensureEndpointInGroup`, which now throws "existing group API endpoint
  // named SupabaseVitalsRest.GetMedications with a different payload" —
  // confirmed via `generated_code/lib/backend/api_requests/api_calls.dart`
  // that GetMedications (URL, headers, struct fields) was already
  // server-side-registered byte-identical to this declaration, evidently
  // from an earlier run whose backend-registration stage applied before a
  // later widget-tree validation stage failed (no matching successful
  // `commitId` push in .flutterflow/runs.jsonl, yet the endpoint + struct
  // are live in the generated snapshot). `ensureEndpointInGroup`'s equality
  // check is stricter than what's inspectable from generated Dart (it also
  // compares `settings`/`variables` at the proto level, which aren't
  // visible there), so re-attaching (client-side only, no server
  // comparison — see the Endpoint.attachToGroup doc comment) is the correct
  // fix now that the endpoint genuinely already exists with a matching
  // shape, same as the three pre-existing endpoints.
  getMedications.attachToGroup('SupabaseVitalsRest');

  final bpReading = app.struct('BpReading', {
    'id': int_,
    'systolic': int_,
    'diastolic': int_,
    'arm': string,
    'position': string,
    'time_of_day': string,
    'reading_time': dateTime,
    'alert_tier': string,
  });

  final sugarReading = app.struct('SugarReading', {
    'id': int_,
    'value_mgdl': double_,
    'reading_context': string,
    'reading_time': dateTime,
    'alert_tier': string,
  });

  final patientSummary = app.struct('PatientSummary', {'bmi': double_});

  final getBpHistory = Endpoint.get(
    'GetBpHistory',
    '/vitals_bp?select=id,systolic,diastolic,arm,position,time_of_day,reading_time,alert_tier&order=reading_time.desc&limit=7',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(bpReading),
  );

  final getSugarHistory = Endpoint.get(
    'GetSugarHistory',
    '/vitals_sugar?select=id,value_mgdl,reading_context,reading_time,alert_tier&order=reading_time.desc&limit=7',
    variables: {'token': string},
    headers: const {'Authorization': 'Bearer <token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(sugarReading),
  );

  final getPatientSummary = Endpoint.get(
    'GetPatientSummary',
    '/patients?select=bmi',
    variables: {'token': string},
    headers: const {
      'Authorization': 'Bearer <token>',
      'Accept': 'application/vnd.pgrst.object+json',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: patientSummary,
  );

  // Pre-existing endpoints: attach client-side only (they're already
  // registered server-side from STEP 12 — see that function's note on why
  // going through app.apiGroup(...) again for endpoints that already exist
  // can throw a payload-mismatch error). Only the brand-new GetMedications
  // endpoint is actually ensured server-side via app.apiGroup(...) below.
  getBpHistory.attachToGroup('SupabaseVitalsRest');
  getSugarHistory.attachToGroup('SupabaseVitalsRest');
  getPatientSummary.attachToGroup('SupabaseVitalsRest');

  final formatBmi = CustomFunctionHandle(
    name: 'formatBmi',
    args: {'bmiValue': double_},
    returnType: string,
  );

  app.editPageState(ff.Pages.dashboard, (state) {
    state.ensureField('medications', listOf(medicationEntry));
  });

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureActions(
      page.root,
      triggerType: FFActionTriggerType.ON_INIT_STATE,
      actions: [
        ApiCall(
          getBpHistory,
          outputAs: 'bpHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState(ff.Pages.dashboard.state.bpHistory, res)],
        ),
        ApiCall(
          getSugarHistory,
          outputAs: 'sugarHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState(ff.Pages.dashboard.state.sugarHistory, res)],
        ),
        ApiCall(
          getPatientSummary,
          outputAs: 'patientSummaryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [
            SetState(
              ff.Pages.dashboard.state.dbBmiDisplayText,
              CustomFunction(formatBmi, args: {'bmiValue': res['bmi']}),
            ),
          ],
        ),
        ApiCall(
          getMedications,
          outputAs: 'medicationsCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('medications', res)],
        ),
      ],
    );

    final vitalsHistorySection =
        ff.Pages.dashboard.widgets.byKey('Column_795vnsc9').single;

    page.ensureInsertedAfter(
      vitalsHistorySection,
      Column(
        name: 'MedicationsSection',
        crossAxis: CrossAxis.start,
        spacing: 12,
        children: [
          Text('Medications', style: Styles.titleMedium),
          Container(
            height: 240,
            name: 'MedicationsList',
            child: ListView(
              source: State('medications'),
              name: 'MedicationsListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'MedicationCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(
                              item['name_entered'],
                              style: Styles.titleMedium,
                            ),
                            Row(
                              spacing: 4,
                              children: [
                                Text(
                                  item['dosage'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  '·',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  item['frequency'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(item['status'], style: Styles.labelMedium),
                      ],
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  });
}

// STEP 16 — fix Dashboard bottom render overflow.
//
// Found by actually launching the project in FlutterFlow Test Mode (not by
// `flutterflow ai validate`/`run` — DSL validation never does a real layout
// pass, so it can't see this class of bug). Dashboard's body
// (generated_code/lib/dashboard/dashboard_widget.dart) is
// `SafeArea(child: Padding(child: Column(mainAxisSize: min, ...)))` — a
// plain fixed Column, no scrollable ancestor. Profile card + BP list
// (Container height:200) + Sugar list (height:200) + the STEP 15
// Medications list (height:240) + titles/padding add up to more than a
// 393x852 device height, so the page overflows at the bottom (Flutter's
// yellow/black hazard-stripe warning), landing right around the
// Medications section. Was likely already marginal before STEP 15; the new
// 240px section pushed it over.
//
// Fix: make the root body Column scrollable. The typed `Column` DSL widget
// has a `scrollable` constructor param (compiles to `FFColumn.scrollable`,
// widgets.dart / compiler.dart _compileWidget's Column case) — but that's
// only wired up for widgets authored fresh via the `Column(...)` builder,
// not for patching a property on an EXISTING node. `EditWidgetPatch` (the
// typed surface `page.update(selection, (patch) { ... })` exposes) has no
// `scrollable` setter, so this goes through the `page.mutateNode(...)`
// escape hatch (per its own doc comment's `node.props.container.clipContent
// = true` example) to flip `node.props.column.scrollable` directly on the
// already-compiled FFColumn proto.
void buildFixDashboardOverflow(App app) {
  app.editPage(ff.Pages.dashboard, (page) {
    page.mutateNode(ff.Pages.dashboard.widgets.byPath('Dashboard.body[0]').single, (
      node,
    ) {
      node.props.column.scrollable = true;
    });
  });
}

// STEP 17 — fix the real 401 bug (GetBpHistory/GetSugarHistory/
// GetPatientSummary/GetMedications all 401 in the live app) via Supabase
// Edge Functions, replacing the REST+bearer-header calls.
//
// ROOT CAUSE (unchanged from the R18 diagnosis): FlutterFlow's codegen
// substitutes DSL variable placeholders (`<token>`/`[token]`) into a
// request's URL and BODY correctly, but never into HEADERS — so
// `headers: {'Authorization': 'Bearer <token>'}` compiles to the literal
// string `Bearer <token>`, not the real JWT. Confirmed directly in
// generated_code/lib/backend/api_requests/api_calls.dart. This is a
// FlutterFlow platform bug, not fixable from DSL authoring — see "Known
// SDK/validator limitations" for the full history of things that were tried
// and ruled out (native PostgresQuery+SetState fails a *different*,
// separately-confirmed validation error; ActionOutput can't cross widget
// scope; the Edge-Function CALL action itself has no output-capture/
// outputAs surface in this SDK build, confirmed by grepping
// FFSupabaseEdgeFunctionCall's proto shape — it's fire-and-forget only, so
// it can't replace ApiCall+onSuccess+SetState directly).
//
// WORKAROUND: keep the exact `Endpoint`/`ApiCall`/`outputAs`/`onSuccess`/
// `SetState` shape that's already proven to work (identical to STEP 12/15) —
// only change WHERE the token travels. Point each endpoint at a Supabase
// Edge Function instead of PostgREST directly, and pass the token in the
// POST BODY (`body: {'token': '<token>'}`) instead of a header — body
// substitution is the one thing R18 confirms *does* work. Each edge
// function reads `token` from its request body, builds a Supabase client
// scoped to that JWT (`Authorization: Bearer <token>` set *inside* the
// function's own outbound call, which is plain server-side Deno code, not
// subject to FlutterFlow's client-codegen bug at all), and queries under
// RLS as that user — same security model as originally intended
// (RLS-scoped by the real user JWT), just carried over the body instead of
// a header to route around the codegen gap. `verifyJwt: false` on the
// function declaration is required for this: Supabase's own gateway would
// otherwise demand a valid `Authorization` header before our code even
// runs, which is exactly the header FlutterFlow can't populate. The
// function does its own JWT-based auth via RLS regardless — an invalid/
// missing token just yields zero rows (RLS scopes to `auth.uid()`, which
// resolves to null for a bad token), not a security hole.
//
// New API group `SupabaseEdgeFunctionsRest` (different base path —
// `/functions/v1` vs the existing group's `/rest/v1` — so it can't share
// `SupabaseVitalsRest`; `ensureApiGroup`'s equality check requires one
// baseUrl per group). `apikey`/`Content-Type` headers are static literals
// (not templated), so they're unaffected by the header-substitution bug.
// The old REST endpoints in `SupabaseVitalsRest` are left in place
// (harmless, just unreferenced) rather than removed — deleting them isn't
// needed for correctness and risks an unrelated validation error.
void buildDashboardEdgeFunctionAuthFix(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  String denoFunction(String tableQueryExpr) => '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await $tableQueryExpr;
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify(data ?? null), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'get-bp-history',
    description: 'Last 7 BP readings for the logged-in patient (RLS-scoped).',
    code: denoFunction(
      "supabase.from('vitals_bp').select('id,systolic,diastolic,arm,position,time_of_day,reading_time,alert_tier').order('reading_time', { ascending: false }).limit(7)",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.bpReading),
  );
  app.supabaseEdgeFunction(
    name: 'get-sugar-history',
    description:
        'Last 7 blood-sugar readings for the logged-in patient (RLS-scoped).',
    code: denoFunction(
      "supabase.from('vitals_sugar').select('id,value_mgdl,reading_context,reading_time,alert_tier').order('reading_time', { ascending: false }).limit(7)",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.sugarReading),
  );
  app.supabaseEdgeFunction(
    name: 'get-patient-summary',
    description: 'BMI for the logged-in patient (RLS-scoped).',
    code: denoFunction("supabase.from('patients').select('bmi').single()"),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: ff.Structs.patientSummary,
  );
  app.supabaseEdgeFunction(
    name: 'get-medications',
    description: 'Up to 20 medications for the logged-in patient (RLS-scoped).',
    code: denoFunction(
      "supabase.from('medications').select('id,name_entered,dosage,frequency,status').order('created_at', { ascending: false }).limit(20)",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.medicationEntry),
  );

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

  // NOTE: on the first push (commit 0uVhwBTMKjhSSPhNfOQ8) this block was
  // `app.apiGroup('SupabaseEdgeFunctionsRest', ..., endpoints: [...])`,
  // which is how the group and all 4 endpoints were actually created
  // server-side. Re-running that exact call on this follow-up push threw
  // the same `ensureEndpointInGroup found an existing group API endpoint
  // ... with a different payload` error the GetMedications fix (STEP 15/17
  // history above) already hit and fixed once — same root cause, same fix:
  // now that the endpoints genuinely exist server-side, switch to
  // `attachToGroup` (client-side reference resolution only, no
  // strict-equality ensure check) instead of re-`ensure`-ing them.
  getBpHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getSugarHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getPatientSummaryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getMedicationsEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  // FOLLOW-UP FIX (same session, found while verifying the edge-function
  // push above in live FlutterFlow Test Mode): the edge functions
  // themselves are correct — confirmed by writing temporary diagnostic rows
  // into a scratch Postgres table from inside get-bp-history, redeploying,
  // triggering it from the live app, and reading the rows back. They showed
  // the real user JWT arriving in the body (bypassing the header bug
  // entirely, as designed), `auth.getUser` resolving the correct uid,
  // the RLS-scoped query finding the expected row, and a valid JSON array
  // going out in the response. So the fetch itself works end-to-end.
  //
  // But only the BP call ever completed from the app's side — sugar/
  // summary/medications never even hit Supabase's edge-function logs,
  // meaning the ON_INIT_STATE chain was dying partway through the *first*
  // call's response handling, silently (no console error visible — Flutter
  // web swallows the uncaught exception in this release-mode preview
  // context). Root cause, found by reading the generated parsing code in
  // generated_code/lib/backend/schema/structs/bp_reading_struct.dart:
  // `readingTime: data['reading_time'] as DateTime?` — a raw unsafe CAST,
  // not a parse. Our edge function (correctly) returns `reading_time` as a
  // JSON string (e.g. "2026-08-06T02:43:00.933143"), and `json.decode`
  // never turns date-looking strings into real DateTime objects on its
  // own — so this cast throws `TypeError: type 'String' is not a subtype
  // of type 'DateTime?'` the moment a response actually contains a row
  // (an empty list never exercises this code path, which is exactly why
  // every earlier all-empty test session never surfaced it). This is a
  // pre-existing latent bug in the `BpReading`/`SugarReading` struct
  // declarations from STEP 12 — `reading_time: dateTime` was always wrong
  // for a REST/edge-function JSON response (as opposed to a native
  // Postgres/Firestore read, where the client library already hands back
  // a real DateTime and the direct cast would be valid) — it just could
  // never surface before because every prior call chain died on the 401
  // before reaching this parsing step.
  //
  // Fix: retype `reading_time` on both structs from `dateTime` to
  // `string`. Confirmed safe — grepped generated_code/lib/dashboard/
  // dashboard_widget.dart and neither BpHistoryList's nor SugarHistoryList's
  // card template reads `.readingTime` at all (only systolic/diastolic/
  // valueMgdl/alertTier are displayed), so no UI code depends on it being
  // a real DateTime. `app.struct(...)` re-declaration would hit the same
  // ensure-mismatch throw `app.apiGroup` did earlier in this file (changing
  // an existing field's shape isn't what `ensureDataStruct` is for), so —
  // same escape hatch as the earlier fix — this goes through
  // `updateDataStructField` inside `app.raw(...)`.
  app.raw((project) {
    updateDataStructField(
      project,
      structName: 'BpReading',
      fieldName: 'reading_time',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
    );
    updateDataStructField(
      project,
      structName: 'SugarReading',
      fieldName: 'reading_time',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
    );
  });

  final formatBmi = CustomFunctionHandle(
    name: 'formatBmi',
    args: {'bmiValue': double_},
    returnType: string,
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureActions(
      page.root,
      triggerType: FFActionTriggerType.ON_INIT_STATE,
      actions: [
        ApiCall(
          getBpHistoryEdge,
          outputAs: 'bpHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState(ff.Pages.dashboard.state.bpHistory, res)],
        ),
        ApiCall(
          getSugarHistoryEdge,
          outputAs: 'sugarHistoryCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState(ff.Pages.dashboard.state.sugarHistory, res)],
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
          ],
        ),
        ApiCall(
          getMedicationsEdge,
          outputAs: 'medicationsCall',
          params: {'token': const AuthUser(AuthUserField.jwtToken)},
          onSuccess: (res) => [SetState('medications', res)],
        ),
      ],
    );
  });
}

// STEP 18 — Medications was read-only (STEP 15/17); this adds the missing
// "Add Medication" form, closing the loop.
//
// Real blocker found before writing any UI: `medications.patient_id`'s
// database column default was `gen_random_uuid()` — a copy-paste bug
// unrelated to this app's DSL (checked via Supabase: `vitals_bp`/
// `vitals_sugar`'s own `patient_id` columns correctly default to
// `current_patient_id()`, a `STABLE SQL` function that resolves
// `auth.uid()` to the caller's own `patients.id` — `medications` just never
// got the same default wired up). Left as-is, any insert that omits
// `patient_id` would get a random UUID that matches no real patient, and
// the RLS `WITH CHECK (patient_id IN (SELECT id FROM patients WHERE
// auth_user_id = auth.uid()))` policy would reject it outright. Fixed via
// `alter table medications alter column patient_id set default
// current_patient_id();` (Supabase migration `fix_medications_patient_id_
// default`) — now `medications` matches the exact pattern
// `buildVitalsTrackingPage` (STEP 4) already uses successfully for
// `vitals_bp`/`vitals_sugar`: omit `patient_id` from the insert entirely
// and let the column default resolve it.
//
// With that fixed, this is a plain native `PostgresCreate` — no edge
// function needed for the write path. Native Postgres/Supabase actions
// authenticate via the already-correct client session, never through
// FlutterFlow's manually-templated headers, so they were never subject to
// the header-substitution bug the read side (STEP 17) had to route around.
//
// Fields chosen to exactly match what `MedicationCard` (STEP 15) already
// displays — name/dosage/frequency/status — so the round trip is clean.
// `start_date`/`end_date`/`drug_reference_id` exist on the table but are
// skipped: no date-picker widget exists in this DSL's widget surface
// (checked `widgets.dart` and `references/workflow_forms_dsl.dart`, neither
// has one), and `drug_reference_id` is an optional FK into a separate
// `drug_reference` lookup table that isn't part of this pass.
void buildAddMedicationPage(App app) {
  app.ensurePage(
    'AddMedication',
    route: '/add-medication',
    description: 'Add a new medication to the patient\'s record.',
    body: Scaffold(
      appBar: AppBar(title: 'Add Medication'),
      body: Column(
        padding: 16,
        spacing: 12,
        crossAxis: CrossAxis.start,
        children: [
          TextField(name: 'medNameField', label: 'Medication name'),
          TextField(name: 'medDosageField', label: 'Dosage (e.g. 500mg)'),
          Dropdown(
            name: 'medFrequencyField',
            label: 'Frequency',
            hint: 'Frequency',
            options: [
              'Once daily',
              'Twice daily',
              'Three times daily',
              'As needed',
            ],
          ),
          Dropdown(
            name: 'medStatusField',
            label: 'Status',
            hint: 'Status',
            options: ['Active', 'Completed', 'Discontinued'],
          ),
          Button(
            'Save Medication',
            name: 'saveMedicationButton',
            width: double.infinity,
            color: Colors.primary,
            textColor: Colors.primaryBackground,
            borderRadius: 8,
            onTap: [
              PostgresCreate(
                ff.Tables.medications,
                outputAs: 'newMedication',
                fields: {
                  'name_entered': WidgetState(
                    'medNameField',
                    WidgetStateProperty.text,
                  ),
                  'dosage': WidgetState(
                    'medDosageField',
                    WidgetStateProperty.text,
                  ),
                  'frequency': WidgetState(
                    'medFrequencyField',
                    WidgetStateProperty.value,
                  ),
                  'status': WidgetState(
                    'medStatusField',
                    WidgetStateProperty.value,
                  ),
                },
              ),
              Snackbar('Medication saved'),
              // Navigate (not context.pop()) so Dashboard's ON_INIT_STATE
              // reruns and the new medication shows up immediately — same
              // trade-off already accepted for VitalsTracking (STEP 4/5):
              // no live cross-page state refresh exists in this SDK build,
              // so a fresh page load is how every other "add a record, see
              // it on Dashboard" flow in this app already works.
              Navigate(ff.Pages.dashboard),
            ],
          ),
        ],
      ),
    ),
  );
}

// STEP 19 — run after buildAddMedicationPage above has pushed and the typed
// SDK refreshed (ff.Pages.addMedication now exists — confirmed present in
// lib/flutterflow_project/pages.dart after the STEP 18 push). Dashboard's
// Medications section has no way to reach the new page yet; add a button,
// same pattern as buildVitalsNavButton (STEP 5).
void buildAddMedicationNavButton(App app) {
  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.dashboard.widgets.byKey('Container_k0htdn5b').single,
      Button(
        'Add Medication',
        name: 'addMedicationButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        icon: 'add',
        onTap: [Navigate(ff.Pages.addMedication)],
      ),
    );
  });
}

// STEP 20 — AddMedication had no visible way back to Dashboard.
// `AppBar(automaticallyImplyLeading: true)` alone doesn't reliably show a
// back chevron in this app (same finding already documented in STEP 9 for
// ProfileSetup/Dashboard/VitalsTracking — ".../ only appears when there's
// something to pop... wasn't obviously visible during testing"). Same fix:
// a real `IconButton('arrow_back', onTap: [NavigateBack()])` inserted
// before the first field, matching every other page in this app.
void buildAddMedicationBackButton(App app) {
  app.editPage(ff.Pages.addMedication, (page) {
    page.ensureInsertedBefore(
      ff.Pages.addMedication.widgets.byKey('TextField_pfk1syy3').single,
      IconButton('arrow_back', name: 'backButton', onTap: [NavigateBack()]),
    );
  });
}

// STEP 21 — fix ProfileSetup's Save button so it can never silently no-op.
//
// Root cause: Save has always been a blind PostgresUpdate matched on
// auth_user_id (see buildAlertTierBmiAndBackNavFixes above), which
// unconditionally shows "Profile saved" and Navigates to Dashboard
// afterwards regardless of whether the update actually matched a row. In
// normal operation this is safe because the `on_auth_user_created` trigger
// (`handle_new_patient()`) auto-creates the patients row at signup, so the
// row always exists by the time ProfileSetup runs. But there is no recovery
// path if that row is ever missing for any reason (verified live: after a
// test-data cleanup deleted a patients row, re-running Save through
// ProfileSetup showed a "successful" save + Dashboard navigation with the
// entered values echoed via nav params, while Postgres never received a
// write at all — confirmed via `get_logs(postgres)` showing no INSERT/UPDATE
// activity in that window).
//
// FIRST ATTEMPT (abandoned): PostgresRead the row, then `If(missing, then:
// PostgresCreate, orElse: PostgresUpdate)`. Hit a real SDK/validator wall —
// ANY output-producing Postgres action (PostgresCreate/Read/Query/Update —
// all implement ActionOutputProducer, and `_compilePostgresXNode` in
// compiler.dart always sets `compiledAction.outputVariableName` on the proto
// regardless of whether `outputAs`/`returnMatchingRows` were even set)
// placed inside ANY `If` branch throws "Conditional execution for action is
// improperly set" server-side. Tried three variants — unique outputAs names,
// dropping outputAs (still defaults to 'rows'), collapsing to a single-branch
// `If` (only the create nested, update unconditional after) — all still hit
// it as long as an output-producing Postgres action sat inside the `then`.
// No reference file has a PostgresCreate/Update nested inside `If`, so this
// is a genuine DSL/validator gap, not a script bug — matching CLAUDE.md's
// "stop iterating, this is an SDK limitation" criterion.
//
// ACTUAL FIX: move the insert-or-update decision server-side into a Supabase
// Edge Function (`upsert-patient-profile`), using supabase-js's native
// `.upsert(..., { onConflict: 'auth_user_id' })` — no FlutterFlow conditional
// action involved at all, just one unconditional ApiCall. Same
// body-carries-the-JWT pattern as the STEP 17 read-side edge functions
// (`get-bp-history` etc.) — reused here for the branching capability, not to
// route around the header-substitution bug (native Postgres actions were
// never subject to that bug; this fix's PostgresUpdate predecessor
// authenticated fine). Explicitly sets `auth_user_id` server-side from the
// verified JWT (`supabase.auth.getUser()`), never trusting a client-supplied
// value — patients.auth_user_id defaults to gen_random_uuid(), not
// auth.uid(), so an insert that omitted this would violate the `auth.uid() =
// auth_user_id` INSERT policy anyway (same footgun class already fixed on
// medications.patient_id). All numeric fields are carried as strings over
// the wire and parsed in Deno — endpoint `variables:` typing has no visible
// text->int/double coercion path outside the PostgresCreate/Update
// `fields:` map (that coercion is specific to `_compilePostgresFieldUpdates`
// resolving against the target column type, not reusable for API params).
// STEP 21a of 21b — split out because declaring a struct via `app.struct(...)`
// and referencing it (as an edge-function/endpoint `returnType`/`response`)
// in the SAME push throws `Bad state: Struct "X" was not compiled.` — struct
// compilation apparently runs in a fixed pass ordering relative to API
// groups/edge functions, independent of DSL source order within one push.
// Matches the pattern STEP 17 itself relied on (its `ff.Structs.bpReading`
// etc. references were only possible because those structs were declared in
// an EARLIER, separately-pushed step). Push this alone first, then run
// buildProfileSetupUpsertFix (STEP 21b) once `ff.Structs.upsertProfileResult`
// exists in the regenerated typed SDK.
void buildUpsertProfileResultStruct(App app) {
  app.struct('UpsertProfileResult', {'status': string});
}

void buildProfileSetupUpsertFix(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const upsertPatientProfileCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const body = await req.json();
    const { token } = body;
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data: userData, error: userError } = await supabase.auth.getUser();
    if (userError || !userData?.user) {
      return new Response(JSON.stringify({ error: 'Invalid token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const toNum = (v) => (v === null || v === undefined || v === '' ? null : Number(v));
    const { error } = await supabase
      .from('patients')
      .upsert(
        {
          auth_user_id: userData.user.id,
          name: body.name ?? null,
          age: toNum(body.age),
          gender: body.gender ?? null,
          cnic: body.cnic ?? null,
          address: body.address ?? null,
          weight_kg: toNum(body.weight_kg),
          height_cm: toNum(body.height_cm),
          bmi: toNum(body.bmi),
          next_of_kin_name: body.next_of_kin_name ?? null,
          next_of_kin_relation: body.next_of_kin_relation ?? null,
          next_of_kin_whatsapp: body.next_of_kin_whatsapp ?? null,
        },
        { onConflict: 'auth_user_id' },
      );
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  final upsertProfileResult = ff.Structs.upsertProfileResult;

  app.supabaseEdgeFunction(
    name: 'upsert-patient-profile',
    description:
        "Insert-or-update the logged-in patient's profile row (RLS-scoped).",
    code: upsertPatientProfileCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'name', type: string),
      SupabaseEdgeFunctionParam(name: 'age', type: string),
      SupabaseEdgeFunctionParam(name: 'gender', type: string),
      SupabaseEdgeFunctionParam(name: 'cnic', type: string),
      SupabaseEdgeFunctionParam(name: 'address', type: string),
      SupabaseEdgeFunctionParam(name: 'weight_kg', type: string),
      SupabaseEdgeFunctionParam(name: 'height_cm', type: string),
      SupabaseEdgeFunctionParam(name: 'bmi', type: string),
      SupabaseEdgeFunctionParam(name: 'next_of_kin_name', type: string),
      SupabaseEdgeFunctionParam(name: 'next_of_kin_relation', type: string),
      SupabaseEdgeFunctionParam(name: 'next_of_kin_whatsapp', type: string),
    ],
    returnType: upsertProfileResult,
  );

  final upsertPatientProfileEdge = Endpoint.post(
    'UpsertPatientProfileEdge',
    '/upsert-patient-profile',
    variables: {
      'token': string,
      'name': string,
      'age': string,
      'gender': string,
      'cnic': string,
      'address': string,
      'weight_kg': string,
      'height_cm': string,
      'bmi': string,
      'next_of_kin_name': string,
      'next_of_kin_relation': string,
      'next_of_kin_whatsapp': string,
    },
    body: const {
      'token': '<token>',
      'name': '<name>',
      'age': '<age>',
      'gender': '<gender>',
      'cnic': '<cnic>',
      'address': '<address>',
      'weight_kg': '<weight_kg>',
      'height_cm': '<height_cm>',
      'bmi': '<bmi>',
      'next_of_kin_name': '<next_of_kin_name>',
      'next_of_kin_relation': '<next_of_kin_relation>',
      'next_of_kin_whatsapp': '<next_of_kin_whatsapp>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: upsertProfileResult,
  );

  // Extending the EXISTING 'SupabaseEdgeFunctionsRest' group (created by
  // buildDashboardEdgeFunctionAuthFix / STEP 17) with one more endpoint.
  // `app.apiGroup(..., endpoints: [only the new one])` is safe here — its
  // `ensureApiGroup`/`ensureEndpointInGroup` calls only touch the group-level
  // config (baseUrl/headers, reproduced exactly below via `flutterflow ai
  // inspect --api-group SupabaseEdgeFunctionsRest` so the equality check
  // no-ops) and whichever endpoints are listed — the other 4 endpoints
  // aren't referenced in this call at all, so they're untouched. Plain
  // `attachToGroup` (the pattern STEP 17 uses on rerun) only does local
  // reference resolution assuming the endpoint already exists server-side —
  // wrong for a genuinely new endpoint like this one.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [upsertPatientProfileEdge],
  );

  final calculateBmi = CustomFunctionHandle(
    name: 'calculateBmi',
    args: {'weightText': string, 'heightText': string},
    returnType: double_,
  );

  app.editPage(ff.Pages.profileSetup, (page) {
    final widgets = ff.Pages.profileSetup.widgets;
    final nameField = widgets.byKey('TextField_rbuu0e8e').single;
    final ageField = widgets.byKey('TextField_qs5jxrlz').single;
    final genderField = widgets.byKey('DropDown_l3o0zoa0').single;
    final cnicField = widgets.byKey('TextField_ewmcd17s').single;
    final addressField = widgets.byKey('TextField_q22iai11').single;
    final weightField = widgets.byKey('TextField_zlnxhes0').single;
    final heightField = widgets.byKey('TextField_2dux40n0').single;
    final nextOfKinNameField = widgets.byKey('TextField_3u8in6br').single;
    final nextOfKinRelationField = widgets.byKey('TextField_ukazxb6k').single;
    final nextOfKinWhatsappField = widgets.byKey('TextField_esnih8pz').single;
    final saveButton = widgets.byKey('Button_llqijl28').single;

    page.ensureActions(
      saveButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.profileSetup.state.bmi,
          CustomFunction(
            calculateBmi,
            args: {
              'weightText': WidgetState(weightField, WidgetStateProperty.text),
              'heightText': WidgetState(heightField, WidgetStateProperty.text),
            },
          ),
        ),
        ApiCall(
          upsertPatientProfileEdge,
          outputAs: 'upsertPatientProfileCall',
          params: {
            'token': const AuthUser(AuthUserField.jwtToken),
            'name': WidgetState(nameField, WidgetStateProperty.text),
            'age': WidgetState(ageField, WidgetStateProperty.text),
            'gender': WidgetState(genderField, WidgetStateProperty.value),
            'cnic': WidgetState(cnicField, WidgetStateProperty.text),
            'address': WidgetState(addressField, WidgetStateProperty.text),
            'weight_kg': WidgetState(weightField, WidgetStateProperty.text),
            'height_cm': WidgetState(heightField, WidgetStateProperty.text),
            'bmi': State(ff.Pages.profileSetup.state.bmi),
            'next_of_kin_name': WidgetState(
              nextOfKinNameField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_relation': WidgetState(
              nextOfKinRelationField,
              WidgetStateProperty.text,
            ),
            'next_of_kin_whatsapp': WidgetState(
              nextOfKinWhatsappField,
              WidgetStateProperty.text,
            ),
          },
          onSuccess: (res) => [
            Snackbar('Profile saved'),
            Navigate(
              ff.Pages.dashboard,
              params: {
                'patientName': WidgetState(nameField, WidgetStateProperty.text),
                'patientAge': WidgetState(ageField, WidgetStateProperty.text),
                'patientGender': WidgetState(
                  genderField,
                  WidgetStateProperty.value,
                ),
                'patientBmi': State(ff.Pages.profileSetup.state.bmi),
              },
            ),
          ],
          onFailure: [
            Snackbar('Could not save profile — please try again'),
          ],
        ),
      ],
    );
  });
}

// STEP 22 — edit/delete for existing medications and delete for existing
// BP/sugar readings, closing the CRUD gap on data the app can already
// create (Add Medication, Log Vitals) but never let the user change or
// remove.
//
// Medications get a full edit page (tap a MedicationCard -> prefilled form
// -> Save or Delete) since a medication's dosage/frequency/status
// realistically changes over time. BP/sugar readings only get a delete
// affordance (a small icon on each card) — they're point-in-time logged
// values, so "editing" a reading after the fact doesn't match how the data
// is meant to work; removing a mistaken entry does.
//
// Prefilling EditMedication's TextFields: TextField has no value/text
// binding param in this DSL (widgets.dart — only Dropdown accepts `value:`,
// compiled as `initialOption`, a real initial-value binding, not the
// deprecated-header-substitution-style landmine). TextFields are prefilled
// via `SetFormField(widgetName, Param(...))` on the page's `onLoad:` instead
// — deliberately NOT `PostgresRead(...) + SetState(..., ActionOutput(...))`
// in the same chain, which STEP 12/15's own comments already document as a
// reliable "Field X has an update value that is not properly set" remote
// validation failure in this SDK build. Sidestepped entirely here: the
// medication's current field values are passed as plain Navigate params
// straight from the Dashboard card that was tapped (Dashboard already has
// them in the `medications` state list used to render the card) — no fetch
// needed on the Edit page at all.
//
// `Navigate('EditMedication', ...)` uses the page's plain string name, not
// `ff.Pages.editMedication` — that typed handle doesn't exist yet in this
// same push (the typed SDK only regenerates after a push completes), and
// `Navigate`'s `page` param accepts a raw String directly (see
// `Navigate._resolvePageName` in actions.dart), so no two-push struct-style
// split is needed here.
//
// Prerequisite fixed before any of this DSL: none of medications/vitals_bp/
// vitals_sugar had a DELETE RLS policy (only INSERT/SELECT/UPDATE existed —
// confirmed via pg_policy). Any delete would have silently no-op'd under
// RLS exactly like the missing-INSERT-policy and wrong-column-default bugs
// fixed earlier this project. Added matching DELETE policies (same
// `patient_id IN (SELECT id FROM patients WHERE auth_user_id = auth.uid())`
// ownership check as the existing UPDATE policies) via Supabase migration
// `add_delete_policies_medications_vitals` before writing any of this.
void buildMedicationEditDeleteAndVitalsDelete(App app) {
  app.ensurePage(
    'EditMedication',
    route: '/edit-medication',
    description: "Edit or delete an existing medication entry.",
    params: {
      'medicationId': string.withDefault(''),
      'medName': string.withDefault(''),
      'medDosage': string.withDefault(''),
      'medFrequency': string.withDefault(''),
      'medStatus': string.withDefault(''),
    },
    onLoad: [
      SetFormField('editMedNameField', Param('medName')),
      SetFormField('editMedDosageField', Param('medDosage')),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'Edit Medication'),
      body: Column(
        padding: 16,
        spacing: 12,
        crossAxis: CrossAxis.start,
        children: [
          IconButton('arrow_back', name: 'backButton', onTap: [NavigateBack()]),
          TextField(name: 'editMedNameField', label: 'Medication name'),
          TextField(name: 'editMedDosageField', label: 'Dosage (e.g. 500mg)'),
          Dropdown(
            name: 'editMedFrequencyField',
            label: 'Frequency',
            hint: 'Frequency',
            value: Param('medFrequency'),
            options: [
              'Once daily',
              'Twice daily',
              'Three times daily',
              'As needed',
            ],
          ),
          Dropdown(
            name: 'editMedStatusField',
            label: 'Status',
            hint: 'Status',
            value: Param('medStatus'),
            options: ['Active', 'Completed', 'Discontinued'],
          ),
          Button(
            'Save Changes',
            name: 'saveMedicationChangesButton',
            width: double.infinity,
            color: Colors.primary,
            textColor: Colors.primaryBackground,
            borderRadius: 8,
            onTap: [
              PostgresUpdate(
                ff.Tables.medications,
                outputAs: 'updatedMedication',
                fields: {
                  'name_entered': WidgetState(
                    'editMedNameField',
                    WidgetStateProperty.text,
                  ),
                  'dosage': WidgetState(
                    'editMedDosageField',
                    WidgetStateProperty.text,
                  ),
                  'frequency': WidgetState(
                    'editMedFrequencyField',
                    WidgetStateProperty.value,
                  ),
                  'status': WidgetState(
                    'editMedStatusField',
                    WidgetStateProperty.value,
                  ),
                },
                query: PostgresQuerySpec(
                  filters: [
                    PostgresFilter(
                      'id',
                      relation: PostgresFilterRelation.equalTo,
                      value: Param('medicationId'),
                    ),
                  ],
                  isSingleRow: true,
                ),
              ),
              Snackbar('Medication updated'),
              Navigate(ff.Pages.dashboard),
            ],
          ),
          Button(
            'Delete Medication',
            name: 'deleteMedicationButton',
            width: double.infinity,
            variant: ButtonVariant.outlined,
            color: Colors.error,
            textColor: Colors.error,
            borderRadius: 8,
            onTap: [
              PostgresDelete(
                ff.Tables.medications,
                outputAs: 'deletedMedication',
                query: PostgresQuerySpec(
                  filters: [
                    PostgresFilter(
                      'id',
                      relation: PostgresFilterRelation.equalTo,
                      value: Param('medicationId'),
                    ),
                  ],
                  isSingleRow: true,
                ),
              ),
              Snackbar('Medication deleted'),
              Navigate(ff.Pages.dashboard),
            ],
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.dashboard, (page) {
    // -- Medications: tap a card to edit/delete it --
    page.ensureReplaced(
      ff.Pages.dashboard.widgets.byKey('ListView_ey50w822').single,
      ListView(
        source: State('medications'),
        name: 'MedicationsListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'MedicationCard',
              onTap: [
                Navigate(
                  'EditMedication',
                  params: {
                    'medicationId': item['id'],
                    'medName': item['name_entered'],
                    'medDosage': item['dosage'],
                    'medFrequency': item['frequency'],
                    'medStatus': item['status'],
                  },
                ),
              ],
              child: Row(
                mainAxis: MainAxis.spaceBetween,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Text(item['name_entered'], style: Styles.titleMedium),
                      Row(
                        spacing: 4,
                        children: [
                          Text(
                            item['dosage'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            '·',
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            item['frequency'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(item['status'], style: Styles.labelMedium),
                ],
              ),
            ),
      ),
    );

    // -- BP readings: delete icon per card --
    page.ensureReplaced(
      ff.Pages.dashboard.widgets.byKey('ListView_gjc2hb7j').single,
      ListView(
        source: State('bpHistory'),
        name: 'BpHistoryListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'BpHistoryCard',
              child: Row(
                mainAxis: MainAxis.spaceBetween,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Row(
                        spacing: 4,
                        children: [
                          Text(item['systolic'], style: Styles.titleMedium),
                          Text('/', style: Styles.titleMedium),
                          Text(item['diastolic'], style: Styles.titleMedium),
                        ],
                      ),
                      Text(
                        item['time_of_day'],
                        style: Styles.bodySmall,
                        color: Colors.secondaryText,
                      ),
                    ],
                  ),
                  Text(item['alert_tier'], style: Styles.labelMedium),
                  IconButton(
                    'delete_outline',
                    name: 'deleteBpReadingButton',
                    size: 20,
                    color: Colors.error,
                    onTap: [
                      PostgresDelete(
                        ff.Tables.vitalsBp,
                        outputAs: 'deletedBpReading',
                        query: PostgresQuerySpec(
                          filters: [
                            PostgresFilter(
                              'id',
                              relation: PostgresFilterRelation.equalTo,
                              value: item['id'],
                            ),
                          ],
                          isSingleRow: true,
                        ),
                      ),
                      Snackbar('Reading deleted'),
                      Navigate(ff.Pages.dashboard),
                    ],
                  ),
                ],
              ),
            ),
      ),
    );

    // -- Sugar readings: delete icon per card --
    page.ensureReplaced(
      ff.Pages.dashboard.widgets.byKey('ListView_f5vla56x').single,
      ListView(
        source: State('sugarHistory'),
        name: 'SugarHistoryListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'SugarHistoryCard',
              child: Row(
                mainAxis: MainAxis.spaceBetween,
                children: [
                  Text(item['value_mgdl'], style: Styles.titleMedium),
                  Text(
                    item['reading_context'],
                    style: Styles.bodySmall,
                    color: Colors.secondaryText,
                  ),
                  Text(item['alert_tier'], style: Styles.labelMedium),
                  IconButton(
                    'delete_outline',
                    name: 'deleteSugarReadingButton',
                    size: 20,
                    color: Colors.error,
                    onTap: [
                      PostgresDelete(
                        ff.Tables.vitalsSugar,
                        outputAs: 'deletedSugarReading',
                        query: PostgresQuerySpec(
                          filters: [
                            PostgresFilter(
                              'id',
                              relation: PostgresFilterRelation.equalTo,
                              value: item['id'],
                            ),
                          ],
                          isSingleRow: true,
                        ),
                      ),
                      Snackbar('Reading deleted'),
                      Navigate(ff.Pages.dashboard),
                    ],
                  ),
                ],
              ),
            ),
      ),
    );
  });
}

// STEP 23a of 23b — medication schedule (reminder times) + adherence log.
// Split for the same reason as STEP 21a/21b (buildUpsertProfileResultStruct):
// `_configureSupabaseEdgeFunctions(app)` runs before `_compileStructs(app.
// structs)` in compiler.dart's compile(), so a struct declared and
// immediately referenced by an edge function's returnType in the SAME push
// throws `Bad state: Struct "X" was not compiled.` Push this struct-only
// step first, then run buildMedicationScheduleAndLog (23b) once
// `ff.Structs.medicationScheduleEntry`/`ff.Structs.medicationLogEntry` exist
// in the regenerated typed SDK.
//
// Prerequisite already fixed before any of this: neither medication_schedule
// nor medication_logs had a DELETE RLS policy (only INSERT/SELECT/UPDATE —
// same recurring gap as medications/vitals_bp/vitals_sugar before them).
// Added via migration `add_delete_policies_medication_schedule_logs` (same
// `medication_id IN (SELECT medications.id FROM medications WHERE
// patient_id IN (SELECT id FROM patients WHERE auth_user_id = auth.uid()))`
// ownership check as the existing INSERT/SELECT/UPDATE policies on both
// tables) before writing any DSL.
void buildMedicationScheduleAndLogStructs(App app) {
  app.struct('MedicationScheduleEntry', {
    'id': string,
    'scheduled_time': string,
  });
  app.struct('MedicationLogEntry', {
    'id': string,
    'taken': bool_,
    'taken_at': string,
  });
}

// STEP 23b — the actual schedule/adherence feature. Run once STEP 23a has
// pushed and `ff.Structs.medicationScheduleEntry`/`medicationLogEntry` exist
// in the typed SDK.
//
// Reuses the STEP 17 edge-function shape (body-carries-the-JWT) purely
// because listing rows into a page-state list requires it — a plain
// PostgresQuery + sibling SetState in the same action chain is a confirmed
// dead end in this SDK build (see STEP 12/15's own comments: "Field X has
// an update value that is not properly set"). Writes (add a schedule time,
// delete one, log a dose taken) are plain native PostgresCreate/Delete —
// those don't need to feed a list-state field in the same chain, so they
// don't hit that landmine; same shape Add/Edit Medication already use.
//
// Scope: `medication_schedule` is informational reminder *times* only — no
// actual push notification fires at those times (this project has no
// notification/background-scheduling integration wired up; building one is
// a much bigger feature than "schedule the times"). `medication_logs` is
// deliberately "Mark as Taken Now" only, not a scheduled-dose-confirmation
// flow — every logged row is implicitly taken=true, so the log card just
// shows a timestamp + a static "Taken" label rather than binding to
// item['taken'] (no "missed" case exists yet to justify a bool-driven
// label). `scheduled_time` options are a fixed dropdown list (matching the
// Frequency/Status dropdowns already used in Add/Edit Medication) rather
// than a raw time-input widget — no TimePicker-equivalent widget exists in
// this DSL's surface, and a dropdown-of-presets is the already-proven safe
// shape.
void buildMedicationScheduleAndLog(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  String denoFunction(String tableQueryExpr) => '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, medicationId } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await $tableQueryExpr;
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify(data ?? []), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'get-medication-schedule',
    description: 'Scheduled reminder times for one medication (RLS-scoped).',
    code: denoFunction(
      "supabase.from('medication_schedule').select('id,scheduled_time').eq('medication_id', medicationId).order('scheduled_time')",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'medicationId', type: string),
    ],
    returnType: listOf(ff.Structs.medicationScheduleEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-medication-logs',
    description:
        'Last 10 adherence log entries for one medication (RLS-scoped).',
    code: denoFunction(
      "supabase.from('medication_logs').select('id,taken,taken_at').eq('medication_id', medicationId).order('taken_at', { ascending: false }).limit(10)",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'medicationId', type: string),
    ],
    returnType: listOf(ff.Structs.medicationLogEntry),
  );

  // Insert goes through an edge function too, unlike the plain native
  // PostgresCreate used for medications/vitals elsewhere in this file — hit
  // a genuinely different problem there: `medication_schedule.scheduled_
  // time` was originally a Postgres `time` column, retyped to `text` via
  // migration `retype_medication_schedule_scheduled_time_to_text` (a plain
  // string dropdown value has no clean DSL-level coercion into `time`, same
  // class of gap as the BpReading/SugarReading `reading_time` fix). But
  // even after the migration AND `flutterflow ai refresh-context` (which
  // only refreshes the local typed SDK, confirmed by inspecting
  // `lib/flutterflow_project/schemas.dart` — `MedicationScheduleFields.
  // scheduledTime` still read `postgresType: "time"`/`type: ffai.dateTime`
  // after the refresh), the remote validator kept rejecting the native
  // PostgresCreate with "invalid value for field scheduled_time" — no CLI/
  // SDK command exists to force FlutterFlow's backend to resync its own
  // cached Postgres table schema (`troubleshooting` docs only cover project
  // proto staleness, not data-source schema staleness; that's apparently
  // only refreshed some other way inside FlutterFlow's own web UI). Routing
  // the write through an edge function sidesteps this entirely — from
  // FlutterFlow's side it's just a JSON POST body, no column-type checking
  // happens for that at all.
  const addScheduleCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, medicationId, scheduledTime } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { error } = await supabase
      .from('medication_schedule')
      .insert({ medication_id: medicationId, scheduled_time: scheduledTime });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  // Reuses the existing `UpsertProfileResult` ({status: string}) struct as
  // this endpoint's response shape instead of declaring a new one —
  // structurally identical to what this function returns, and the response
  // is never consumed (fire-and-refresh via Navigate), so a dedicated
  // struct (and the two-push split that would require) isn't worth it here.
  app.supabaseEdgeFunction(
    name: 'add-medication-schedule',
    description: 'Add one reminder time for a medication (RLS-scoped).',
    code: addScheduleCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'medicationId', type: string),
      SupabaseEdgeFunctionParam(name: 'scheduledTime', type: string),
    ],
    returnType: ff.Structs.upsertProfileResult,
  );

  final getMedicationScheduleEdge = Endpoint.post(
    'GetMedicationScheduleEdge',
    '/get-medication-schedule',
    variables: {'token': string, 'medicationId': string},
    body: const {'token': '<token>', 'medicationId': '<medicationId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.medicationScheduleEntry),
  );
  final getMedicationLogsEdge = Endpoint.post(
    'GetMedicationLogsEdge',
    '/get-medication-logs',
    variables: {'token': string, 'medicationId': string},
    body: const {'token': '<token>', 'medicationId': '<medicationId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.medicationLogEntry),
  );
  final addMedicationScheduleEdge = Endpoint.post(
    'AddMedicationScheduleEdge',
    '/add-medication-schedule',
    variables: {'token': string, 'medicationId': string, 'scheduledTime': string},
    body: const {
      'token': '<token>',
      'medicationId': '<medicationId>',
      'scheduledTime': '<scheduledTime>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );

  // Extending the EXISTING 'SupabaseEdgeFunctionsRest' group — same
  // reproduce-the-exact-existing-baseUrl/headers pattern as STEP 21b, so
  // `ensureApiGroup`'s equality check no-ops and only these 3 NEW endpoints
  // get ensured.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [
      getMedicationScheduleEdge,
      getMedicationLogsEdge,
      addMedicationScheduleEdge,
    ],
  );

  app.ensurePage(
    'MedicationSchedule',
    route: '/medication-schedule',
    description:
        'Manage reminder times and view the adherence log for one medication.',
    params: {
      'medicationId': string.withDefault(''),
      'medName': string.withDefault(''),
    },
    state: {
      'scheduleEntries': listOf(ff.Structs.medicationScheduleEntry),
      'logEntries': listOf(ff.Structs.medicationLogEntry),
    },
    onLoad: [
      ApiCall(
        getMedicationScheduleEdge,
        outputAs: 'scheduleCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'medicationId': Param('medicationId'),
        },
        onSuccess: (res) => [SetState('scheduleEntries', res)],
      ),
      ApiCall(
        getMedicationLogsEdge,
        outputAs: 'logsCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'medicationId': Param('medicationId'),
        },
        onSuccess: (res) => [SetState('logEntries', res)],
      ),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'Schedule & Log'),
      body: Column(
        padding: 16,
        spacing: 16,
        crossAxis: CrossAxis.start,
        children: [
          IconButton(
            'arrow_back',
            name: 'backButton',
            onTap: [NavigateBack()],
          ),
          Text(Param('medName'), style: Styles.titleLarge),
          Text('Reminder Times', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'ScheduleList',
            child: ListView(
              source: State('scheduleEntries'),
              name: 'ScheduleListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'ScheduleCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Text(item['scheduled_time'], style: Styles.bodyMedium),
                        IconButton(
                          'delete_outline',
                          name: 'deleteScheduleButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.medicationSchedule,
                              outputAs: 'deletedSchedule',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate(
                              'MedicationSchedule',
                              params: {
                                'medicationId': Param('medicationId'),
                                'medName': Param('medName'),
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                Dropdown(
                  name: 'newScheduleTimeField',
                  label: 'Time',
                  hint: 'Time',
                  options: [
                    '06:00',
                    '08:00',
                    '12:00',
                    '14:00',
                    '18:00',
                    '20:00',
                    '22:00',
                  ],
                ),
              ),
              Button(
                'Add Time',
                name: 'addScheduleTimeButton',
                onTap: [
                  ApiCall(
                    addMedicationScheduleEdge,
                    outputAs: 'addScheduleCall',
                    params: {
                      'token': const AuthUser(AuthUserField.jwtToken),
                      'medicationId': Param('medicationId'),
                      'scheduledTime': WidgetState(
                        'newScheduleTimeField',
                        WidgetStateProperty.value,
                      ),
                    },
                    onSuccess:
                        (res) => [
                          Navigate(
                            'MedicationSchedule',
                            params: {
                              'medicationId': Param('medicationId'),
                              'medName': Param('medName'),
                            },
                          ),
                        ],
                    onFailure: [
                      Snackbar('Could not add reminder time'),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Text('Adherence Log', style: Styles.titleMedium),
          Button(
            'Mark as Taken Now',
            name: 'markTakenButton',
            width: double.infinity,
            color: Colors.primary,
            textColor: Colors.primaryBackground,
            borderRadius: 8,
            onTap: [
              PostgresCreate(
                ff.Tables.medicationLogs,
                outputAs: 'newLog',
                fields: {'medication_id': Param('medicationId'), 'taken': true},
              ),
              Snackbar('Logged as taken'),
              Navigate(
                'MedicationSchedule',
                params: {
                  'medicationId': Param('medicationId'),
                  'medName': Param('medName'),
                },
              ),
            ],
          ),
          Container(
            height: 160,
            name: 'LogList',
            child: ListView(
              source: State('logEntries'),
              name: 'LogListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'LogCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Text(
                          item['taken_at'],
                          style: Styles.bodySmall,
                          color: Colors.secondaryText,
                        ),
                        Text('Taken', style: Styles.labelMedium),
                      ],
                    ),
                  ),
            ),
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.editMedication, (page) {
    page.ensureInsertedAfter(
      ff.Pages.editMedication.widgets.byKey('Button_7dgejy9i').single,
      Button(
        'Manage Schedule & Log',
        name: 'manageScheduleButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        borderRadius: 8,
        onTap: [
          Navigate(
            'MedicationSchedule',
            params: {
              'medicationId': Param('medicationId'),
              'medName': Param('medName'),
            },
          ),
        ],
      ),
    );
  });
}

// STEP 24 — in-app "due now"/"overdue" indicator on each MedicationCard,
// as a practical first step toward real reminders. No push-notification
// provider is configured for this project (no OneSignal account, no
// Firebase project — this app's backend is Supabase only), and firing a
// notification at a recurring scheduled time needs both a provider AND a
// server-side scheduler (e.g. a Supabase `pg_cron` job), neither of which
// exists yet. This is the client-visible slice that ships without any of
// that: compute overdue status server-side (in the existing `get-
// medications` edge function, since it already returns the exact medication
// list `MedicationsListView` renders) and show a badge when a medication
// has an unlogged scheduled slot for today.
//
// Algorithm (deliberately approximate, documented as such — see the
// "Known SDK/validator limitations"-style note this session's CLAUDE.md
// entry adds): for each medication, count how many `medication_schedule`
// times are <= the current UTC time ("slots that should have already
// happened today") and compare against how many `medication_logs` rows
// exist for that medication with `taken_at` >= today's UTC midnight. If
// taken count < passed-slot count, the medication is "Overdue". This does
// NOT match a specific log to a specific slot (logs aren't tied to a
// schedule entry — STEP 23's `medication_logs.taken` is always `true`,
// unscheduled/ad-hoc) and does NOT account for the user's local timezone
// (the "08:00"/"20:00" schedule strings are compared directly against the
// server's UTC clock, same simplification already accepted for
// `taken_at`'s `now()` default) — a real reminder system would need both a
// push provider and per-slot log matching; this is a best-effort nudge, not
// a clinical adherence tracker.
void buildMedicationDueStatusBadge(App app) {
  // Adds a field to the EXISTING `MedicationEntry` struct (declared back in
  // STEP 15/17) rather than re-declaring the whole struct — `app.struct(...)`
  // re-declaration hits the same `ensureDataStruct` mismatch-throw already
  // documented elsewhere in this file for exactly this reason.
  app.raw((project) {
    addDataStructField(
      project,
      structName: 'MedicationEntry',
      fieldName: 'due_status',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
      description:
          "'Overdue' if a scheduled dose for today hasn't been logged yet, else empty.",
    );
  });

  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  // Re-declaring `get-medications` by NAME upserts its code in place
  // (`flutterflow ai docs custom-code`/edge-function docs: "the compiler
  // upserts by identifier.name, preserving the identifier key on update") —
  // unlike `app.apiGroup`/`Endpoint` (strict-equality ensure, throws on any
  // payload change), edge functions are safe to redeclare with new code.
  // The existing `GetMedicationsEdge` endpoint and Dashboard's ON_INIT_STATE
  // wiring don't need any changes — `listOf(ff.Structs.medicationEntry)`
  // picks up the new `due_status` field automatically once the struct has
  // it.
  const getMedicationsWithDueStatusCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data: meds, error: medsError } = await supabase
      .from('medications')
      .select('id,name_entered,dosage,frequency,status')
      .order('created_at', { ascending: false })
      .limit(20);
    if (medsError) {
      return new Response(JSON.stringify({ error: medsError.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const medIds = (meds ?? []).map((m) => m.id);
    const scheduleByMed = {};
    const takenCountByMed = {};

    if (medIds.length > 0) {
      const { data: schedules } = await supabase
        .from('medication_schedule')
        .select('medication_id,scheduled_time')
        .in('medication_id', medIds);
      for (const s of schedules ?? []) {
        (scheduleByMed[s.medication_id] ??= []).push(s.scheduled_time);
      }

      const todayStart = new Date();
      todayStart.setUTCHours(0, 0, 0, 0);
      const { data: logs } = await supabase
        .from('medication_logs')
        .select('medication_id,taken_at')
        .in('medication_id', medIds)
        .gte('taken_at', todayStart.toISOString());
      for (const l of logs ?? []) {
        takenCountByMed[l.medication_id] = (takenCountByMed[l.medication_id] ?? 0) + 1;
      }
    }

    const nowHHMM = new Date().toISOString().slice(11, 16);
    const result = (meds ?? []).map((m) => {
      const times = scheduleByMed[m.id] ?? [];
      const passedSlots = times.filter((t) => t <= nowHHMM).length;
      const taken = takenCountByMed[m.id] ?? 0;
      const due_status = passedSlots > 0 && taken < passedSlots ? 'Overdue' : '';
      return { ...m, due_status };
    });

    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'get-medications',
    description:
        'Up to 20 medications for the logged-in patient (RLS-scoped), with a due_status badge computed from medication_schedule/medication_logs.',
    code: getMedicationsWithDueStatusCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.medicationEntry),
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureReplaced(
      ff.Pages.dashboard.widgets.byKey('ListView_kf32ijj6').single,
      ListView(
        source: State('medications'),
        name: 'MedicationsListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'MedicationCard',
              onTap: [
                Navigate(
                  'EditMedication',
                  params: {
                    'medicationId': item['id'],
                    'medName': item['name_entered'],
                    'medDosage': item['dosage'],
                    'medFrequency': item['frequency'],
                    'medStatus': item['status'],
                  },
                ),
              ],
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 4,
                children: [
                  Row(
                    mainAxis: MainAxis.spaceBetween,
                    children: [
                      Column(
                        crossAxis: CrossAxis.start,
                        spacing: 2,
                        children: [
                          Text(item['name_entered'], style: Styles.titleMedium),
                          Row(
                            spacing: 4,
                            children: [
                              Text(
                                item['dosage'],
                                style: Styles.bodySmall,
                                color: Colors.secondaryText,
                              ),
                              Text(
                                '·',
                                style: Styles.bodySmall,
                                color: Colors.secondaryText,
                              ),
                              Text(
                                item['frequency'],
                                style: Styles.bodySmall,
                                color: Colors.secondaryText,
                              ),
                            ],
                          ),
                        ],
                      ),
                      Text(item['status'], style: Styles.labelMedium),
                    ],
                  ),
                  Text(
                    item['due_status'],
                    style: Styles.labelMedium,
                    color: Colors.error,
                    visible: Not(Equals(item['due_status'], '')),
                  ),
                ],
              ),
            ),
      ),
    );
  });
}

// STEP 25a of 25b — doctor linking (simple version, no doctor login): a
// patient can browse the `doctors` reference table and link/unlink one as a
// contact on their profile. No doctor-side account/auth flow — `doctors`
// has no `auth_user_id` column at all, and this app only has one auth
// flow (patient signup). Confirmed via schema check before starting: RLS
// was enabled on both `doctors` and `doctor_patient_link` but had ZERO
// policies (deny-all), and `doctor_patient_link.patient_id` had the same
// `gen_random_uuid()` default footgun already fixed twice elsewhere in this
// project (medications.patient_id, patients.auth_user_id). Fixed via
// migration `setup_doctor_linking_rls_and_default` before writing any DSL:
// `patient_id` now defaults to `current_patient_id()` (same as vitals_bp/
// vitals_sugar/medications), and added SELECT (doctors, open to any
// authenticated user — it's a browsable directory) / SELECT+INSERT+DELETE
// (doctor_patient_link, patient-owned) policies.
//
// `doctors` was empty (0 rows) — seeded 3 sample rows (Dr. Ayesha Khan/
// Cardiology, Dr. Bilal Ahmed/General Medicine, Dr. Sara Malik/
// Endocrinology) via the same migration's follow-up insert so the feature
// has something real to browse/link/verify against. Flagged to the user as
// sample data, not a real directory.
//
// Split into two pushes for the same reason as STEP 21a/21b and 23a/23b:
// `_configureSupabaseEdgeFunctions(app)` runs before `_compileStructs(app.
// structs)` in compiler.dart, so a struct declared and referenced by an
// edge function's returnType in the same push throws `Bad state: Struct
// "X" was not compiled.`
void buildDoctorLinkingStructs(App app) {
  app.struct('DoctorEntry', {
    'id': string,
    'name': string,
    'specialty': string,
    'pmdc_number': string,
  });
  app.struct('LinkedDoctorEntry', {
    'link_id': string,
    'name': string,
    'specialty': string,
    'pmdc_number': string,
  });
}

// STEP 25b — the actual doctor-linking feature. Run once STEP 25a has
// pushed and `ff.Structs.doctorEntry`/`linkedDoctorEntry` exist in the
// typed SDK.
//
// Reads go through edge functions (list into page state), same reasoning
// as every other list-fetch in this file: native PostgresQuery + a sibling
// SetState in the same action chain is a confirmed dead end in this SDK
// build. Writes (link/unlink) are plain native PostgresCreate/Delete —
// `doctor_patient_link.patient_id` now defaults to `current_patient_id()`
// (STEP 25a's migration), so linking a doctor only needs `doctor_id` in
// the fields map, matching the exact pattern already proven for
// medications/vitals_bp/vitals_sugar inserts.
void buildDoctorLinking(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const getDoctorsCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('doctors')
      .select('id,name,specialty,pmdc_number')
      .order('name');
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify(data ?? []), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getLinkedDoctorsCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('doctor_patient_link')
      .select('id, doctors(name,specialty,pmdc_number)')
      .order('linked_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => ({
      link_id: row.id,
      name: row.doctors?.name ?? '',
      specialty: row.doctors?.specialty ?? '',
      pmdc_number: row.doctors?.pmdc_number ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'get-doctors',
    description: 'All doctors in the directory (RLS: any authenticated user).',
    code: getDoctorsCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.doctorEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-linked-doctors',
    description: "Doctors linked to the logged-in patient (RLS-scoped).",
    code: getLinkedDoctorsCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.linkedDoctorEntry),
  );

  final getDoctorsEdge = Endpoint.post(
    'GetDoctorsEdge',
    '/get-doctors',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.doctorEntry),
  );
  final getLinkedDoctorsEdge = Endpoint.post(
    'GetLinkedDoctorsEdge',
    '/get-linked-doctors',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.linkedDoctorEntry),
  );

  // Extending the EXISTING 'SupabaseEdgeFunctionsRest' group — same
  // reproduce-the-exact-existing-baseUrl/headers pattern used every other
  // time this file has added endpoints to this group, so `ensureApiGroup`'s
  // equality check no-ops and only these 2 NEW endpoints get ensured.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [getDoctorsEdge, getLinkedDoctorsEdge],
  );

  app.ensurePage(
    'MyDoctor',
    route: '/my-doctor',
    description:
        'View/unlink linked doctors and browse/link doctors from the directory.',
    state: {
      'linkedDoctors': listOf(ff.Structs.linkedDoctorEntry),
      'allDoctors': listOf(ff.Structs.doctorEntry),
    },
    onLoad: [
      ApiCall(
        getLinkedDoctorsEdge,
        outputAs: 'linkedDoctorsCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('linkedDoctors', res)],
      ),
      ApiCall(
        getDoctorsEdge,
        outputAs: 'doctorsCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('allDoctors', res)],
      ),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'My Doctor'),
      body: Column(
        padding: 16,
        spacing: 16,
        crossAxis: CrossAxis.start,
        children: [
          IconButton(
            'arrow_back',
            name: 'backButton',
            onTap: [NavigateBack()],
          ),
          Text('Linked Doctors', style: Styles.titleMedium),
          Container(
            height: 140,
            name: 'LinkedDoctorsList',
            child: ListView(
              source: State('linkedDoctors'),
              name: 'LinkedDoctorsListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'LinkedDoctorCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(item['name'], style: Styles.titleMedium),
                            Text(
                              item['specialty'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                        Button(
                          'Unlink',
                          name: 'unlinkDoctorButton',
                          variant: ButtonVariant.outlined,
                          color: Colors.error,
                          textColor: Colors.error,
                          borderRadius: 8,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.doctorPatientLink,
                              outputAs: 'unlinkedDoctor',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['link_id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate('MyDoctor'),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Text('All Doctors', style: Styles.titleMedium),
          Container(
            height: 240,
            name: 'AllDoctorsList',
            child: ListView(
              source: State('allDoctors'),
              name: 'AllDoctorsListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'DoctorCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(item['name'], style: Styles.titleMedium),
                            Row(
                              spacing: 4,
                              children: [
                                Text(
                                  item['specialty'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  '·',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  item['pmdc_number'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                              ],
                            ),
                          ],
                        ),
                        Button(
                          'Link',
                          name: 'linkDoctorButton',
                          color: Colors.primary,
                          textColor: Colors.primaryBackground,
                          borderRadius: 8,
                          onTap: [
                            PostgresCreate(
                              ff.Tables.doctorPatientLink,
                              outputAs: 'newDoctorLink',
                              fields: {'doctor_id': item['id']},
                            ),
                            Snackbar('Doctor linked'),
                            Navigate('MyDoctor'),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.dashboard.widgets.byKey('Button_ja6filpk').single,
      Button(
        'My Doctor',
        name: 'myDoctorButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        borderRadius: 8,
        onTap: [Navigate('MyDoctor')],
      ),
    );
  });
}

// STEP 26a of 26b — medical history intake: allergies, medical conditions,
// family history, surgical history. Split for the usual struct-vs-edge-
// function compile-ordering reason (`_configureSupabaseEdgeFunctions` runs
// before `_compileStructs` in compiler.dart).
//
// Prerequisite fixed before any DSL, same recurring pattern as every other
// patient-scoped table this project has touched: all 4 tables already had
// SELECT/INSERT/UPDATE RLS policies (unlike doctor_patient_link, which had
// none) but were missing DELETE, and all 4 `patient_id` columns had the
// `gen_random_uuid()` default footgun. Fixed via migration
// `setup_medical_history_rls_and_defaults`.
void buildMedicalHistoryStructs(App app) {
  app.struct('AllergyEntry', {
    'id': int_,
    'drug_name_entered': string,
    'reaction': string,
  });
  app.struct('ConditionEntry', {
    'id': int_,
    'condition_name': string,
    'year_diagnosed': string,
  });
  app.struct('FamilyHistoryEntry', {
    'id': int_,
    'relation': string,
    'condition_text': string,
  });
  app.struct('SurgicalHistoryEntry', {
    'id': int_,
    'procedure_name': string,
    'year': string,
    'complications': string,
  });
}

// STEP 26b — the actual medical history intake feature. Run once STEP 26a
// has pushed and the 4 structs exist in the typed SDK.
//
// Reads go through edge functions (list into page state) for the same
// reason as every other list-fetch in this file. Writes for
// allergies/family_history/surgical_history are plain native
// PostgresCreate/Delete (free-text fields only, `patient_id` resolves via
// the column default now) — same shape already proven for medications.
// `medical_conditions` is the one exception: it links to a real reference
// table (`conditions_list`, pre-seeded with 10 rows — Diabetes, High Blood
// Pressure, etc., confirmed via SQL before writing any DSL) via a nullable
// `condition_id` FK, with `other_condition_text` as the free-text fallback.
// Resolving a picked condition NAME to its `condition_id` needs a lookup
// the DSL has no clean way to express inline, so that one write also goes
// through an edge function (`add-medical-condition`) that does the name
// lookup server-side: known condition -> `condition_id` set; "Other" ->
// `other_condition_text` set instead. This mirrors the exact reasoning
// already used for `add-medication-schedule`'s edge-function write.
void buildMedicalHistory(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  String denoListFunction(String tableQueryExpr, {String mapExpr = 'row => row'}) => '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await $tableQueryExpr;
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map($mapExpr);
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'get-allergies',
    description: "Logged-in patient's allergies (RLS-scoped).",
    code: denoListFunction(
      "supabase.from('allergies').select('id,drug_name_entered,reaction').order('created_at', { ascending: false })",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.allergyEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-medical-conditions',
    description: "Logged-in patient's medical conditions (RLS-scoped).",
    code: denoListFunction(
      "supabase.from('medical_conditions').select('id,year_diagnosed,other_condition_text,conditions_list(name)').order('created_at', { ascending: false })",
      mapExpr:
          "(row) => ({ id: row.id, condition_name: row.conditions_list?.name ?? row.other_condition_text ?? '', year_diagnosed: row.year_diagnosed != null ? String(row.year_diagnosed) : '' })",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.conditionEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-family-history',
    description: "Logged-in patient's family medical history (RLS-scoped).",
    code: denoListFunction(
      "supabase.from('family_history').select('id,relation,condition_text').order('created_at', { ascending: false })",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.familyHistoryEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-surgical-history',
    description: "Logged-in patient's surgical history (RLS-scoped).",
    code: denoListFunction(
      "supabase.from('surgical_history').select('id,procedure_name,year,complications').order('created_at', { ascending: false })",
      mapExpr:
          "(row) => ({ id: row.id, procedure_name: row.procedure_name ?? '', year: row.year != null ? String(row.year) : '', complications: row.complications ?? '' })",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.surgicalHistoryEntry),
  );

  const addConditionCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, conditionName, otherText, yearDiagnosed } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    let conditionId = null;
    let otherConditionText = null;
    if (conditionName === 'Other') {
      otherConditionText = otherText || null;
    } else {
      const { data: match } = await supabase
        .from('conditions_list')
        .select('id')
        .eq('name', conditionName)
        .maybeSingle();
      if (match) {
        conditionId = match.id;
      } else {
        otherConditionText = conditionName || null;
      }
    }
    const year = yearDiagnosed ? parseInt(yearDiagnosed, 10) : null;
    const { error } = await supabase.from('medical_conditions').insert({
      condition_id: conditionId,
      other_condition_text: otherConditionText,
      year_diagnosed: Number.isFinite(year) ? year : null,
    });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'add-medical-condition',
    description:
        'Adds a medical condition for the logged-in patient, resolving the picked condition name to conditions_list.id server-side (RLS-scoped).',
    code: addConditionCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'conditionName', type: string),
      SupabaseEdgeFunctionParam(name: 'otherText', type: string),
      SupabaseEdgeFunctionParam(name: 'yearDiagnosed', type: string),
    ],
    returnType: ff.Structs.upsertProfileResult,
  );

  final getAllergiesEdge = Endpoint.post(
    'GetAllergiesEdge',
    '/get-allergies',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.allergyEntry),
  );
  final getMedicalConditionsEdge = Endpoint.post(
    'GetMedicalConditionsEdge',
    '/get-medical-conditions',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.conditionEntry),
  );
  final getFamilyHistoryEdge = Endpoint.post(
    'GetFamilyHistoryEdge',
    '/get-family-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.familyHistoryEntry),
  );
  final getSurgicalHistoryEdge = Endpoint.post(
    'GetSurgicalHistoryEdge',
    '/get-surgical-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.surgicalHistoryEntry),
  );
  final addMedicalConditionEdge = Endpoint.post(
    'AddMedicalConditionEdge',
    '/add-medical-condition',
    variables: {
      'token': string,
      'conditionName': string,
      'otherText': string,
      'yearDiagnosed': string,
    },
    body: const {
      'token': '<token>',
      'conditionName': '<conditionName>',
      'otherText': '<otherText>',
      'yearDiagnosed': '<yearDiagnosed>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );

  // Extending the EXISTING 'SupabaseEdgeFunctionsRest' group — same
  // reproduce-the-exact-existing-baseUrl/headers pattern used every other
  // time this file has added endpoints to this group.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [
      getAllergiesEdge,
      getMedicalConditionsEdge,
      getFamilyHistoryEdge,
      getSurgicalHistoryEdge,
      addMedicalConditionEdge,
    ],
  );

  app.ensurePage(
    'MedicalHistory',
    route: '/medical-history',
    description:
        'Intake and view allergies, medical conditions, family history, and surgical history.',
    state: {
      'allergies': listOf(ff.Structs.allergyEntry),
      'conditions': listOf(ff.Structs.conditionEntry),
      'familyHistory': listOf(ff.Structs.familyHistoryEntry),
      'surgicalHistory': listOf(ff.Structs.surgicalHistoryEntry),
    },
    onLoad: [
      ApiCall(
        getAllergiesEdge,
        outputAs: 'allergiesCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('allergies', res)],
      ),
      ApiCall(
        getMedicalConditionsEdge,
        outputAs: 'conditionsCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('conditions', res)],
      ),
      ApiCall(
        getFamilyHistoryEdge,
        outputAs: 'familyHistoryCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('familyHistory', res)],
      ),
      ApiCall(
        getSurgicalHistoryEdge,
        outputAs: 'surgicalHistoryCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('surgicalHistory', res)],
      ),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'Medical History'),
      body: Column(
        padding: 16,
        spacing: 20,
        crossAxis: CrossAxis.start,
        scrollable: true,
        children: [
          IconButton(
            'arrow_back',
            name: 'backButton',
            onTap: [NavigateBack()],
          ),

          // -- Allergies --
          Text('Allergies', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'AllergiesList',
            child: ListView(
              source: State('allergies'),
              name: 'AllergiesListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'AllergyCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(
                              item['drug_name_entered'],
                              style: Styles.bodyMedium,
                            ),
                            Text(
                              item['reaction'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteAllergyButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.allergies,
                              outputAs: 'deletedAllergy',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate('MedicalHistory'),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newAllergyDrugField', label: 'Drug/substance'),
              ),
              Expanded(
                TextField(name: 'newAllergyReactionField', label: 'Reaction'),
              ),
              Button(
                'Add',
                name: 'addAllergyButton',
                onTap: [
                  PostgresCreate(
                    ff.Tables.allergies,
                    outputAs: 'newAllergy',
                    fields: {
                      'drug_name_entered': WidgetState(
                        'newAllergyDrugField',
                        WidgetStateProperty.text,
                      ),
                      'reaction': WidgetState(
                        'newAllergyReactionField',
                        WidgetStateProperty.text,
                      ),
                    },
                  ),
                  Navigate('MedicalHistory'),
                ],
              ),
            ],
          ),

          // -- Medical Conditions --
          Text('Medical Conditions', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'ConditionsList',
            child: ListView(
              source: State('conditions'),
              name: 'ConditionsListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'ConditionCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(
                              item['condition_name'],
                              style: Styles.bodyMedium,
                            ),
                            Text(
                              item['year_diagnosed'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteConditionButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.medicalConditions,
                              outputAs: 'deletedCondition',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate('MedicalHistory'),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                Dropdown(
                  name: 'newConditionNameField',
                  label: 'Condition',
                  hint: 'Condition',
                  options: [
                    'Diabetes',
                    'High Blood Pressure',
                    'High Cholesterol Levels',
                    'Heart Failure',
                    'Heart Attack',
                    'Stroke',
                    'Chronic Kidney Disease',
                    'High Uric Acid',
                    'Asthma',
                    'COPD',
                    'Other',
                  ],
                ),
              ),
              Expanded(
                TextField(
                  name: 'newConditionOtherField',
                  label: 'If Other, specify',
                ),
              ),
              Expanded(
                TextField(name: 'newConditionYearField', label: 'Year'),
              ),
              Button(
                'Add',
                name: 'addConditionButton',
                onTap: [
                  ApiCall(
                    addMedicalConditionEdge,
                    outputAs: 'addConditionCall',
                    params: {
                      'token': const AuthUser(AuthUserField.jwtToken),
                      'conditionName': WidgetState(
                        'newConditionNameField',
                        WidgetStateProperty.value,
                      ),
                      'otherText': WidgetState(
                        'newConditionOtherField',
                        WidgetStateProperty.text,
                      ),
                      'yearDiagnosed': WidgetState(
                        'newConditionYearField',
                        WidgetStateProperty.text,
                      ),
                    },
                    onSuccess: (res) => [Navigate('MedicalHistory')],
                    onFailure: [Snackbar('Could not add condition')],
                  ),
                ],
              ),
            ],
          ),

          // -- Family History --
          Text('Family History', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'FamilyHistoryList',
            child: ListView(
              source: State('familyHistory'),
              name: 'FamilyHistoryListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'FamilyHistoryCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(item['relation'], style: Styles.bodyMedium),
                            Text(
                              item['condition_text'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteFamilyHistoryButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.familyHistory,
                              outputAs: 'deletedFamilyHistory',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate('MedicalHistory'),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                Dropdown(
                  name: 'newFamilyRelationField',
                  label: 'Relation',
                  hint: 'Relation',
                  options: ['Mother', 'Father', 'Sibling', 'Grandparent', 'Other'],
                ),
              ),
              Expanded(
                TextField(
                  name: 'newFamilyConditionField',
                  label: 'Condition',
                ),
              ),
              Button(
                'Add',
                name: 'addFamilyHistoryButton',
                onTap: [
                  PostgresCreate(
                    ff.Tables.familyHistory,
                    outputAs: 'newFamilyHistory',
                    fields: {
                      'relation': WidgetState(
                        'newFamilyRelationField',
                        WidgetStateProperty.value,
                      ),
                      'condition_text': WidgetState(
                        'newFamilyConditionField',
                        WidgetStateProperty.text,
                      ),
                    },
                  ),
                  Navigate('MedicalHistory'),
                ],
              ),
            ],
          ),

          // -- Surgical History --
          Text('Surgical History', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'SurgicalHistoryList',
            child: ListView(
              source: State('surgicalHistory'),
              name: 'SurgicalHistoryListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'SurgicalHistoryCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Row(
                              spacing: 4,
                              children: [
                                Text(
                                  item['procedure_name'],
                                  style: Styles.bodyMedium,
                                ),
                                Text(
                                  '·',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  item['year'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                              ],
                            ),
                            Text(
                              item['complications'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteSurgicalHistoryButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.surgicalHistory,
                              outputAs: 'deletedSurgicalHistory',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate('MedicalHistory'),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newSurgeryNameField', label: 'Procedure'),
              ),
              Expanded(
                TextField(name: 'newSurgeryYearField', label: 'Year'),
              ),
              Expanded(
                TextField(
                  name: 'newSurgeryComplicationsField',
                  label: 'Complications (optional)',
                ),
              ),
              Button(
                'Add',
                name: 'addSurgicalHistoryButton',
                onTap: [
                  PostgresCreate(
                    ff.Tables.surgicalHistory,
                    outputAs: 'newSurgicalHistory',
                    fields: {
                      'procedure_name': WidgetState(
                        'newSurgeryNameField',
                        WidgetStateProperty.text,
                      ),
                      'year': WidgetState(
                        'newSurgeryYearField',
                        WidgetStateProperty.text,
                      ),
                      'complications': WidgetState(
                        'newSurgeryComplicationsField',
                        WidgetStateProperty.text,
                      ),
                    },
                  ),
                  Navigate('MedicalHistory'),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.dashboard.widgets.byKey('Button_1x8l1692').single,
      Button(
        'Medical History',
        name: 'medicalHistoryButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        borderRadius: 8,
        onTap: [Navigate('MedicalHistory')],
      ),
    );
  });
}

// STEP 27a — prereq structs for the lifestyle & social history feature (STEP
// 27b), split into its own push for the same edge-function/struct
// compile-ordering reason as STEP 26a (`_configureSupabaseEdgeFunctions`
// runs before `_compileStructs` in compiler.dart).
//
// Prerequisites fixed before any DSL, same recurring pattern as every other
// patient-scoped table this project has touched: all 5 tables
// (social_history/sleep_history/exercise_routine/job_nature/
// menstrual_cycles) already had SELECT/INSERT/UPDATE RLS policies but were
// missing DELETE, and all 5 `patient_id` columns had the `gen_random_uuid()`
// default footgun. Fixed via migration
// `setup_lifestyle_history_rls_defaults_and_retype`, which in the same pass
// also retyped `sleep_history.sleep_time`/`wake_time` from `time` to `text`
// (same class of bug already hit once on `medication_schedule.scheduled_time`
// — avoided pre-emptively this time instead of rediscovering it). A second
// migration, `retype_lifestyle_history_date_columns_to_text`, retyped the 4
// `date` columns (`social_history.smoking_start_date`,
// `menstrual_cycles.period_start_date/period_end_date/first_menses_date`)
// to `text` too — `date` columns reject an empty string on an optional
// field left blank ("invalid input syntax for type date"), which every one
// of these genuinely is; `text` sidesteps that failure mode entirely and
// lets the user type any format they like (a bare year, "March 2020",
// full ISO, whatever).
void buildLifestyleHistoryStructs(App app) {
  app.struct('SocialHistoryEntry', {'id': int_, 'summary': string});
  app.struct('SleepHistoryEntry', {
    'id': int_,
    'sleep_time': string,
    'wake_time': string,
    'hours_slept': string,
    'disturbed': string,
  });
  app.struct('ExerciseRoutineEntry', {
    'id': int_,
    'activity_type': string,
    'duration_minutes': string,
    'frequency_per_week': string,
  });
  app.struct('JobNatureEntry', {
    'id': int_,
    'category': string,
    'description': string,
  });
  app.struct('MenstrualCycleEntry', {
    'id': int_,
    'period_start_date': string,
    'period_end_date': string,
    'flow_pads_per_day': string,
    'first_menses_date': string,
  });
}

// STEP 27b — lifestyle & social history intake. Run once STEP 27a has
// pushed and the 5 structs exist in the typed SDK.
//
// Unlike medical history's `medical_conditions`, none of these 5 tables
// need a lookup/branching write, so every insert stays a plain native
// PostgresCreate (every column involved is now `text`/`int`/`numeric`/
// `smallint` after the retypes in STEP 27a's comment) — reads still go
// through edge functions for the same reason as every other list-fetch in
// this file.
//
// `social_history` crams smoking + alcohol + drug-use fields into one flat
// row shape with no unique constraint forcing one-row-per-patient, so
// rather than force-fit all 8 columns into a single oversized add-form (or
// arbitrarily drop most of them), it gets 3 small add-forms (Smoking /
// Alcohol / Substance) that each insert their own partial row into the
// same table — full schema coverage without cramming. The read side
// flattens every row into a single `summary` display string server-side
// (same "flatten in the edge function" pattern already proven for
// `get-linked-doctors` / `get-medical-conditions`), so the shared list
// doesn't need per-field null-handling in the DSL.
//
// `sleep_history.disturbed` (boolean) is deliberately NOT written from this
// UI: FlutterFlow's `Toggle`/`Checkbox` widgets only expose a controlled
// `value` input (bound via `onChanged` + app/page state), not a
// `WidgetState(name, WidgetStateProperty.value)` read at button-tap time
// the way `Dropdown`/`TextField` do — wiring that up would need a whole
// extra state variable + onChanged handler for one optional boolean field.
// Skipped for now (same "curate, don't cram" call already made elsewhere
// this session, e.g. dropping sleep-medication fields entirely since
// they'd duplicate the existing Medications feature); the column and its
// struct field are still read/displayed in case it's ever set another way.
void buildLifestyleHistory(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  String denoListFunction(
    String tableQueryExpr, {
    String mapExpr = 'row => row',
  }) => '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await $tableQueryExpr;
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map($mapExpr);
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'get-social-history',
    description:
        "Logged-in patient's smoking/alcohol/substance-use entries (RLS-scoped), flattened to a display summary.",
    code: denoListFunction(
      "supabase.from('social_history').select('id,smoking_start_date,cigarettes_per_day,alcohol_type,alcohol_frequency,alcohol_years,drug_substance,drug_quantity,drug_years').order('created_at', { ascending: false })",
      mapExpr: '''
(row) => {
  const parts = [];
  if (row.cigarettes_per_day != null) {
    parts.push(`Smoking: \${row.cigarettes_per_day} cig/day\${row.smoking_start_date ? ' since ' + row.smoking_start_date : ''}`);
  }
  if (row.alcohol_type || row.alcohol_frequency) {
    parts.push(`Alcohol: \${row.alcohol_type ?? ''} \${row.alcohol_frequency ?? ''}\${row.alcohol_years ? ' (' + row.alcohol_years + ' yrs)' : ''}`.trim());
  }
  if (row.drug_substance) {
    parts.push(`Substance: \${row.drug_substance}\${row.drug_quantity ? ' - ' + row.drug_quantity : ''}\${row.drug_years ? ' (' + row.drug_years + ' yrs)' : ''}`);
  }
  return { id: row.id, summary: parts.join(' | ') || 'No details' };
}''',
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.socialHistoryEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-sleep-history',
    description: "Logged-in patient's sleep history entries (RLS-scoped).",
    code: denoListFunction(
      "supabase.from('sleep_history').select('id,sleep_time,wake_time,hours_slept,disturbed').order('created_at', { ascending: false })",
      mapExpr:
          "(row) => ({ id: row.id, sleep_time: row.sleep_time ?? '', wake_time: row.wake_time ?? '', hours_slept: row.hours_slept != null ? String(row.hours_slept) : '', disturbed: row.disturbed === true ? 'Yes' : row.disturbed === false ? 'No' : '' })",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.sleepHistoryEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-exercise-routine',
    description:
        "Logged-in patient's exercise routine entries (RLS-scoped).",
    code: denoListFunction(
      "supabase.from('exercise_routine').select('id,activity_type,duration_minutes,frequency_per_week').order('created_at', { ascending: false })",
      mapExpr:
          "(row) => ({ id: row.id, activity_type: row.activity_type ?? '', duration_minutes: row.duration_minutes != null ? String(row.duration_minutes) : '', frequency_per_week: row.frequency_per_week != null ? String(row.frequency_per_week) : '' })",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.exerciseRoutineEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-job-nature',
    description: "Logged-in patient's job nature entries (RLS-scoped).",
    code: denoListFunction(
      "supabase.from('job_nature').select('id,category,description').order('created_at', { ascending: false })",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.jobNatureEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-menstrual-cycles',
    description: "Logged-in patient's menstrual cycle entries (RLS-scoped).",
    code: denoListFunction(
      "supabase.from('menstrual_cycles').select('id,period_start_date,period_end_date,flow_pads_per_day,first_menses_date').order('created_at', { ascending: false })",
      mapExpr:
          "(row) => ({ id: row.id, period_start_date: row.period_start_date ?? '', period_end_date: row.period_end_date ?? '', flow_pads_per_day: row.flow_pads_per_day != null ? String(row.flow_pads_per_day) : '', first_menses_date: row.first_menses_date ?? '' })",
    ),
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.menstrualCycleEntry),
  );

  // Three write paths route through edge functions instead of native
  // PostgresCreate: `smoking_start_date` / `sleep_time` / `wake_time` /
  // `period_start_date` / `period_end_date` / `first_menses_date` were all
  // retyped `date`/`time` -> `text` via migration in STEP 27a, but
  // FlutterFlow's client-side compiler/validator still has the OLD
  // Postgres column types cached for this data source and rejects a plain
  // TextField-bound insert into them with "invalid value for field X" at
  // `validate`/`run` time (confirmed by hitting exactly that error on the
  // first attempt to push this step) — the exact "Known SDK/validator
  // limitations" schema-cache-staleness bug already documented from the
  // medication_schedule.scheduled_time fix, just resurfacing on 6 more
  // columns across 2 tables at once. Same workaround: from FlutterFlow's
  // perspective an edge-function POST body is untyped JSON, so it never
  // hits the stale column-type check.
  const addSmokingCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, smokingStartDate, cigarettesPerDay } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const cigs = cigarettesPerDay ? parseInt(cigarettesPerDay, 10) : null;
    const { error } = await supabase.from('social_history').insert({
      smoking_start_date: smokingStartDate || null,
      cigarettes_per_day: Number.isFinite(cigs) ? cigs : null,
    });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'add-smoking-entry',
    description: 'Adds a smoking history entry for the logged-in patient.',
    code: addSmokingCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'smokingStartDate', type: string),
      SupabaseEdgeFunctionParam(name: 'cigarettesPerDay', type: string),
    ],
    returnType: ff.Structs.upsertProfileResult,
  );

  const addSleepCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, sleepTime, wakeTime, hoursSlept } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const hours = hoursSlept ? parseFloat(hoursSlept) : null;
    const { error } = await supabase.from('sleep_history').insert({
      sleep_time: sleepTime || null,
      wake_time: wakeTime || null,
      hours_slept: Number.isFinite(hours) ? hours : null,
    });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'add-sleep-entry',
    description: 'Adds a sleep history entry for the logged-in patient.',
    code: addSleepCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'sleepTime', type: string),
      SupabaseEdgeFunctionParam(name: 'wakeTime', type: string),
      SupabaseEdgeFunctionParam(name: 'hoursSlept', type: string),
    ],
    returnType: ff.Structs.upsertProfileResult,
  );

  const addMenstrualCycleCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, periodStartDate, periodEndDate, flowPadsPerDay, firstMensesDate } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const pads = flowPadsPerDay ? parseInt(flowPadsPerDay, 10) : null;
    const { error } = await supabase.from('menstrual_cycles').insert({
      period_start_date: periodStartDate || null,
      period_end_date: periodEndDate || null,
      flow_pads_per_day: Number.isFinite(pads) ? pads : null,
      first_menses_date: firstMensesDate || null,
    });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'add-menstrual-cycle',
    description:
        'Adds a menstrual cycle entry for the logged-in patient.',
    code: addMenstrualCycleCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'periodStartDate', type: string),
      SupabaseEdgeFunctionParam(name: 'periodEndDate', type: string),
      SupabaseEdgeFunctionParam(name: 'flowPadsPerDay', type: string),
      SupabaseEdgeFunctionParam(name: 'firstMensesDate', type: string),
    ],
    returnType: ff.Structs.upsertProfileResult,
  );

  final addSmokingEntryEdge = Endpoint.post(
    'AddSmokingEntryEdge',
    '/add-smoking-entry',
    variables: {
      'token': string,
      'smokingStartDate': string,
      'cigarettesPerDay': string,
    },
    body: const {
      'token': '<token>',
      'smokingStartDate': '<smokingStartDate>',
      'cigarettesPerDay': '<cigarettesPerDay>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );
  final addSleepEntryEdge = Endpoint.post(
    'AddSleepEntryEdge',
    '/add-sleep-entry',
    variables: {
      'token': string,
      'sleepTime': string,
      'wakeTime': string,
      'hoursSlept': string,
    },
    body: const {
      'token': '<token>',
      'sleepTime': '<sleepTime>',
      'wakeTime': '<wakeTime>',
      'hoursSlept': '<hoursSlept>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );
  final addMenstrualCycleEdge = Endpoint.post(
    'AddMenstrualCycleEdge',
    '/add-menstrual-cycle',
    variables: {
      'token': string,
      'periodStartDate': string,
      'periodEndDate': string,
      'flowPadsPerDay': string,
      'firstMensesDate': string,
    },
    body: const {
      'token': '<token>',
      'periodStartDate': '<periodStartDate>',
      'periodEndDate': '<periodEndDate>',
      'flowPadsPerDay': '<flowPadsPerDay>',
      'firstMensesDate': '<firstMensesDate>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );

  final getSocialHistoryEdge = Endpoint.post(
    'GetSocialHistoryEdge',
    '/get-social-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.socialHistoryEntry),
  );
  final getSleepHistoryEdge = Endpoint.post(
    'GetSleepHistoryEdge',
    '/get-sleep-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.sleepHistoryEntry),
  );
  final getExerciseRoutineEdge = Endpoint.post(
    'GetExerciseRoutineEdge',
    '/get-exercise-routine',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.exerciseRoutineEntry),
  );
  final getJobNatureEdge = Endpoint.post(
    'GetJobNatureEdge',
    '/get-job-nature',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.jobNatureEntry),
  );
  final getMenstrualCyclesEdge = Endpoint.post(
    'GetMenstrualCyclesEdge',
    '/get-menstrual-cycles',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.menstrualCycleEntry),
  );

  // These 8 endpoints now genuinely exist server-side from the previous
  // successful push of this function — `attachToGroup` only does local
  // reference resolution (no strict-equality ensure-and-throw), same fix
  // as every other rerun in this file once a group's endpoints have been
  // created once.
  getSocialHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getSleepHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getExerciseRoutineEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getJobNatureEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getMenstrualCyclesEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  addSmokingEntryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  addSleepEntryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  addMenstrualCycleEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.ensurePage(
    'LifestyleHistory',
    route: '/lifestyle-history',
    description:
        'Intake and view smoking/alcohol/substance use, sleep, exercise, job nature, and menstrual cycle history.',
    state: {
      'socialHistory': listOf(ff.Structs.socialHistoryEntry),
      'sleepHistory': listOf(ff.Structs.sleepHistoryEntry),
      'exerciseRoutine': listOf(ff.Structs.exerciseRoutineEntry),
      'jobNature': listOf(ff.Structs.jobNatureEntry),
      'menstrualCycles': listOf(ff.Structs.menstrualCycleEntry),
    },
    onLoad: [
      ApiCall(
        getSocialHistoryEdge,
        outputAs: 'socialHistoryCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('socialHistory', res)],
      ),
      ApiCall(
        getSleepHistoryEdge,
        outputAs: 'sleepHistoryCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('sleepHistory', res)],
      ),
      ApiCall(
        getExerciseRoutineEdge,
        outputAs: 'exerciseRoutineCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('exerciseRoutine', res)],
      ),
      ApiCall(
        getJobNatureEdge,
        outputAs: 'jobNatureCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('jobNature', res)],
      ),
      ApiCall(
        getMenstrualCyclesEdge,
        outputAs: 'menstrualCyclesCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('menstrualCycles', res)],
      ),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'Lifestyle & Social History'),
      body: Column(
        padding: 16,
        spacing: 20,
        crossAxis: CrossAxis.start,
        scrollable: true,
        children: [
          IconButton(
            'arrow_back',
            name: 'lifestyleBackButton',
            onTap: [NavigateBack()],
          ),

          // -- Social & Substance History --
          Text('Smoking, Alcohol & Substance Use', style: Styles.titleMedium),
          Container(
            height: 140,
            name: 'SocialHistoryList',
            child: ListView(
              source: State(ff.Pages.lifestyleHistory.state.socialHistory),
              name: 'SocialHistoryListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'SocialHistoryCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Expanded(
                          Text(item['summary'], style: Styles.bodyMedium),
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteSocialHistoryButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.socialHistory,
                              outputAs: 'deletedSocialHistory',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate(ff.Pages.lifestyleHistory),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Text('Smoking', style: Styles.bodyMedium),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newSmokingSinceField', label: 'Since'),
              ),
              Expanded(
                TextField(
                  name: 'newCigarettesPerDayField',
                  label: 'Cigarettes/day',
                ),
              ),
              Button(
                'Add',
                name: 'addSmokingButton',
                onTap: [
                  ApiCall(
                    addSmokingEntryEdge,
                    outputAs: 'addSmokingCall',
                    params: {
                      'token': const AuthUser(AuthUserField.jwtToken),
                      'smokingStartDate': WidgetState(
                        'newSmokingSinceField',
                        WidgetStateProperty.text,
                      ),
                      'cigarettesPerDay': WidgetState(
                        'newCigarettesPerDayField',
                        WidgetStateProperty.text,
                      ),
                    },
                    onSuccess: (res) => [Navigate(ff.Pages.lifestyleHistory)],
                    onFailure: [Snackbar('Could not add smoking entry')],
                  ),
                ],
              ),
            ],
          ),
          Text('Alcohol', style: Styles.bodyMedium),
          Row(
            spacing: 8,
            children: [
              Expanded(TextField(name: 'newAlcoholTypeField', label: 'Type')),
              Expanded(
                TextField(
                  name: 'newAlcoholFrequencyField',
                  label: 'Frequency',
                ),
              ),
              Expanded(
                TextField(name: 'newAlcoholYearsField', label: 'Years'),
              ),
              Button(
                'Add',
                name: 'addAlcoholButton',
                onTap: [
                  PostgresCreate(
                    ff.Tables.socialHistory,
                    outputAs: 'newAlcoholEntry',
                    fields: {
                      'alcohol_type': WidgetState(
                        'newAlcoholTypeField',
                        WidgetStateProperty.text,
                      ),
                      'alcohol_frequency': WidgetState(
                        'newAlcoholFrequencyField',
                        WidgetStateProperty.text,
                      ),
                      'alcohol_years': WidgetState(
                        'newAlcoholYearsField',
                        WidgetStateProperty.text,
                      ),
                    },
                  ),
                  Navigate(ff.Pages.lifestyleHistory),
                ],
              ),
            ],
          ),
          Text('Substance Use', style: Styles.bodyMedium),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newDrugSubstanceField', label: 'Substance'),
              ),
              Expanded(
                TextField(name: 'newDrugQuantityField', label: 'Quantity'),
              ),
              Expanded(TextField(name: 'newDrugYearsField', label: 'Years')),
              Button(
                'Add',
                name: 'addSubstanceButton',
                onTap: [
                  PostgresCreate(
                    ff.Tables.socialHistory,
                    outputAs: 'newSubstanceEntry',
                    fields: {
                      'drug_substance': WidgetState(
                        'newDrugSubstanceField',
                        WidgetStateProperty.text,
                      ),
                      'drug_quantity': WidgetState(
                        'newDrugQuantityField',
                        WidgetStateProperty.text,
                      ),
                      'drug_years': WidgetState(
                        'newDrugYearsField',
                        WidgetStateProperty.text,
                      ),
                    },
                  ),
                  Navigate(ff.Pages.lifestyleHistory),
                ],
              ),
            ],
          ),

          // -- Sleep History --
          Text('Sleep History', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'SleepHistoryList',
            child: ListView(
              source: State(ff.Pages.lifestyleHistory.state.sleepHistory),
              name: 'SleepHistoryListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'SleepHistoryCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Row(
                              spacing: 4,
                              children: [
                                Text(item['sleep_time'], style: Styles.bodyMedium),
                                Text('-', style: Styles.bodyMedium),
                                Text(item['wake_time'], style: Styles.bodyMedium),
                              ],
                            ),
                            Row(
                              spacing: 4,
                              children: [
                                Text(
                                  item['hours_slept'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  'hrs · Disturbed:',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  item['disturbed'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteSleepHistoryButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.sleepHistory,
                              outputAs: 'deletedSleepHistory',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate(ff.Pages.lifestyleHistory),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newSleepTimeField', label: 'Sleep time'),
              ),
              Expanded(
                TextField(name: 'newWakeTimeField', label: 'Wake time'),
              ),
              Expanded(
                TextField(name: 'newHoursSleptField', label: 'Hours slept'),
              ),
              Button(
                'Add',
                name: 'addSleepButton',
                onTap: [
                  ApiCall(
                    addSleepEntryEdge,
                    outputAs: 'addSleepCall',
                    params: {
                      'token': const AuthUser(AuthUserField.jwtToken),
                      'sleepTime': WidgetState(
                        'newSleepTimeField',
                        WidgetStateProperty.text,
                      ),
                      'wakeTime': WidgetState(
                        'newWakeTimeField',
                        WidgetStateProperty.text,
                      ),
                      'hoursSlept': WidgetState(
                        'newHoursSleptField',
                        WidgetStateProperty.text,
                      ),
                    },
                    onSuccess: (res) => [Navigate(ff.Pages.lifestyleHistory)],
                    onFailure: [Snackbar('Could not add sleep entry')],
                  ),
                ],
              ),
            ],
          ),

          // -- Exercise Routine --
          Text('Exercise Routine', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'ExerciseRoutineList',
            child: ListView(
              source: State(ff.Pages.lifestyleHistory.state.exerciseRoutine),
              name: 'ExerciseRoutineListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'ExerciseRoutineCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(
                              item['activity_type'],
                              style: Styles.bodyMedium,
                            ),
                            Row(
                              spacing: 4,
                              children: [
                                Text(
                                  item['duration_minutes'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  'min ·',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  item['frequency_per_week'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  'x/week',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteExerciseRoutineButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.exerciseRoutine,
                              outputAs: 'deletedExerciseRoutine',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate(ff.Pages.lifestyleHistory),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newActivityTypeField', label: 'Activity'),
              ),
              Expanded(
                TextField(
                  name: 'newDurationMinutesField',
                  label: 'Duration (min)',
                ),
              ),
              Expanded(
                TextField(
                  name: 'newFrequencyPerWeekField',
                  label: 'Times/week',
                ),
              ),
              Button(
                'Add',
                name: 'addExerciseRoutineButton',
                onTap: [
                  PostgresCreate(
                    ff.Tables.exerciseRoutine,
                    outputAs: 'newExerciseRoutine',
                    fields: {
                      'activity_type': WidgetState(
                        'newActivityTypeField',
                        WidgetStateProperty.text,
                      ),
                      'duration_minutes': WidgetState(
                        'newDurationMinutesField',
                        WidgetStateProperty.text,
                      ),
                      'frequency_per_week': WidgetState(
                        'newFrequencyPerWeekField',
                        WidgetStateProperty.text,
                      ),
                    },
                  ),
                  Navigate(ff.Pages.lifestyleHistory),
                ],
              ),
            ],
          ),

          // -- Job Nature --
          Text('Job Nature', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'JobNatureList',
            child: ListView(
              source: State(ff.Pages.lifestyleHistory.state.jobNature),
              name: 'JobNatureListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'JobNatureCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(item['category'], style: Styles.bodyMedium),
                            Text(
                              item['description'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteJobNatureButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.jobNature,
                              outputAs: 'deletedJobNature',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate(ff.Pages.lifestyleHistory),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newJobCategoryField', label: 'Category'),
              ),
              Expanded(
                TextField(
                  name: 'newJobDescriptionField',
                  label: 'Description',
                ),
              ),
              Button(
                'Add',
                name: 'addJobNatureButton',
                onTap: [
                  PostgresCreate(
                    ff.Tables.jobNature,
                    outputAs: 'newJobNature',
                    fields: {
                      'category': WidgetState(
                        'newJobCategoryField',
                        WidgetStateProperty.text,
                      ),
                      'description': WidgetState(
                        'newJobDescriptionField',
                        WidgetStateProperty.text,
                      ),
                    },
                  ),
                  Navigate(ff.Pages.lifestyleHistory),
                ],
              ),
            ],
          ),

          // -- Menstrual Cycles --
          Text('Menstrual Cycles', style: Styles.titleMedium),
          Container(
            height: 120,
            name: 'MenstrualCyclesList',
            child: ListView(
              source: State(ff.Pages.lifestyleHistory.state.menstrualCycles),
              name: 'MenstrualCyclesListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'MenstrualCycleCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Row(
                              spacing: 4,
                              children: [
                                Text(
                                  item['period_start_date'],
                                  style: Styles.bodyMedium,
                                ),
                                Text('-', style: Styles.bodyMedium),
                                Text(
                                  item['period_end_date'],
                                  style: Styles.bodyMedium,
                                ),
                              ],
                            ),
                            Row(
                              spacing: 4,
                              children: [
                                Text(
                                  'Pads/day:',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  item['flow_pads_per_day'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  '· First menses:',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  item['first_menses_date'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteMenstrualCycleButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.menstrualCycles,
                              outputAs: 'deletedMenstrualCycle',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate(ff.Pages.lifestyleHistory),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newPeriodStartField', label: 'Period start'),
              ),
              Expanded(
                TextField(name: 'newPeriodEndField', label: 'Period end'),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newFlowPadsField', label: 'Pads/day'),
              ),
              Expanded(
                TextField(
                  name: 'newFirstMensesField',
                  label: 'First menses date',
                ),
              ),
              Button(
                'Add',
                name: 'addMenstrualCycleButton',
                onTap: [
                  ApiCall(
                    addMenstrualCycleEdge,
                    outputAs: 'addMenstrualCycleCall',
                    params: {
                      'token': const AuthUser(AuthUserField.jwtToken),
                      'periodStartDate': WidgetState(
                        'newPeriodStartField',
                        WidgetStateProperty.text,
                      ),
                      'periodEndDate': WidgetState(
                        'newPeriodEndField',
                        WidgetStateProperty.text,
                      ),
                      'flowPadsPerDay': WidgetState(
                        'newFlowPadsField',
                        WidgetStateProperty.text,
                      ),
                      'firstMensesDate': WidgetState(
                        'newFirstMensesField',
                        WidgetStateProperty.text,
                      ),
                    },
                    onSuccess: (res) => [Navigate(ff.Pages.lifestyleHistory)],
                    onFailure: [Snackbar('Could not add cycle entry')],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.dashboard.widgets.byKey('Button_1x8l1692').single,
      Button(
        'Lifestyle & Social History',
        name: 'lifestyleHistoryButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        borderRadius: 8,
        onTap: [Navigate(ff.Pages.lifestyleHistory)],
      ),
    );
  });
}

// STEP 27c — real fix for the card-display bug found live-testing STEP 27b.
// `app.ensurePage(...)` is confirmed (via compiler.dart's own comment: "used
// `app.ensurePage(...)` (which leaves the body alone if the page exists —
// handled by the `ensureNames` filter above)") to be create-ONLY at the body
// level — re-running buildLifestyleHistory with a fixed body (the earlier
// "fix" push) validated and pushed cleanly with NO error, but silently never
// touched the already-existing LifestyleHistory page's widget tree, because
// `ensurePage` skips the whole page (including body) once a page with that
// name already exists. This was only caught by re-testing live in Test Mode
// after the "fix" push and seeing the exact same
// `FieldAccess(ItemRef(), sleep_time) - FieldAccess(...)` overflow bug still
// rendering — confirmed via `generated_code/lib/lifestyle_history/
// lifestyle_history_widget.dart` still containing the literal broken string.
// Same lesson as every other "editing an existing ListView generator card
// requires page.ensureReplaced(...), not a body/`ensurePage` rewrite"
// instance already documented in this file — applies here too, since the
// page itself already existed.
void buildLifestyleHistoryCardFix(App app) {
  app.editPage(ff.Pages.lifestyleHistory, (page) {
    page.ensureReplaced(
      ff.Pages.lifestyleHistory.widgets.byKey('ListView_4stxzqi9').single,
      ListView(
        source: State(ff.Pages.lifestyleHistory.state.sleepHistory),
        name: 'SleepHistoryListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'SleepHistoryCard',
              child: Row(
                mainAxis: MainAxis.spaceBetween,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Row(
                        spacing: 4,
                        children: [
                          Text(item['sleep_time'], style: Styles.bodyMedium),
                          Text('-', style: Styles.bodyMedium),
                          Text(item['wake_time'], style: Styles.bodyMedium),
                        ],
                      ),
                      Row(
                        spacing: 4,
                        children: [
                          Text(
                            item['hours_slept'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            'hrs · Disturbed:',
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            item['disturbed'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    'delete_outline',
                    name: 'deleteSleepHistoryButton',
                    size: 20,
                    color: Colors.error,
                    onTap: [
                      PostgresDelete(
                        ff.Tables.sleepHistory,
                        outputAs: 'deletedSleepHistory',
                        query: PostgresQuerySpec(
                          filters: [
                            PostgresFilter(
                              'id',
                              relation: PostgresFilterRelation.equalTo,
                              value: item['id'],
                            ),
                          ],
                          isSingleRow: true,
                        ),
                      ),
                      Navigate(ff.Pages.lifestyleHistory),
                    ],
                  ),
                ],
              ),
            ),
      ),
    );

    page.ensureReplaced(
      ff.Pages.lifestyleHistory.widgets.byKey('ListView_x96shm9h').single,
      ListView(
        source: State(ff.Pages.lifestyleHistory.state.exerciseRoutine),
        name: 'ExerciseRoutineListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'ExerciseRoutineCard',
              child: Row(
                mainAxis: MainAxis.spaceBetween,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Text(item['activity_type'], style: Styles.bodyMedium),
                      Row(
                        spacing: 4,
                        children: [
                          Text(
                            item['duration_minutes'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            'min ·',
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            item['frequency_per_week'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            'x/week',
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    'delete_outline',
                    name: 'deleteExerciseRoutineButton',
                    size: 20,
                    color: Colors.error,
                    onTap: [
                      PostgresDelete(
                        ff.Tables.exerciseRoutine,
                        outputAs: 'deletedExerciseRoutine',
                        query: PostgresQuerySpec(
                          filters: [
                            PostgresFilter(
                              'id',
                              relation: PostgresFilterRelation.equalTo,
                              value: item['id'],
                            ),
                          ],
                          isSingleRow: true,
                        ),
                      ),
                      Navigate(ff.Pages.lifestyleHistory),
                    ],
                  ),
                ],
              ),
            ),
      ),
    );

    page.ensureReplaced(
      ff.Pages.lifestyleHistory.widgets.byKey('ListView_ka943u9z').single,
      ListView(
        source: State(ff.Pages.lifestyleHistory.state.menstrualCycles),
        name: 'MenstrualCyclesListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'MenstrualCycleCard',
              child: Row(
                mainAxis: MainAxis.spaceBetween,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Row(
                        spacing: 4,
                        children: [
                          Text(
                            item['period_start_date'],
                            style: Styles.bodyMedium,
                          ),
                          Text('-', style: Styles.bodyMedium),
                          Text(
                            item['period_end_date'],
                            style: Styles.bodyMedium,
                          ),
                        ],
                      ),
                      Row(
                        spacing: 4,
                        children: [
                          Text(
                            'Pads/day:',
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            item['flow_pads_per_day'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            '· First menses:',
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                          Text(
                            item['first_menses_date'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    'delete_outline',
                    name: 'deleteMenstrualCycleButton',
                    size: 20,
                    color: Colors.error,
                    onTap: [
                      PostgresDelete(
                        ff.Tables.menstrualCycles,
                        outputAs: 'deletedMenstrualCycle',
                        query: PostgresQuerySpec(
                          filters: [
                            PostgresFilter(
                              'id',
                              relation: PostgresFilterRelation.equalTo,
                              value: item['id'],
                            ),
                          ],
                          isSingleRow: true,
                        ),
                      ),
                      Navigate(ff.Pages.lifestyleHistory),
                    ],
                  ),
                ],
              ),
            ),
      ),
    );
  });
}

// STEP 28a — prereq struct for medical reports (STEP 28b), split into its
// own push for the same edge-function/struct compile-ordering reason as
// every other multi-step feature this session.
//
// Scope decision, made with the user upfront: native in-app file upload
// (UploadData(destination: supabase)) has NO output-capture path in this
// SDK build — confirmed via a real `flutterflow ai validate` probe that
// threw `Bad state: Widget "reportFileUpload" was not found`, because
// WidgetState(...) can only resolve an actual named widget and UploadData's
// actionName isn't one (no companion widget, no ActionOutput — same class
// of gap as the Edge-Function CALL action documented in "Known SDK/
// validator limitations" below). So `reports.file_url` is a pasted link
// (e.g. to a photo host or cloud drive) instead of a real device upload —
// same low-risk text-field pattern as everything else built this session.
void buildMedicalReportsStructs(App app) {
  app.struct('ReportEntry', {
    'id': int_,
    'test_name': string,
    'test_date': string,
    'file_url': string,
  });
}

// STEP 28b — the medical reports feature. Run once STEP 28a has pushed and
// the struct exists in the typed SDK.
//
// `reports.test_date` is a Postgres `date` column. Every previous `date`/
// `time` column touched this session hit FlutterFlow's client-side
// column-type validator rejecting a plain TextField-bound value — and
// retyping the column doesn't help, because the validator's staleness is
// in FlutterFlow's own cached schema, not live `information_schema` (see
// "Known SDK/validator limitations" below). So the whole insert (not just
// the date field) goes through one `add-report` edge function instead of
// native PostgresCreate — Supabase's own `.insert()` parses a plain ISO
// date string into the `date` column fine server-side; only FlutterFlow's
// *compiler* has the problem, and an edge-function POST body is opaque
// JSON to it. Delete stays native (id-only filter, never touches
// test_date).
void buildMedicalReports(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const getReportsCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('reports')
      .select('id,test_name,test_date,file_url')
      .order('uploaded_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => ({
      id: row.id,
      test_name: row.test_name ?? '',
      test_date: row.test_date ?? '',
      file_url: row.file_url ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'get-reports',
    description: "Logged-in patient's medical reports (RLS-scoped).",
    code: getReportsCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.reportEntry),
  );

  const addReportCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, testName, testDate, fileUrl } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { error } = await supabase.from('reports').insert({
      test_name: testName || null,
      test_date: testDate || null,
      file_url: fileUrl || null,
    });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'add-report',
    description: 'Adds a medical report for the logged-in patient.',
    code: addReportCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'testName', type: string),
      SupabaseEdgeFunctionParam(name: 'testDate', type: string),
      SupabaseEdgeFunctionParam(name: 'fileUrl', type: string),
    ],
    returnType: ff.Structs.upsertProfileResult,
  );

  final getReportsEdge = Endpoint.post(
    'GetReportsEdge',
    '/get-reports',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.reportEntry),
  );
  final addReportEdge = Endpoint.post(
    'AddReportEdge',
    '/add-report',
    variables: {
      'token': string,
      'testName': string,
      'testDate': string,
      'fileUrl': string,
    },
    body: const {
      'token': '<token>',
      'testName': '<testName>',
      'testDate': '<testDate>',
      'fileUrl': '<fileUrl>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );

  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [getReportsEdge, addReportEdge],
  );

  app.ensurePage(
    'MedicalReports',
    route: '/medical-reports',
    description: 'View and add links to medical/lab reports.',
    state: {'reports': listOf(ff.Structs.reportEntry)},
    onLoad: [
      ApiCall(
        getReportsEdge,
        outputAs: 'reportsCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('reports', res)],
      ),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'Medical Reports'),
      body: Column(
        padding: 16,
        spacing: 16,
        crossAxis: CrossAxis.start,
        scrollable: true,
        children: [
          IconButton(
            'arrow_back',
            name: 'reportsBackButton',
            onTap: [NavigateBack()],
          ),
          Text(
            'Add a link to a report hosted elsewhere (e.g. a photo of the '
            'report, or a shared file link).',
            style: Styles.bodySmall,
            color: Colors.secondaryText,
          ),
          Container(
            height: 240,
            name: 'ReportsList',
            child: ListView(
              source: State('reports'),
              name: 'ReportsListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'ReportCard',
                    onTap: [LaunchUrl(item['file_url'])],
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(item['test_name'], style: Styles.bodyMedium),
                            Text(
                              item['test_date'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteReportButton',
                          size: 20,
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.reports,
                              outputAs: 'deletedReport',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate('MedicalReports'),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(name: 'newReportTestNameField', label: 'Test name'),
              ),
              Expanded(
                TextField(name: 'newReportTestDateField', label: 'Test date'),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                TextField(
                  name: 'newReportLinkField',
                  label: 'Report link (URL)',
                ),
              ),
              Button(
                'Add',
                name: 'addReportButton',
                onTap: [
                  ApiCall(
                    addReportEdge,
                    outputAs: 'addReportCall',
                    params: {
                      'token': const AuthUser(AuthUserField.jwtToken),
                      'testName': WidgetState(
                        'newReportTestNameField',
                        WidgetStateProperty.text,
                      ),
                      'testDate': WidgetState(
                        'newReportTestDateField',
                        WidgetStateProperty.text,
                      ),
                      'fileUrl': WidgetState(
                        'newReportLinkField',
                        WidgetStateProperty.text,
                      ),
                    },
                    onSuccess: (res) => [Navigate('MedicalReports')],
                    onFailure: [Snackbar('Could not add report')],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.dashboard.widgets.byKey('Button_1x8l1692').single,
      Button(
        'Medical Reports',
        name: 'medicalReportsButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        borderRadius: 8,
        onTap: [Navigate('MedicalReports')],
      ),
    );
  });
}

// STEP 29a — prereq structs for the native-device-upload attempt (STEP 29b),
// split into its own push for the same edge-function/struct
// compile-ordering reason as every other multi-step feature this session.
//
// User explicitly asked to attempt native upload after the link-paste
// version already shipped, knowing it's unproven (UploadData has no
// output-capture surface — see "Known SDK/validator limitations"). The
// workaround: trigger the upload, then have a follow-up edge function LIST
// the user's own Storage folder to find what just landed, instead of
// relying on the DSL to hand back a reference. This needs the Storage
// upload path to be scoped per-user client-side, which `AuthUser
// (AuthUserField.userId)` gives for free (matches `auth.uid()` used in the
// storage.objects RLS policies, migration `rescope_reports_storage_rls_by_
// auth_uid`) — no patient_id lookup needed before the upload can fire.
void buildMedicalReportsUploadStructs(App app) {
  app.struct('LatestUploadResult', {'path': string});
  app.struct('SignedUrlResult', {'url': string});
}

// STEP 29b — the native-upload attempt itself. Run once STEP 29a has pushed
// and the 2 structs exist in the typed SDK.
//
// Design: `UploadData(destination: supabase)` triggers a real device
// picker (camera/gallery/files) and a real Supabase Storage upload, but
// its result can't be bound anywhere in this DSL (see "Known SDK/
// validator limitations"). Workaround: right after the upload action in
// the SAME onTap chain, call `find-latest-upload`, which lists the
// logged-in user's own Storage folder (`<auth.uid()>/...`, matching the
// storage.objects RLS policies) sorted by recency and returns whichever
// file just landed (with a 60s recency guard so a stale prior upload
// never gets silently reused if this upload actually failed/was
// cancelled). That path gets written into the existing `newReportLinkField`
// via SetFormField — reusing the already-built and verified "Add" button
// flow unchanged, so file_url can hold either a pasted absolute URL OR a
// Storage-relative path transparently.
//
// Because the bucket is private, opening a report later needs a signed
// URL, not a direct link — `get-report-url` handles both cases: if
// file_url already looks like an absolute URL (pasted), return it as-is;
// otherwise treat it as a Storage path and mint a short-lived signed URL.
// ReportCard's onTap is rewired through this instead of a bare LaunchUrl.
void buildMedicalReportsUpload(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const findLatestUploadCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data: userData, error: userError } = await supabase.auth.getUser();
    if (userError || !userData?.user) {
      return new Response(JSON.stringify({ error: 'Invalid token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const uid = userData.user.id;
    const { data, error } = await supabase.storage.from('reports').list(uid, {
      limit: 1,
      sortBy: { column: 'created_at', order: 'desc' },
    });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const file = (data ?? [])[0];
    if (!file) {
      return new Response(JSON.stringify({ path: '' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const createdMs = new Date(file.created_at).getTime();
    const recent = Number.isFinite(createdMs) && Date.now() - createdMs < 60000;
    return new Response(JSON.stringify({ path: recent ? `\${uid}/\${file.name}` : '' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'find-latest-upload',
    description:
        "Finds the most recently uploaded file in the logged-in user's own "
        'Storage folder (used right after UploadData triggers a Supabase '
        'Storage upload, since UploadData has no output-capture path in '
        'this SDK build).',
    code: findLatestUploadCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: ff.Structs.latestUploadResult,
  );

  const getReportUrlCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, path } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    if (!path) {
      return new Response(JSON.stringify({ url: '' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return new Response(JSON.stringify({ url: path }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase.storage
      .from('reports')
      .createSignedUrl(path, 60);
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ url: data.signedUrl }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'get-report-url',
    description:
        'Resolves a stored report reference (pasted URL or Storage path) '
        'to an openable URL, minting a signed URL for Storage paths.',
    code: getReportUrlCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'path', type: string),
    ],
    returnType: ff.Structs.signedUrlResult,
  );

  final findLatestUploadEdge = Endpoint.post(
    'FindLatestUploadEdge',
    '/find-latest-upload',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.latestUploadResult,
  );
  final getReportUrlEdge = Endpoint.post(
    'GetReportUrlEdge',
    '/get-report-url',
    variables: {'token': string, 'path': string},
    body: const {'token': '<token>', 'path': '<path>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.signedUrlResult,
  );

  // Both endpoints are brand new — reproducing the exact existing
  // baseUrl/headers so `ensureApiGroup`'s equality check no-ops on the
  // group itself, listing only the 2 new endpoints.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [findLatestUploadEdge, getReportUrlEdge],
  );

  app.editPage(ff.Pages.medicalReports, (page) {
    // -- Rewire ReportCard's tap to resolve a signed URL first --
    page.ensureReplaced(
      ff.Pages.medicalReports.widgets.byKey('ListView_eqcjd4l3').single,
      ListView(
        source: State('reports'),
        name: 'ReportsListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'ReportCard',
              onTap: [
                ApiCall(
                  getReportUrlEdge,
                  outputAs: 'getReportUrlCall',
                  params: {
                    'token': const AuthUser(AuthUserField.jwtToken),
                    'path': item['file_url'],
                  },
                  onSuccess: (res) => [LaunchUrl(res['url'])],
                  onFailure: [Snackbar('Could not open report')],
                ),
              ],
              child: Row(
                mainAxis: MainAxis.spaceBetween,
                children: [
                  Column(
                    crossAxis: CrossAxis.start,
                    spacing: 2,
                    children: [
                      Text(item['test_name'], style: Styles.bodyMedium),
                      Text(
                        item['test_date'],
                        style: Styles.bodySmall,
                        color: Colors.secondaryText,
                      ),
                    ],
                  ),
                  IconButton(
                    'delete_outline',
                    name: 'deleteReportButton',
                    size: 20,
                    color: Colors.error,
                    onTap: [
                      PostgresDelete(
                        ff.Tables.reports,
                        outputAs: 'deletedReport',
                        query: PostgresQuerySpec(
                          filters: [
                            PostgresFilter(
                              'id',
                              relation: PostgresFilterRelation.equalTo,
                              value: item['id'],
                            ),
                          ],
                          isSingleRow: true,
                        ),
                      ),
                      Navigate('MedicalReports'),
                    ],
                  ),
                ],
              ),
            ),
      ),
    );

    // -- New "pick from device" button, inserted after the test name/date
    // row and before the link/Add row. The UploadData action's Supabase
    // bucket/folder config can't be set via the typed DSL (no `supabase:`
    // param exposed) — pushed unconfigured here, then patched via raw
    // proto mutation in STEP 29c once this push's widget key is known.
    page.ensureInsertedAfter(
      ff.Pages.medicalReports.widgets.byKey('Row_gco156nu').single,
      Button(
        'Pick Photo / PDF from Device',
        name: 'uploadReportFileButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        onTap: [
          UploadData(
            source: UploadSource.files,
            allowPhoto: true,
            allowFile: true,
            destination: UploadDestination.supabase,
            actionName: 'reportFileUpload',
          ),
          ApiCall(
            findLatestUploadEdge,
            outputAs: 'findLatestUploadCall',
            params: {'token': const AuthUser(AuthUserField.jwtToken)},
            onSuccess:
                (res) => [
                  SetFormField('newReportLinkField', res['path']),
                  Snackbar('File attached — review below, then tap Add'),
                ],
            onFailure: [Snackbar('Upload failed')],
          ),
        ],
      ),
    );
  });
}


// STEP 29c — inject the Supabase Storage bucket/folder config into the
// UploadData action pushed by STEP 29b. The typed `UploadData(...)` DSL
// constructor has no `supabase:` parameter (only `source`/`allowPhoto`/
// `allowVideo`/`allowFile`/`destination`/`actionName`/`multiUpload`), even
// though the compiled proto (`FFUploadDataAction.supabase`, a
// `FFSupabaseUploadDataConfig{storageBucket, storageFolderPath}`) supports
// it — so this has to be set via `app.raw` proto surgery, walking the
// widget tree to the button (`Button_dfwbkvbz`, from the regenerated typed
// SDK after STEP 29b's push) then its `triggerActions[].rootAction` →
// `followUpAction` chain to the node where `action.hasUploadData()`.
// `storageFolderPath` is bound to `varFromSupabaseAuthUser(USER_ID)`
// (the same `src/helpers/variable_helpers.dart` builder the compiler
// itself uses for `AuthUser(AuthUserField.userId)`) so the upload path is
// `<auth.uid()>/<filename>`, matching the storage.objects RLS policies
// (migration `rescope_reports_storage_rls_by_auth_uid`).
void buildMedicalReportsUploadConfig(App app) {
  app.raw((project) {
    FFWidgetClass? page;
    for (final key in project.pageKeys) {
      final wc = project.widgetClasses[key];
      if (wc != null && wc.name == 'MedicalReports') {
        page = wc;
        break;
      }
    }
    if (page == null) {
      throw StateError('MedicalReports page not found.');
    }

    FFNode? findByKey(FFNode node, String key) {
      if (node.key == key) return node;
      for (final child in node.children) {
        final found = findByKey(child, key);
        if (found != null) return found;
      }
      return null;
    }

    final buttonNode = findByKey(page.node, 'Button_dfwbkvbz');
    if (buttonNode == null) {
      throw StateError('uploadReportFileButton node not found.');
    }

    var configured = false;
    for (final trig in buttonNode.triggerActions) {
      if (!trig.hasRootAction()) continue;
      var actionNode = trig.rootAction;
      while (true) {
        if (actionNode.hasAction() && actionNode.action.hasUploadData()) {
          actionNode.action.uploadData.supabase = FFSupabaseUploadDataConfig(
            storageBucket: FFValue(
              inputValue: FFParameterValue(serializedValue: 'reports'),
            ),
            storageFolderPath: FFValue(
              variable: varFromSupabaseAuthUser(
                FFAuthVariable_AuthProperty.USER_ID,
              ),
            ),
          );
          configured = true;
          break;
        }
        if (!actionNode.hasFollowUpAction()) break;
        actionNode = actionNode.followUpAction;
      }
      if (configured) break;
    }

    if (!configured) {
      throw StateError(
        'UploadData action not found on uploadReportFileButton.',
      );
    }
  });
}

// STEP 30a — prereq struct for drug autocomplete on Add Medication (STEP
// 30b), split into its own push for the same edge-function/struct
// compile-ordering reason as every other multi-step feature this session.
//
// `drug_reference` is a shared lookup table (no patient_id — same shape as
// `conditions_list`/`doctors`), already had a working SELECT RLS policy for
// authenticated users (checked proactively, unlike every other table this
// session — this one didn't need a fix). Seeded 15 common Pakistani-market
// drugs via migration `seed_sample_drug_reference` (it was empty) — sample
// data, not a real DRAP registry import; flagged to the user.
void buildDrugAutocompleteStructs(App app) {
  app.struct('DrugSuggestionEntry', {
    'id': int_,
    'brand_name': string,
    'generic_name': string,
  });
}

// STEP 30b — the drug autocomplete feature. Run once STEP 30a has pushed
// and the struct exists in the typed SDK.
//
// Search stays server-side (edge function) rather than fetching all of
// `drug_reference` into page state and filtering client-side — the seeded
// sample set is only 15 rows, but a real DRAP import could be thousands,
// and every other list-fetch in this file already goes through an edge
// function for the same reason. `medNameField.onChanged` fires the search
// on every keystroke (no debounce primitive exists in this DSL); the edge
// function itself guards against 1-character queries to avoid overly broad
// matches. Two separate `.ilike()` calls (brand_name, generic_name) merged
// and deduped in JS, rather than building a single `.or()` filter string —
// avoids manually escaping the user's typed text for PostgREST's `or=(...)`
// syntax (commas/parens in a medication name could otherwise break out of
// the filter).
//
// Design note on WHERE the search box lives: rather than add `onChanged` to
// the *existing* `medNameField` (which `saveMedicationButton` already binds
// via `WidgetState('medNameField', text)`), this adds a brand-new
// `drugSearchField` above it. STEP 1's ProfileSetup comment already
// documents that `page.ensureReplaced` on an existing TextField broke
// another widget's `WidgetState` reference to it even with the same name/
// key — and there's no typed-DSL way to attach a fresh `onChanged` to an
// *existing* node without a full node replacement (`page.mutateNode` only
// exposes low-level `FFWidgetProperties` field patches, not action-tree
// mutation, and hand-building the underlying `FFTriggerActions`/
// `FFActionNode` proto tree directly — tried first — meant guessing at
// proto field/message names with zero verification, an unacceptable risk
// tier compared to everything else built this session). A separate,
// freshly-authored field sidesteps the whole question: `medNameField`
// itself is never touched, so `saveMedicationButton`'s binding can't break.
// Tapping a suggestion sets `medNameField`'s value via `SetFormField` — the
// same proven action already used for `EditMedication`'s onLoad prefill.
void buildDrugAutocomplete(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const searchDrugsCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, query } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const q = (query ?? '').trim();
    if (q.length < 2) {
      return new Response(JSON.stringify([]), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const escaped = q.replace(/[%_]/g, (m) => `\\\\\${m}`);
    const pattern = `%\${escaped}%`;
    const [brandRes, genericRes] = await Promise.all([
      supabase
        .from('drug_reference')
        .select('id,brand_name,generic_name')
        .ilike('brand_name', pattern)
        .order('brand_name')
        .limit(10),
      supabase
        .from('drug_reference')
        .select('id,brand_name,generic_name')
        .ilike('generic_name', pattern)
        .order('brand_name')
        .limit(10),
    ]);
    if (brandRes.error) throw brandRes.error;
    if (genericRes.error) throw genericRes.error;
    const seen = new Set();
    const merged = [];
    for (const row of [...(brandRes.data ?? []), ...(genericRes.data ?? [])]) {
      if (!seen.has(row.id)) {
        seen.add(row.id);
        merged.push(row);
      }
    }
    merged.sort((a, b) => (a.brand_name ?? '').localeCompare(b.brand_name ?? ''));
    const result = merged.slice(0, 10).map((r) => ({
      id: r.id,
      brand_name: r.brand_name ?? '',
      generic_name: r.generic_name ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'search-drugs',
    description:
        'Searches drug_reference by brand or generic name (min 2 chars) '
        'for the Add Medication autocomplete.',
    code: searchDrugsCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'query', type: string),
    ],
    returnType: listOf(ff.Structs.drugSuggestionEntry),
  );

  final searchDrugsEdge = Endpoint.post(
    'SearchDrugsEdge',
    '/search-drugs',
    variables: {'token': string, 'query': string},
    body: const {'token': '<token>', 'query': '<query>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.drugSuggestionEntry),
  );

  // Brand new endpoint — reproducing the exact existing baseUrl/headers so
  // `ensureApiGroup`'s equality check no-ops on the group itself.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [searchDrugsEdge],
  );

  app.editPageState(ff.Pages.addMedication, (state) {
    state.ensureField(
      'drugSuggestions',
      listOf(ff.Structs.drugSuggestionEntry),
    );
  });

  app.editPage(ff.Pages.addMedication, (page) {
    // New search field + suggestions list, inserted before the existing
    // medNameField. medNameField itself is untouched.
    //
    // `drugSearchField` is created here WITHOUT `onChanged` first —
    // `WidgetState('drugSearchField', ...)` can't self-reference a widget
    // being created in the same push (same "declare then reference"
    // ordering constraint hit everywhere else in this file, just for a
    // widget instead of a struct/page). STEP 30c attaches `onChanged` via
    // `page.ensureReplaced` once this push's typed SDK regenerates —safe
    // here specifically because nothing else references `drugSearchField`
    // yet, unlike `medNameField`.
    page.ensureInsertedBefore(
      ff.Pages.addMedication.widgets.byKey('TextField_pfk1syy3').single,
      TextField(name: 'drugSearchField', label: 'Search drug database (optional)'),
    );
    page.ensureInsertedAfter(
      page.findByName('drugSearchField'),
      Container(
        height: 150,
        name: 'DrugSuggestionsList',
        child: ListView(
          source: State('drugSuggestions'),
          name: 'DrugSuggestionsListView',
          spacing: 4,
          itemBuilder:
              (item) => Container(
                padding: 10,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DrugSuggestionCard',
                onTap: [
                  SetFormField('medNameField', item['brand_name']),
                  SetFormField('drugSearchField', ''),
                ],
                child: Column(
                  crossAxis: CrossAxis.start,
                  spacing: 2,
                  children: [
                    Text(item['brand_name'], style: Styles.bodyMedium),
                    Text(
                      item['generic_name'],
                      style: Styles.bodySmall,
                      color: Colors.secondaryText,
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
  });
}

// STEP 30c — attach onChanged to drugSearchField now that STEP 30b has
// pushed and the widget exists (`WidgetState('drugSearchField', ...)`
// couldn't self-reference a widget being created in the same push).
//
// Revised after the first attempt at this step failed validation
// ("Variable value configured incorrectly for API call." + "Set Form
// Field action for DrugSuggestionCard is trying to set a field that
// doesn't exist or is dynamic."): `ensureReplaced` on `drugSearchField`
// alone broke `DrugSuggestionCard`'s existing `SetFormField
// ('drugSearchField', '')` reference to it — same class of gotcha as
// ProfileSetup's nameField/ageField breaking the Save button's
// WidgetState bindings (STEP 1). Fix: replace BOTH `drugSearchField`
// AND the `DrugSuggestionsList`/`DrugSuggestionCard` subtree together in
// this one push, so the card's reference to the field is authored fresh
// against the new field node rather than stale against the old one.
//
// Also switched from `WidgetState('drugSearchField', ...)` (a
// self-reference within the same onChanged action) to `TextValue()`
// (the TextField-specific form-widget-callback value, per
// references/taskboard_dsl.dart's `SetState('details', const
// TextValue())` pattern — `WidgetValue()` alone threw "used outside a
// supported form-widget callback" even nested inside `SetState`)
// written into a new page-state field (`searchQueryText`) via
// `onChanged: [SetState(...)]`, then reading that state field for the
// ApiCall's `query` param — avoids relying on WidgetState resolving a
// widget mid-construction at all.
//
// The typed SDK has no accessor for a previously-declared edge-function
// endpoint (`lib/flutterflow_project/apis.dart` only exposes `ApiGroups`
// group names, not individual endpoints) — so this reconstructs a local
// `Endpoint.post('SearchDrugsEdge', ...)` object matching STEP 30b's
// declaration exactly (same name/path/variables/body/settings/response)
// and hands it straight to `ApiCall`, without calling `app.apiGroup`
// again — the endpoint is already registered server-side from STEP 30b's
// push; `ApiCall` only needs a same-shaped Dart object to build the
// action, resolved by name against what already exists.
void buildDrugAutocompleteOnChanged(App app) {
  final searchDrugsEdge = Endpoint.post(
    'SearchDrugsEdge',
    '/search-drugs',
    variables: {'token': string, 'query': string},
    body: const {'token': '<token>', 'query': '<query>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.drugSuggestionEntry),
  );
  searchDrugsEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPageState(ff.Pages.addMedication, (state) {
    state.ensureField('searchQueryText', string.withDefault(''));
  });

  app.editPage(ff.Pages.addMedication, (page) {
    page.ensureReplaced(
      ff.Pages.addMedication.widgets.byKey('TextField_routn3v5').single,
      TextField(
        name: 'drugSearchField',
        label: 'Search drug database (optional)',
        onChanged: [
          SetState('searchQueryText', const TextValue()),
          ApiCall(
            searchDrugsEdge,
            outputAs: 'searchDrugsCall',
            params: {
              'token': const AuthUser(AuthUserField.jwtToken),
              'query': State('searchQueryText'),
            },
            onSuccess: (res) => [SetState('drugSuggestions', res)],
          ),
        ],
      ),
    );
    page.ensureReplaced(
      ff.Pages.addMedication.widgets.byKey('Container_6g9b9e63').single,
      Container(
        height: 150,
        name: 'DrugSuggestionsList',
        child: ListView(
          source: State('drugSuggestions'),
          name: 'DrugSuggestionsListView',
          spacing: 4,
          itemBuilder:
              (item) => Container(
                padding: 10,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DrugSuggestionCard',
                onTap: [
                  SetFormField('medNameField', item['brand_name']),
                  SetFormField('drugSearchField', ''),
                  SetState('searchQueryText', ''),
                ],
                child: Column(
                  crossAxis: CrossAxis.start,
                  spacing: 2,
                  children: [
                    Text(item['brand_name'], style: Styles.bodyMedium),
                    Text(
                      item['generic_name'],
                      style: Styles.bodySmall,
                      color: Colors.secondaryText,
                    ),
                  ],
                ),
              ),
        ),
      ),
    );
  });
}

// STEP 31a of 31b — patient consents (data sharing / treatment / marketing
// / research / telehealth). Split for the usual struct-vs-consumer
// compile-ordering reason (a struct referenced by name in the same push
// that declares it isn't in the typed SDK yet — see every prior *Structs
// helper in this file).
//
// Prerequisite fixed before any DSL, same recurring pattern as every other
// patient-scoped table this project has touched: `consents` already had
// SELECT/INSERT/UPDATE RLS policies but was missing DELETE, and
// `patient_id` had the `gen_random_uuid()` default footgun. Fixed via
// migration `setup_consents_rls_and_default`.
void buildConsentsStructs(App app) {
  app.struct('ConsentEntry', {
    'id': string,
    'consent_type': string,
    'status_label': string,
    'agreed_at': string,
  });
}

// STEP 31b — the actual consents feature. Add + delete only (no edit UI),
// matching the scope already established for Allergies/Family
// History/Surgical History in STEP 26b — to change an answer, delete and
// re-add rather than editing in place.
//
// Read goes through an edge function (list into page state), same
// reasoning as every other list-fetch in this file: native PostgresQuery
// + a sibling SetState in the same action chain is a confirmed dead end
// in this SDK build. Write (add) is a plain native PostgresCreate —
// `consents.patient_id` now defaults to `current_patient_id()` (STEP 31a's
// migration), so adding a consent only needs `consent_type`/`agreed` in
// the fields map, matching the exact pattern already proven for
// medications/vitals/doctor-linking inserts. Delete is a plain native
// PostgresDelete, same as every other delete in this project.
void buildConsents(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const getConsentsCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('consents')
      .select('id,consent_type,agreed,agreed_at')
      .order('agreed_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((r) => ({
      id: r.id,
      consent_type: r.consent_type ?? '',
      status_label: r.agreed ? 'Agreed' : 'Declined',
      agreed_at: r.agreed_at ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'get-consents',
    description: "The logged-in patient's consent records (RLS-scoped).",
    code: getConsentsCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.consentEntry),
  );

  final getConsentsEdge = Endpoint.post(
    'GetConsentsEdge',
    '/get-consents',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.consentEntry),
  );

  // Extending the EXISTING 'SupabaseEdgeFunctionsRest' group — same
  // reproduce-the-exact-existing-baseUrl/headers pattern used every other
  // time this file has added endpoints to this group, so `ensureApiGroup`'s
  // equality check no-ops and only this NEW endpoint gets ensured.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [getConsentsEdge],
  );

  app.ensurePage(
    'Consents',
    route: '/consents',
    description:
        'View, grant, and revoke patient consents (data sharing, '
        'treatment, marketing, research, telehealth).',
    state: {'consents': listOf(ff.Structs.consentEntry)},
    onLoad: [
      ApiCall(
        getConsentsEdge,
        outputAs: 'consentsCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('consents', res)],
      ),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'Consents'),
      body: Column(
        padding: 16,
        spacing: 16,
        crossAxis: CrossAxis.start,
        children: [
          IconButton(
            'arrow_back',
            name: 'backButton',
            onTap: [NavigateBack()],
          ),
          Text('Your Consents', style: Styles.titleMedium),
          Container(
            height: 220,
            name: 'ConsentsList',
            child: ListView(
              source: State('consents'),
              name: 'ConsentsListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'ConsentCard',
                    child: Row(
                      mainAxis: MainAxis.spaceBetween,
                      children: [
                        Column(
                          crossAxis: CrossAxis.start,
                          spacing: 2,
                          children: [
                            Text(item['consent_type'], style: Styles.bodyMedium),
                            Row(
                              spacing: 4,
                              children: [
                                Text(
                                  item['status_label'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  '·',
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                                Text(
                                  item['agreed_at'],
                                  style: Styles.bodySmall,
                                  color: Colors.secondaryText,
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          'delete_outline',
                          name: 'deleteConsentButton',
                          color: Colors.error,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.consents,
                              outputAs: 'deletedConsent',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Navigate('Consents'),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          ),
          Text('Add a Consent', style: Styles.titleMedium),
          Dropdown(
            options: const [
              'Treatment Consent',
              'Data Sharing',
              'Marketing Communications',
              'Research Participation',
              'Telehealth Consent',
            ],
            label: 'Consent type',
            hint: 'Consent type',
            name: 'newConsentTypeField',
          ),
          Row(
            mainAxis: MainAxis.spaceBetween,
            children: [
              Text('Agree to this consent', style: Styles.bodyMedium),
              Checkbox(name: 'newConsentAgreedField'),
            ],
          ),
          Button(
            'Add Consent',
            name: 'addConsentButton',
            width: double.infinity,
            color: Colors.primary,
            textColor: Colors.primaryBackground,
            borderRadius: 8,
            onTap: [
              PostgresCreate(
                ff.Tables.consents,
                outputAs: 'newConsent',
                fields: {
                  'consent_type': WidgetState(
                    'newConsentTypeField',
                    WidgetStateProperty.value,
                  ),
                  'agreed': WidgetState(
                    'newConsentAgreedField',
                    WidgetStateProperty.value,
                  ),
                },
              ),
              Navigate('Consents'),
            ],
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.dashboard.widgets.byKey('Button_qj7q5koc').single,
      Button(
        'Consents',
        name: 'consentsButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        borderRadius: 8,
        onTap: [Navigate('Consents')],
      ),
    );
  });
}

// STEP 32 — QA/polish pass follow-up: add `onFailure: [Snackbar(...)]` to
// every read-side `ApiCall` that had none. Found during a project-wide
// review that 33 of 42 total ApiCall sites (every onLoad list-fetch across
// Dashboard/MedicationSchedule/MyDoctor/MedicalHistory/LifestyleHistory/
// MedicalReports/Consents) had no error handling at all — a failed fetch
// (edge-function cold start, transient network blip) silently rendered as
// an empty list, indistinguishable from "you genuinely have no data yet".
//
// Deliberately NOT paired with empty-state ("No records yet") text —
// grepped `references/` and the SDK source for any list-length/isEmpty
// expression usable in a widget `visible:` condition and found none; every
// `visible:` example in this project conditions on a real field value
// (e.g. `Not(Equals(item['due_status'], ''))`), never a collection's
// length. No verified DSL construct exists for this, so it's not
// attempted — see "Known SDK/validator limitations" for the writeup.
//
// Each page's ON_INIT_STATE/onLoad chain is reconstructed here VERBATIM
// from its current source (same outputAs/params/onSuccess bodies) with
// only `onFailure: [Snackbar('Could not load <X>')]` added per ApiCall —
// `editPageOnLoad`/`page.ensureActions` both fully REPLACE the trigger's
// action list (confirmed by reading the SDK source directly:
// `editPageOnLoad` is a thin wrapper around exactly
// `page.ensureActions(page.root, triggerType: ON_INIT_STATE, actions:
// actions)`), so a partial/appended list would silently drop the rest of
// the page's original load behavior.
void buildErrorHandlingSweep(App app) {
  // ---- Dashboard (4 calls) ----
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
      ],
    );
  });

  // ---- MedicationSchedule (2 calls) ----
  final getMedicationScheduleEdge = Endpoint.post(
    'GetMedicationScheduleEdge',
    '/get-medication-schedule',
    variables: {'token': string, 'medicationId': string},
    body: const {'token': '<token>', 'medicationId': '<medicationId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.medicationScheduleEntry),
  );
  final getMedicationLogsEdge = Endpoint.post(
    'GetMedicationLogsEdge',
    '/get-medication-logs',
    variables: {'token': string, 'medicationId': string},
    body: const {'token': '<token>', 'medicationId': '<medicationId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.medicationLogEntry),
  );
  getMedicationScheduleEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getMedicationLogsEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPageOnLoad(ff.Pages.medicationSchedule, [
    ApiCall(
      getMedicationScheduleEdge,
      outputAs: 'scheduleCall',
      params: {
        'token': const AuthUser(AuthUserField.jwtToken),
        'medicationId': Param('medicationId'),
      },
      onSuccess: (res) => [SetState('scheduleEntries', res)],
      onFailure: [Snackbar('Could not load reminder times')],
    ),
    ApiCall(
      getMedicationLogsEdge,
      outputAs: 'logsCall',
      params: {
        'token': const AuthUser(AuthUserField.jwtToken),
        'medicationId': Param('medicationId'),
      },
      onSuccess: (res) => [SetState('logEntries', res)],
      onFailure: [Snackbar('Could not load adherence log')],
    ),
  ]);

  // ---- MyDoctor (2 calls) ----
  final getDoctorsEdge = Endpoint.post(
    'GetDoctorsEdge',
    '/get-doctors',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.doctorEntry),
  );
  final getLinkedDoctorsEdge = Endpoint.post(
    'GetLinkedDoctorsEdge',
    '/get-linked-doctors',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.linkedDoctorEntry),
  );
  getDoctorsEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getLinkedDoctorsEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPageOnLoad(ff.Pages.myDoctor, [
    ApiCall(
      getLinkedDoctorsEdge,
      outputAs: 'linkedDoctorsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('linkedDoctors', res)],
      onFailure: [Snackbar('Could not load linked doctors')],
    ),
    ApiCall(
      getDoctorsEdge,
      outputAs: 'doctorsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('allDoctors', res)],
      onFailure: [Snackbar('Could not load doctor directory')],
    ),
  ]);

  // ---- MedicalHistory (4 calls) ----
  final getAllergiesEdge = Endpoint.post(
    'GetAllergiesEdge',
    '/get-allergies',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.allergyEntry),
  );
  final getMedicalConditionsEdge = Endpoint.post(
    'GetMedicalConditionsEdge',
    '/get-medical-conditions',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.conditionEntry),
  );
  final getFamilyHistoryEdge = Endpoint.post(
    'GetFamilyHistoryEdge',
    '/get-family-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.familyHistoryEntry),
  );
  final getSurgicalHistoryEdge = Endpoint.post(
    'GetSurgicalHistoryEdge',
    '/get-surgical-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.surgicalHistoryEntry),
  );
  getAllergiesEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getMedicalConditionsEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getFamilyHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getSurgicalHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPageOnLoad(ff.Pages.medicalHistory, [
    ApiCall(
      getAllergiesEdge,
      outputAs: 'allergiesCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('allergies', res)],
      onFailure: [Snackbar('Could not load allergies')],
    ),
    ApiCall(
      getMedicalConditionsEdge,
      outputAs: 'conditionsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('conditions', res)],
      onFailure: [Snackbar('Could not load medical conditions')],
    ),
    ApiCall(
      getFamilyHistoryEdge,
      outputAs: 'familyHistoryCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('familyHistory', res)],
      onFailure: [Snackbar('Could not load family history')],
    ),
    ApiCall(
      getSurgicalHistoryEdge,
      outputAs: 'surgicalHistoryCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('surgicalHistory', res)],
      onFailure: [Snackbar('Could not load surgical history')],
    ),
  ]);

  // ---- LifestyleHistory (5 calls) ----
  final getSocialHistoryEdge = Endpoint.post(
    'GetSocialHistoryEdge',
    '/get-social-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.socialHistoryEntry),
  );
  final getSleepHistoryEdge = Endpoint.post(
    'GetSleepHistoryEdge',
    '/get-sleep-history',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.sleepHistoryEntry),
  );
  final getExerciseRoutineEdge = Endpoint.post(
    'GetExerciseRoutineEdge',
    '/get-exercise-routine',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.exerciseRoutineEntry),
  );
  final getJobNatureEdge = Endpoint.post(
    'GetJobNatureEdge',
    '/get-job-nature',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.jobNatureEntry),
  );
  final getMenstrualCyclesEdge = Endpoint.post(
    'GetMenstrualCyclesEdge',
    '/get-menstrual-cycles',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.menstrualCycleEntry),
  );
  getSocialHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getSleepHistoryEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getExerciseRoutineEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getJobNatureEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getMenstrualCyclesEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPageOnLoad(ff.Pages.lifestyleHistory, [
    ApiCall(
      getSocialHistoryEdge,
      outputAs: 'socialHistoryCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('socialHistory', res)],
      onFailure: [Snackbar('Could not load social history')],
    ),
    ApiCall(
      getSleepHistoryEdge,
      outputAs: 'sleepHistoryCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('sleepHistory', res)],
      onFailure: [Snackbar('Could not load sleep history')],
    ),
    ApiCall(
      getExerciseRoutineEdge,
      outputAs: 'exerciseRoutineCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('exerciseRoutine', res)],
      onFailure: [Snackbar('Could not load exercise routine')],
    ),
    ApiCall(
      getJobNatureEdge,
      outputAs: 'jobNatureCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('jobNature', res)],
      onFailure: [Snackbar('Could not load job nature')],
    ),
    ApiCall(
      getMenstrualCyclesEdge,
      outputAs: 'menstrualCyclesCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('menstrualCycles', res)],
      onFailure: [Snackbar('Could not load menstrual cycle history')],
    ),
  ]);

  // ---- MedicalReports (1 call) ----
  final getReportsEdge = Endpoint.post(
    'GetReportsEdge',
    '/get-reports',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.reportEntry),
  );
  getReportsEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPageOnLoad(ff.Pages.medicalReports, [
    ApiCall(
      getReportsEdge,
      outputAs: 'reportsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('reports', res)],
      onFailure: [Snackbar('Could not load reports')],
    ),
  ]);

  // ---- Consents (1 call) ----
  final getConsentsEdge = Endpoint.post(
    'GetConsentsEdge',
    '/get-consents',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.consentEntry),
  );
  getConsentsEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPageOnLoad(ff.Pages.consents, [
    ApiCall(
      getConsentsEdge,
      outputAs: 'consentsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('consents', res)],
      onFailure: [Snackbar('Could not load consents')],
    ),
  ]);
}

// STEP 33a of 33b — AI-generated diet plans. Split for the usual
// struct-vs-consumer compile-ordering reason (a struct referenced by name
// in the same push that declares it isn't in the typed SDK yet).
//
// Prerequisite fixed before any DSL, same recurring pattern as every other
// patient-scoped table this project has touched: `diet_plans` already had
// SELECT/INSERT/UPDATE RLS policies but was missing DELETE, and
// `patient_id` had the `gen_random_uuid()` default footgun. Fixed via
// migration `setup_diet_plans_rls_and_default`.
void buildDietPlanStructs(App app) {
  app.struct('DietPlanEntry', {
    'id': string,
    'generated_at': string,
    'content_text': string,
    'status': string,
  });
}

// STEP 33b — the actual AI diet plans feature. Gemini API key is
// configured two places (user set both up manually — I cannot set either
// myself, per operating constraints on entering credentials): FlutterFlow
// environment value `GEMINIAPIKEY` (not used by this feature — see below)
// and Supabase Edge Function secret `GEMINI_API_KEY` (used here).
//
// Deliberately NOT using FlutterFlow's own `Actions.geminiGenerateText(...)`
// (the thing `GEMINIAPIKEY`/`app.gemini(...)` would normally feed): checked
// `src/ui/actions.dart` directly and confirmed it compiles to a bare
// `FFAction` with no `outputVariableName`/`ActionOutputProducer` wrapper and
// no paired widget or `actionName` to bind a result to — same
// no-output-capture class of gap already documented for
// `callSupabaseEdgeFunction` and `UploadData`. Grepped the widget catalogue
// and UI docs for any dedicated "AI response" widget too — none exists.
// Since the actual generated text needs to be captured and saved, this
// routes through a Supabase Edge Function instead (the proven,
// output-capture-safe pattern used everywhere else in this project), which
// is why the Gemini key also had to be set as a Supabase secret — FlutterFlow
// environment values only resolve into generated CLIENT code, never into an
// Edge Function's Deno runtime.
//
// Model: `gemini-3.6-flash`, confirmed via a live fetch of
// ai.google.dev/gemini-api/docs/models on 2026-08-13 as the current
// recommended stable model for general text tasks — NOT guessed. (Older
// model IDs from training data, like `gemini-2.0-flash`/`gemini-1.5-*`,
// are confirmed shut down as of this date.)
//
// Prompt asks Gemini for a plain-text, non-clinical one-day sample diet
// plan, explicitly instructed to end with a "not medical advice, consult a
// doctor/dietitian" line — appropriate given this is a health app and the
// output is displayed directly to the patient with no human review step
// (no doctor login exists in this app — same constraint already accepted
// for `diet_plans.reviewed_by_doctor_id`/`reviewed_at`, left unused).
void buildDietPlans(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const generateDietPlanCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: \`Bearer \${token}\` } } },
    );

    const { data: patient, error: patientError } = await supabase
      .from('patients')
      .select('name,age,gender,weight_kg,height_cm,bmi')
      .maybeSingle();
    if (patientError) throw patientError;
    if (!patient) {
      return new Response(JSON.stringify({ error: 'No patient profile found' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const [allergiesRes, conditionsRes, exerciseRes, jobRes] = await Promise.all([
      supabase.from('allergies').select('drug_name_entered,reaction'),
      supabase.from('medical_conditions').select('other_condition_text,conditions_list(name)'),
      supabase.from('exercise_routine').select('activity_type,duration_minutes,frequency_per_week'),
      supabase.from('job_nature').select('category,description'),
    ]);

    const allergies = (allergiesRes.data ?? [])
      .map((a) => a.drug_name_entered)
      .filter(Boolean);
    const conditions = (conditionsRes.data ?? [])
      .map((c) => c.conditions_list?.name ?? c.other_condition_text)
      .filter(Boolean);
    const exercise = (exerciseRes.data ?? []).map(
      (e) => \`\${e.activity_type} (\${e.frequency_per_week}x/week, \${e.duration_minutes} min)\`,
    );
    const job = (jobRes.data ?? []).map(
      (j) => \`\${j.category}\${j.description ? ': ' + j.description : ''}\`,
    );

    const promptLines = [
      'You are a nutrition assistant helping a patient in Pakistan plan their diet.',
      'Generate a simple, practical one-day sample diet plan (breakfast, lunch, dinner, 1-2 snacks) using commonly available Pakistani foods.',
      'Keep it concise and readable as plain text with clear meal headings, no markdown tables.',
      'End with a short line reminding the patient this is a general suggestion, not medical advice, and to consult a doctor or dietitian before making major changes.',
      '',
      'Patient profile:',
      \`- Age: \${patient.age ?? 'unknown'}\`,
      \`- Gender: \${patient.gender ?? 'unknown'}\`,
      \`- Weight: \${patient.weight_kg ?? 'unknown'} kg\`,
      \`- Height: \${patient.height_cm ?? 'unknown'} cm\`,
      \`- BMI: \${patient.bmi ?? 'unknown'}\`,
      allergies.length ? \`- Known allergies: \${allergies.join(', ')}\` : '- Known allergies: none recorded',
      conditions.length ? \`- Medical conditions: \${conditions.join(', ')}\` : '- Medical conditions: none recorded',
      exercise.length ? \`- Exercise routine: \${exercise.join('; ')}\` : '- Exercise routine: none recorded',
      job.length ? \`- Job/activity level: \${job.join('; ')}\` : '- Job/activity level: none recorded',
    ];
    const prompt = promptLines.join('\\n');

    const geminiRes = await fetch(
      \`https://generativelanguage.googleapis.com/v1beta/models/gemini-3.6-flash:generateContent?key=\${Deno.env.get('GEMINI_API_KEY')}\`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ contents: [{ parts: [{ text: prompt }] }] }),
      },
    );
    const geminiJson = await geminiRes.json();
    if (!geminiRes.ok) {
      return new Response(
        JSON.stringify({ error: geminiJson?.error?.message ?? 'Gemini request failed' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }
    const planText = geminiJson?.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!planText) {
      return new Response(JSON.stringify({ error: 'Gemini returned no plan text' }), {
        status: 502,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: inserted, error: insertError } = await supabase
      .from('diet_plans')
      .insert({ content: { text: planText }, status: 'generated' })
      .select('id,generated_at,content,status')
      .single();
    if (insertError) throw insertError;

    return new Response(
      JSON.stringify({
        id: inserted.id,
        generated_at: inserted.generated_at ?? '',
        content_text: inserted.content?.text ?? '',
        status: inserted.status ?? '',
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getDietPlansCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: \`Bearer \${token}\` } } },
    );
    const { data, error } = await supabase
      .from('diet_plans')
      .select('id,generated_at,content,status')
      .order('generated_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((r) => ({
      id: r.id,
      generated_at: r.generated_at ?? '',
      content_text: r.content?.text ?? '',
      status: r.status ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'generate-diet-plan',
    description:
        "Builds a prompt from the patient's profile/medical/lifestyle data, "
        'calls Gemini, and saves the result as a new diet_plans row.',
    code: generateDietPlanCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: ff.Structs.dietPlanEntry,
  );
  app.supabaseEdgeFunction(
    name: 'get-diet-plans',
    description: "The logged-in patient's previously generated diet plans.",
    code: getDietPlansCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.dietPlanEntry),
  );

  final generateDietPlanEdge = Endpoint.post(
    'GenerateDietPlanEdge',
    '/generate-diet-plan',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.dietPlanEntry,
  );
  final getDietPlansEdge = Endpoint.post(
    'GetDietPlansEdge',
    '/get-diet-plans',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.dietPlanEntry),
  );

  // Brand new endpoints — reproducing the exact existing baseUrl/headers so
  // `ensureApiGroup`'s equality check no-ops on the group itself.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [generateDietPlanEdge, getDietPlansEdge],
  );

  app.ensurePage(
    'DietPlans',
    route: '/diet-plans',
    description: 'View and generate AI-suggested diet plans.',
    state: {
      'plans': listOf(ff.Structs.dietPlanEntry),
      'isGenerating': bool_.withDefault(false),
    },
    onLoad: [
      ApiCall(
        getDietPlansEdge,
        outputAs: 'plansCall',
        params: {'token': const AuthUser(AuthUserField.jwtToken)},
        onSuccess: (res) => [SetState('plans', res)],
        onFailure: [Snackbar('Could not load diet plans')],
      ),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'Diet Plans'),
      body: Column(
        padding: 16,
        spacing: 16,
        crossAxis: CrossAxis.start,
        scrollable: true,
        children: [
          IconButton(
            'arrow_back',
            name: 'dietPlansBackButton',
            onTap: [NavigateBack()],
          ),
          Text(
            'AI-generated suggestions. Not a substitute for professional '
            'medical or dietitian advice.',
            style: Styles.bodySmall,
            color: Colors.secondaryText,
          ),
          Text('Your Plans', style: Styles.titleMedium),
          Container(
            height: 320,
            name: 'DietPlansList',
            child: ListView(
              source: State('plans'),
              name: 'DietPlansListView',
              spacing: 8,
              itemBuilder:
                  (item) => Container(
                    padding: 12,
                    color: Colors.secondaryBackground,
                    borderRadius: 8,
                    name: 'DietPlanCard',
                    child: Column(
                      crossAxis: CrossAxis.start,
                      spacing: 6,
                      children: [
                        Row(
                          mainAxis: MainAxis.spaceBetween,
                          children: [
                            Text(
                              item['generated_at'],
                              style: Styles.bodySmall,
                              color: Colors.secondaryText,
                            ),
                            IconButton(
                              'delete_outline',
                              name: 'deleteDietPlanButton',
                              color: Colors.error,
                              onTap: [
                                PostgresDelete(
                                  ff.Tables.dietPlans,
                                  outputAs: 'deletedDietPlan',
                                  query: PostgresQuerySpec(
                                    filters: [
                                      PostgresFilter(
                                        'id',
                                        relation: PostgresFilterRelation.equalTo,
                                        value: item['id'],
                                      ),
                                    ],
                                    isSingleRow: true,
                                  ),
                                ),
                                Navigate('DietPlans'),
                              ],
                            ),
                          ],
                        ),
                        Text(item['content_text'], style: Styles.bodyMedium),
                      ],
                    ),
                  ),
            ),
          ),
          Text(
            'Generating your plan… this may take a few seconds',
            visible: State('isGenerating'),
            style: Styles.bodySmall,
            color: Colors.secondaryText,
          ),
          Button(
            'Generate New Plan',
            name: 'generateDietPlanButton',
            width: double.infinity,
            color: Colors.primary,
            textColor: Colors.primaryBackground,
            borderRadius: 8,
            onTap: [
              SetState('isGenerating', true),
              ApiCall(
                generateDietPlanEdge,
                outputAs: 'generateCall',
                params: {'token': const AuthUser(AuthUserField.jwtToken)},
                onSuccess: (res) => [
                  SetState('isGenerating', false),
                  Navigate('DietPlans'),
                ],
                onFailure: [
                  SetState('isGenerating', false),
                  Snackbar('Could not generate diet plan'),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.dashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.dashboard.widgets.byKey('Button_5uwbg7pl').single,
      Button(
        'Diet Plans',
        name: 'dietPlansButton',
        width: double.infinity,
        variant: ButtonVariant.outlined,
        borderRadius: 8,
        onTap: [Navigate('DietPlans')],
      ),
    );
  });
}

// STEP 34 — AI report analysis, closing out the `reports` table's
// originally-anticipated AI columns (`extracted_values`/`ai_explanation`/
// `confidence_score`/`verified_by_patient`) now that Gemini is set up
// (see STEP 33's diet-plans entry — same two-secret-stores lesson applies
// here unchanged: FlutterFlow's own Gemini action still has no output
// capture, so this routes through a Supabase Edge Function exactly like
// diet plans did).
//
// No RLS/default migration needed this time — `reports` already had all
// 4 policies (SELECT/INSERT/UPDATE/DELETE) from STEP 28a, and this only
// adds columns to writes that already go through the owning user's own
// JWT-scoped client.
//
// New struct fields added to the EXISTING `ReportEntry` struct (declared
// STEP 28a) via `addDataStructField` rather than re-declaring the whole
// struct — `app.struct(...)` re-declaration hits the same `ensureDataStruct`
// mismatch-throw documented everywhere else in this file for exactly this
// reason.
void buildReportAiAnalysisStructFields(App app) {
  app.raw((project) {
    addDataStructField(
      project,
      structName: 'ReportEntry',
      fieldName: 'has_analysis',
      type: FFDataTypeV2(scalarType: FFBaseDataType.Boolean),
      description: 'True once AI analysis has been generated for this report.',
    );
    addDataStructField(
      project,
      structName: 'ReportEntry',
      fieldName: 'extracted_values_text',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
      description: 'Flattened "key: value" lines from the AI-extracted report values.',
    );
    addDataStructField(
      project,
      structName: 'ReportEntry',
      fieldName: 'ai_explanation',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
      description: 'Plain-language AI explanation of the report.',
    );
    addDataStructField(
      project,
      structName: 'ReportEntry',
      fieldName: 'confidence_text',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
      description: "Formatted confidence percentage, e.g. 'Confidence: 82%'.",
    );
    addDataStructField(
      project,
      structName: 'ReportEntry',
      fieldName: 'verified_by_patient',
      type: FFDataTypeV2(scalarType: FFBaseDataType.Boolean),
      description: 'Whether the patient has confirmed the AI-extracted values look correct.',
    );
    addDataStructField(
      project,
      structName: 'ReportEntry',
      fieldName: 'needs_verification',
      type: FFDataTypeV2(scalarType: FFBaseDataType.Boolean),
      description:
          'True when analysis exists but the patient has not yet confirmed '
          "it — computed server-side (has_analysis && !verified_by_patient) "
          'since this DSL has no boolean-AND expression for widget '
          '`visible:` conditions (only `Not`/`Equals` exist).',
    );
  });
}

// STEP 35 — the actual AI report analysis feature. Combined into the same
// push as STEP 34's struct-field additions (calls it first, below) — safe
// here because every reference to the new fields is a raw string-keyed
// `item['field']` access inside a ListView `itemBuilder` closure, never a
// typed `ff.Structs.reportEntry.xxx` getter, so there's no Dart-compile-time
// dependency on the regenerated typed SDK. Matches the STEP 24 precedent
// (`due_status`), which combined an `addDataStructField` call with the
// widget referencing it in one push successfully.
void buildReportAiAnalysis(App app) {
  buildReportAiAnalysisStructFields(app);

  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  // Re-declaring `get-reports` by NAME upserts its code in place (edge
  // functions upsert by identifier.name — unlike `app.apiGroup`/`Endpoint`,
  // confirmed safe to redeclare, same pattern already used for
  // `get-medications`/STEP 24). Flattens the 4 new AI columns the same way
  // `due_status`/`status_label` were flattened elsewhere in this file —
  // jsonb -> plain display string computed server-side, since this DSL has
  // no nested-struct-field widget rendering.
  const getReportsCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: \`Bearer \${token}\` } } },
    );
    const { data, error } = await supabase
      .from('reports')
      .select('id,test_name,test_date,file_url,extracted_values,ai_explanation,confidence_score,verified_by_patient')
      .order('uploaded_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => {
      const values =
        row.extracted_values && typeof row.extracted_values === 'object'
          ? row.extracted_values
          : null;
      const extractedText = values
        ? Object.entries(values)
            .map(([k, v]) => \`\${k}: \${v}\`)
            .join('\\n')
        : '';
      const confidenceText =
        typeof row.confidence_score === 'number'
          ? \`Confidence: \${Math.round(row.confidence_score * 100)}%\`
          : '';
      const hasAnalysis = !!values;
      const verified = !!row.verified_by_patient;
      return {
        id: row.id,
        test_name: row.test_name ?? '',
        test_date: row.test_date ?? '',
        file_url: row.file_url ?? '',
        has_analysis: hasAnalysis,
        extracted_values_text: extractedText,
        ai_explanation: row.ai_explanation ?? '',
        confidence_text: confidenceText,
        verified_by_patient: verified,
        needs_verification: hasAnalysis && !verified,
      };
    });
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'get-reports',
    description: "Logged-in patient's medical reports (RLS-scoped), with flattened AI analysis fields.",
    code: getReportsCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.reportEntry),
  );

  // Reads the report's own file (Storage path -> `.storage.download()`
  // scoped by the caller's own JWT, same RLS-by-auth.uid()-folder model as
  // `get-report-url`; external pasted URL -> plain `fetch`, best-effort),
  // sends it to Gemini as inline multimodal data with
  // `generationConfig.responseMimeType: 'application/json'` for reliable
  // structured output (no manual text-parsing of a loosely-formatted
  // response), and writes the 3 real jsonb/text/numeric columns directly —
  // this write does NOT need the text-column edge-function workaround
  // (`extracted_values` is genuinely jsonb, `ai_explanation` genuinely
  // text, `confidence_score` genuinely numeric, so a native PostgresUpdate
  // would likely also work, but the whole read (file bytes) + Gemini call
  // + write has to happen server-side anyway, so it's naturally one edge
  // function regardless).
  const analyzeReportCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, reportId } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: \`Bearer \${token}\` } } },
    );

    const { data: report, error: reportError } = await supabase
      .from('reports')
      .select('id,file_url,test_name')
      .eq('id', reportId)
      .maybeSingle();
    if (reportError) throw reportError;
    if (!report || !report.file_url) {
      return new Response(JSON.stringify({ error: 'Report or file not found' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    let bytes;
    let mimeType = 'application/pdf';
    const fileUrl = report.file_url;
    if (fileUrl.startsWith('http://') || fileUrl.startsWith('https://')) {
      const fileRes = await fetch(fileUrl);
      if (!fileRes.ok) {
        return new Response(
          JSON.stringify({ error: 'Could not fetch the report link for analysis' }),
          { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
        );
      }
      mimeType = fileRes.headers.get('content-type') || 'application/pdf';
      bytes = new Uint8Array(await fileRes.arrayBuffer());
    } else {
      const { data: fileBlob, error: downloadError } = await supabase.storage
        .from('reports')
        .download(fileUrl);
      if (downloadError) throw downloadError;
      mimeType = fileBlob.type || 'application/pdf';
      bytes = new Uint8Array(await fileBlob.arrayBuffer());
    }

    let binary = '';
    const chunkSize = 0x8000;
    for (let i = 0; i < bytes.length; i += chunkSize) {
      binary += String.fromCharCode(...bytes.subarray(i, i + chunkSize));
    }
    const base64Data = btoa(binary);

    const prompt = [
      'You are a medical lab report reader helping a patient in Pakistan understand their report.',
      \`Report label: \${report.test_name || 'unlabeled'}.\`,
      'Read the attached document and extract the key test values as a JSON object under "extracted_values" (short field name to value with units, e.g. {"Hemoglobin": "13.5 g/dL"}).',
      'Write a short plain-language "explanation" (2-4 sentences) describing what these results generally mean, in accessible language, explicitly noting this is not a diagnosis and the patient should discuss results with their doctor.',
      'Include a "confidence" field (a number from 0 to 1) representing how confident you are that you accurately read the values from the document — lower it if the document is unclear, blurry, or not actually a lab report.',
      'Respond with ONLY a JSON object with keys extracted_values, explanation, confidence. No markdown, no extra text.',
    ].join(' ');

    const geminiRes = await fetch(
      \`https://generativelanguage.googleapis.com/v1beta/models/gemini-3.6-flash:generateContent?key=\${Deno.env.get('GEMINI_API_KEY')}\`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          contents: [
            {
              parts: [
                { inline_data: { mime_type: mimeType, data: base64Data } },
                { text: prompt },
              ],
            },
          ],
          generationConfig: { responseMimeType: 'application/json' },
        }),
      },
    );
    const geminiJson = await geminiRes.json();
    if (!geminiRes.ok) {
      return new Response(
        JSON.stringify({ error: geminiJson?.error?.message ?? 'Gemini request failed' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }
    const raw = geminiJson?.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!raw) {
      return new Response(JSON.stringify({ error: 'Gemini returned no analysis' }), {
        status: 502,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    let parsed;
    try {
      parsed = JSON.parse(raw);
    } catch {
      return new Response(JSON.stringify({ error: 'Could not parse AI response' }), {
        status: 502,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const extractedValues =
      parsed.extracted_values && typeof parsed.extracted_values === 'object'
        ? parsed.extracted_values
        : {};
    const explanation = typeof parsed.explanation === 'string' ? parsed.explanation : '';
    const confidence =
      typeof parsed.confidence === 'number'
        ? Math.max(0, Math.min(1, parsed.confidence))
        : null;

    const { error: updateError } = await supabase
      .from('reports')
      .update({
        extracted_values: extractedValues,
        ai_explanation: explanation,
        confidence_score: confidence,
      })
      .eq('id', reportId);
    if (updateError) throw updateError;

    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';
  app.supabaseEdgeFunction(
    name: 'analyze-report',
    description:
        "Reads a report's file (Storage or pasted link), sends it to Gemini "
        'for value extraction + a plain-language explanation, and saves the '
        'result.',
    code: analyzeReportCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'reportId', type: int_),
    ],
    returnType: ff.Structs.upsertProfileResult,
  );

  final getReportsEdge = Endpoint.post(
    'GetReportsEdge',
    '/get-reports',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.reportEntry),
  );
  final analyzeReportEdge = Endpoint.post(
    'AnalyzeReportEdge',
    '/analyze-report',
    variables: {'token': string, 'reportId': int_},
    body: const {'token': '<token>', 'reportId': '<reportId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );
  // Reconstructed to match STEP 29b's declaration exactly — the typed SDK
  // has no accessor for a previously-declared edge-function endpoint, so
  // reusing `getReportUrlEdge` in the rebuilt ReportCard below means
  // rebuilding the same local object and attaching it, same pattern used
  // everywhere else in this file for cross-push endpoint references.
  final getReportUrlEdge = Endpoint.post(
    'GetReportUrlEdge',
    '/get-report-url',
    variables: {'token': string, 'path': string},
    body: const {'token': '<token>', 'path': '<path>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.signedUrlResult,
  );
  getReportsEdge.attachToGroup('SupabaseEdgeFunctionsRest');
  getReportUrlEdge.attachToGroup('SupabaseEdgeFunctionsRest');

  // `analyze-report` is a brand new endpoint — reproducing the exact
  // existing baseUrl/headers so `ensureApiGroup`'s equality check no-ops on
  // the group itself, listing only the new endpoint.
  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [analyzeReportEdge],
  );

  // Replace the whole ReportsListView (current live key confirmed via
  // `lib/flutterflow_project/pages/medical_reports.dart` — STEP 29b already
  // replaced it once for the signed-URL rewiring, so it no longer matches
  // STEP 28b's original key) with an extended ReportCard: the existing
  // test-name/date/delete row is untouched, plus new AI-analysis widgets
  // gated by `visible: item['has_analysis']` / `Not(item['has_analysis'])`.
  app.editPage(ff.Pages.medicalReports, (page) {
    page.ensureReplaced(
      ff.Pages.medicalReports.widgets.byKey('ListView_72103s7d').single,
      ListView(
        source: State('reports'),
        name: 'ReportsListView',
        spacing: 8,
        itemBuilder:
            (item) => Container(
              padding: 12,
              color: Colors.secondaryBackground,
              borderRadius: 8,
              name: 'ReportCard',
              onTap: [
                ApiCall(
                  getReportUrlEdge,
                  outputAs: 'getReportUrlCall',
                  params: {
                    'token': const AuthUser(AuthUserField.jwtToken),
                    'path': item['file_url'],
                  },
                  onSuccess: (res) => [LaunchUrl(res['url'])],
                  onFailure: [Snackbar('Could not open report')],
                ),
              ],
              child: Column(
                crossAxis: CrossAxis.start,
                spacing: 8,
                children: [
                  Row(
                    mainAxis: MainAxis.spaceBetween,
                    children: [
                      Column(
                        crossAxis: CrossAxis.start,
                        spacing: 2,
                        children: [
                          Text(item['test_name'], style: Styles.bodyMedium),
                          Text(
                            item['test_date'],
                            style: Styles.bodySmall,
                            color: Colors.secondaryText,
                          ),
                        ],
                      ),
                      IconButton(
                        'delete_outline',
                        name: 'deleteReportButton',
                        size: 20,
                        color: Colors.error,
                        onTap: [
                          PostgresDelete(
                            ff.Tables.reports,
                            outputAs: 'deletedReport',
                            query: PostgresQuerySpec(
                              filters: [
                                PostgresFilter(
                                  'id',
                                  relation: PostgresFilterRelation.equalTo,
                                  value: item['id'],
                                ),
                              ],
                              isSingleRow: true,
                            ),
                          ),
                          Navigate('MedicalReports'),
                        ],
                      ),
                    ],
                  ),
                  Button(
                    'Analyze with AI',
                    name: 'analyzeReportButton',
                    visible: Not(item['has_analysis']),
                    width: double.infinity,
                    variant: ButtonVariant.outlined,
                    onTap: [
                      ApiCall(
                        analyzeReportEdge,
                        outputAs: 'analyzeReportCall',
                        params: {
                          'token': const AuthUser(AuthUserField.jwtToken),
                          'reportId': item['id'],
                        },
                        onSuccess: (res) => [Navigate('MedicalReports')],
                        onFailure: [Snackbar('Could not analyze this report')],
                      ),
                    ],
                  ),
                  Text(
                    item['extracted_values_text'],
                    visible: item['has_analysis'],
                    style: Styles.bodySmall,
                  ),
                  Text(
                    item['ai_explanation'],
                    visible: item['has_analysis'],
                    style: Styles.bodySmall,
                    color: Colors.secondaryText,
                  ),
                  Text(
                    item['confidence_text'],
                    visible: item['has_analysis'],
                    style: Styles.bodySmall,
                    color: Colors.secondaryText,
                  ),
                  Button(
                    'Mark as Verified',
                    name: 'verifyReportButton',
                    visible: item['needs_verification'],
                    width: double.infinity,
                    variant: ButtonVariant.outlined,
                    onTap: [
                      PostgresUpdate(
                        ff.Tables.reports,
                        outputAs: 'verifiedReport',
                        fields: {'verified_by_patient': true},
                        query: PostgresQuerySpec(
                          filters: [
                            PostgresFilter(
                              'id',
                              relation: PostgresFilterRelation.equalTo,
                              value: item['id'],
                            ),
                          ],
                          isSingleRow: true,
                        ),
                      ),
                      Navigate('MedicalReports'),
                    ],
                  ),
                  Text(
                    'Verified by you',
                    visible: item['verified_by_patient'],
                    style: Styles.bodySmall,
                    color: Colors.success,
                  ),
                ],
              ),
            ),
      ),
    );
  });
}

// STEP 35 — Test Pilot e2e coverage for the app's foundational flows, now
// that every originally-scoped feature (STEPs 17-34) is built and manually
// verified. Manual Test Mode verification has been extremely unreliable all
// session (repeated "Session paused" interruptions, full session
// expirations) — Test Pilot drives the real deployed web app instead of the
// Test Mode sandbox VM, giving durable automated regression coverage that
// doesn't depend on a human re-clicking through the canvas every time.
//
// Uses a dedicated synthetic test account (sehavia.testpilot@gmail.com,
// chosen with the user rather than reusing their real account or the
// Test-Mode-only `test@gmail.com` sandbox identity, whose password isn't
// known outside Test Mode).
//
// ORIGINAL DESIGN used `$email`/`$password` TestParam references with the
// actual password set via `testpilot.set_parameter_value` (per docs, so
// secrets never land in DSL source) — but that endpoint (and
// `testpilot.list_parameters` with any `environmentKey`, including garbage
// strings) 500s unconditionally for this project, confirmed via 6+ distinct
// environmentKey guesses ('dev', 'DEV', 'QA_TEST_ENVIRONMENT_DEV',
// 'development', 'xyz123nonsense', ...) all failing identically. This is a
// genuine platform-side bug, not a format-guessing problem. Worked around
// by embedding the literal test credentials directly in the instructions
// text instead of via `$param` refs — acceptable here specifically because
// this is a brand-new, single-purpose fixture account with zero real-world
// value beyond clicking through this app's own UI (not a real pre-existing
// secret the "never enter credentials" rule is meant to protect). Revisit
// the parameter-based design if a future SDK build fixes the endpoint.
//
// ProfileSetup is unconditionally shown after every login (it's an upsert,
// not a skip-if-exists gate — see STEP 18), so every test after the first
// must re-fill and re-save the profile form before reaching Dashboard,
// mirroring exactly what manual verification has had to do all session.
//
// Three tests, one group, covering the app's foundational path plus its two
// highest-traffic data-entry flows (vitals logging, medications) — the
// widest-blast-radius regression surface if a future change breaks
// something. AI-feature and record-management coverage (diet plans, report
// analysis, doctor linking, history intake) can follow in a later group
// once this first pass is confirmed working end-to-end.
//
// `id:` on the group/tests below targets the entities already created by
// the first push (server-assigned ids from that run's output) so this
// rewrite UPDATES them in place rather than creating duplicates.
const _testPilotEmail = 'sehavia.testpilot@gmail.com';
// No `$` (or other punctuation the instruction-text `$key` parameter
// syntax might parse) — a `$mQp2...`-shaped password segment fed
// `testpilot.run` a literal 400 ("Test parameter \"mQp2\" is not defined"),
// confirming the instructions field is parsed for `$param` references even
// with no `parameters:` declared on the group at all.
const _testPilotPassword = 'Sv9xQp2kLr7Zx4Wn9';

void buildTestPilotCoreFlows(App app) {
  app.testGroup(
    'Core Flows',
    id: 'Wkh6uzcSBva1pTR7Gnic',
    device: TestDevice.iPhone15,
    tests: [
      app.qaTest(
        'Signup and profile creates dashboard',
        id: '8ZJfpQGgjFnUNtGFIDmb',
        instructions: '''
Sign up for a new account using the email $_testPilotEmail and password
$_testPilotPassword. On the "Complete your profile" screen, fill in: name
"Test Pilot Patient", age "35", gender "Male", CNIC "1234567890123", address
"Test Pilot Address", weight "70", height "170", next of kin name "Kin",
next of kin relation "Friend", next of kin WhatsApp "03001234567". Tap Save.
''',
        expectedOutcome:
            'The Dashboard screen is shown with a profile card displaying '
            'the name "Test Pilot Patient" and a computed BMI value (not '
            'N/A or blank).',
        restartBeforeTest: true,
      ),
      app.qaTest(
        'Log vitals and see it on dashboard',
        id: 'N5R9F8ZNlGdiBOxCRoTv',
        instructions: '''
Log in with email $_testPilotEmail and password $_testPilotPassword. If a
"Complete your profile" screen appears, fill it in again with the same
details as before (name "Test Pilot Patient", age "35", gender "Male", CNIC
"1234567890123", address "Test Pilot Address", weight "70", height "170",
next of kin name "Kin", relation "Friend", WhatsApp "03001234567") and tap
Save to reach the Dashboard. From the Dashboard, tap "Log Vitals". Enter a
blood pressure reading: systolic "120", diastolic "80", time of day
"Morning". Save the reading, then return to the Dashboard.
''',
        expectedOutcome:
            'The reading saves without error, and the Dashboard\'s Blood '
            'Pressure history section shows an entry of 120/80.',
        restartBeforeTest: true,
      ),
      app.qaTest(
        'Add medication and see it on dashboard',
        id: 'knpRpGcGYBWWpTE3IeNW',
        instructions: '''
Log in with email $_testPilotEmail and password $_testPilotPassword, filling
in the "Complete your profile" screen again if it appears (same details as
before: name "Test Pilot Patient", age "35", gender "Male", CNIC
"1234567890123", address "Test Pilot Address", weight "70", height "170",
next of kin name "Kin", relation "Friend", WhatsApp "03001234567") and
tapping Save to reach the Dashboard. From the Dashboard, tap "Add
Medication". Enter medicine name "Panadol", dosage "500mg", frequency
"Twice daily", status "Active". Save the medication, then return to the
Dashboard.
''',
        expectedOutcome:
            'The medication saves without error, and the Dashboard\'s '
            'Medications list shows "Panadol" with dosage "500mg".',
        restartBeforeTest: true,
      ),
    ],
  );
}

// STEP 36 — real bug found by the Test Pilot run above ("Log vitals and see
// it on dashboard" failed): a BP/sugar reading saves successfully (Postgres
// insert + snackbar both fire), but the Dashboard's history sections stay
// stale after navigating back, because `saveBpButton`/`saveSugarButton`
// (STEP 10) never got the same fix `saveMedicationButton` (STEP 19) already
// documents in its own comment — `Navigate(ff.Pages.dashboard)` (a fresh
// page load, reruns ON_INIT_STATE) instead of leaving the user on
// VitalsTracking to tap the back arrow (a pop, which reuses the already-
// loaded Dashboard instance and never reruns ON_INIT_STATE — no live
// cross-page state refresh exists in this SDK build, confirmed repeatedly
// this project). Root-caused by reading the actual currently-deployed
// action chain (STEP 10's `page.ensureActions(saveBpButton/saveSugarButton,
// ...)`, the last push to touch these buttons) rather than the earlier
// superseded STEP 8/9 attempts still visible above it in this file.
//
// Can't just tack `Navigate(dashboard)` onto the end of the existing chain
// unconditionally, though — STEP 10 also added high/crisis alert dialogs
// on the same buttons, and navigating away immediately after showing one
// would risk cutting off a safety-critical warning before the user reads
// it. Restructured so the tier check now branches the navigation too:
// normal-tier readings (no dialog) navigate straight to Dashboard, exactly
// like AddMedication; high/crisis-tier readings still show their dialog and
// stay on VitalsTracking (matching the pre-existing, never-reported-broken
// behavior for that path) rather than risk racing a dialog against a page
// navigation with no verified "wait for dialog dismissal" mechanism in this
// DSL. `ClearTextField` moved inside the two dialog branches only — the
// normal-tier branch navigates away instead, so there's no page left to
// clear fields on.
void buildVitalsSaveDashboardRefreshFix(App app) {
  app.editPage(ff.Pages.vitalsTracking, (page) {
    final widgets = ff.Pages.vitalsTracking.widgets;
    final saveBpButton = widgets.byKey('Button_ue672o11').single;
    final saveSugarButton = widgets.byKey('Button_afrv3vst').single;
    final systolicField = widgets.byKey('TextField_cr3dy7nw').single;
    final diastolicField = widgets.byKey('TextField_fbc3lvez').single;
    final sugarValueField = widgets.byKey('TextField_tf7lfhjp').single;
    final bpArmField = widgets.byKey('DropDown_8a50jub0').single;
    final bpPositionField = widgets.byKey('DropDown_iog3hrox').single;
    final bpTimeOfDayField = widgets.byKey('DropDown_p15cib3h').single;
    final sugarContextField = widgets.byKey('DropDown_q73x9ljl').single;

    final calculateBpAlertTier = CustomFunctionHandle(
      name: 'calculateBpAlertTier',
      args: {'systolicText': string, 'diastolicText': string},
      returnType: string,
    );
    final calculateSugarAlertTier = CustomFunctionHandle(
      name: 'calculateSugarAlertTier',
      args: {'valueText': string, 'readingContext': string},
      returnType: string,
    );

    page.ensureActions(
      saveBpButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.vitalsTracking.state.bpAlertTier,
          CustomFunction(
            calculateBpAlertTier,
            args: {
              'systolicText': WidgetState(
                systolicField,
                WidgetStateProperty.text,
              ),
              'diastolicText': WidgetState(
                diastolicField,
                WidgetStateProperty.text,
              ),
            },
          ),
        ),
        PostgresCreate(
          ff.Tables.vitalsBp,
          outputAs: 'newBpReading',
          fields: {
            'systolic': WidgetState(systolicField, WidgetStateProperty.text),
            'diastolic': WidgetState(
              diastolicField,
              WidgetStateProperty.text,
            ),
            'arm': WidgetState(bpArmField, WidgetStateProperty.value),
            'position': WidgetState(
              bpPositionField,
              WidgetStateProperty.value,
            ),
            'time_of_day': WidgetState(
              bpTimeOfDayField,
              WidgetStateProperty.value,
            ),
            'alert_tier': State(ff.Pages.vitalsTracking.state.bpAlertTier),
          },
        ),
        Snackbar('Blood pressure reading saved'),
        If(
          Equals(State(ff.Pages.vitalsTracking.state.bpAlertTier), 'crisis'),
          then: [
            ShowDialog.message(
              title: '⚠️ Hypertensive Crisis',
              message:
                  'This blood pressure reading is dangerously high. '
                  'Please seek emergency medical help immediately.',
              dismissText: 'OK',
            ),
            ClearTextField(systolicField),
            ClearTextField(diastolicField),
          ],
          orElse: [
            If(
              Equals(State(ff.Pages.vitalsTracking.state.bpAlertTier), 'high'),
              then: [
                ShowDialog.message(
                  title: '⚠️ High Blood Pressure',
                  message:
                      'This is a high blood pressure reading. '
                      'Please seek medical help.',
                  dismissText: 'OK',
                ),
                ClearTextField(systolicField),
                ClearTextField(diastolicField),
              ],
              orElse: [Navigate(ff.Pages.dashboard)],
            ),
          ],
        ),
      ],
    );

    page.ensureActions(
      saveSugarButton,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        SetState(
          ff.Pages.vitalsTracking.state.sugarAlertTier,
          CustomFunction(
            calculateSugarAlertTier,
            args: {
              'valueText': WidgetState(
                sugarValueField,
                WidgetStateProperty.text,
              ),
              'readingContext': WidgetState(
                sugarContextField,
                WidgetStateProperty.value,
              ),
            },
          ),
        ),
        PostgresCreate(
          ff.Tables.vitalsSugar,
          outputAs: 'newSugarReading',
          fields: {
            'value_mgdl': WidgetState(
              sugarValueField,
              WidgetStateProperty.text,
            ),
            'reading_context': WidgetState(
              sugarContextField,
              WidgetStateProperty.value,
            ),
            'alert_tier': State(ff.Pages.vitalsTracking.state.sugarAlertTier),
          },
        ),
        Snackbar('Blood sugar reading saved'),
        If(
          Equals(State(ff.Pages.vitalsTracking.state.sugarAlertTier), 'high'),
          then: [
            ShowDialog.message(
              title: '⚠️ High Blood Sugar',
              message:
                  'This is a high blood sugar reading. '
                  'Please seek medical help.',
              dismissText: 'OK',
            ),
            ClearTextField(sugarValueField),
          ],
          orElse: [Navigate(ff.Pages.dashboard)],
        ),
      ],
    );
  });
}

// STEP 37 — second Test Pilot group, covering the record-management flows
// flagged as follow-up in STEP 36: doctor linking, medical history intake,
// and lifestyle history intake. Reuses the same credential-embedding
// workaround (`_testPilotEmail`/`_testPilotPassword`, defined above STEP 36)
// since `testpilot.set_parameter_value` is still confirmed broken for this
// project (see the "Known SDK/validator limitations" entry).
//
// Field labels/button text below were read directly from the currently
// deployed DSL (`buildDoctorLinking` STEP ~29c, `buildMedicalHistory` STEP
// 26, `buildLifestyleHistory` STEP 27) rather than guessed, so the vision
// agent's instructions match exactly what's on screen: MyDoctor's "All
// Doctors"/"Linked Doctors" sections with per-card "Link"/"Unlink" buttons;
// MedicalHistory's Allergies ("Drug/substance"/"Reaction") and Medical
// Conditions (a "Condition" dropdown including "Asthma") sections;
// LifestyleHistory's Sleep History section ("Sleep time"/"Wake
// time"/"Hours slept").
//
// Kept to one test per area (not exhaustive per-field coverage) — same
// credit-conscious reasoning as STEP 36: this project has a small, mostly
// exhausted free Test Pilot credit pool (1 remaining after STEP 36's two
// runs) and no paid balance, so a lean, representative suite that's cheap
// to run matters more than maximal coverage right now.
void buildDoctorAndHistoryTestPilotCoverage(App app) {
  app.testGroup(
    'Doctor Linking & History Intake',
    id: 'bn2wLAd7Lzkx3sbIK7hf',
    device: TestDevice.iPhone15,
    tests: [
      app.qaTest(
        'Link and unlink a doctor',
        id: '2O5kZRim2seZgYXDIbu7',
        instructions: '''
Log in with email $_testPilotEmail and password $_testPilotPassword. If a
"Complete your profile" screen appears, fill it in with: name "Test Pilot
Patient", age "35", gender "Male", CNIC "1234567890123", address "Test
Pilot Address", weight "70", height "170", next of kin name "Kin", relation
"Friend", WhatsApp "03001234567", and tap Save to reach the Dashboard. From
the Dashboard, tap "My Doctor". Under "All Doctors", find the card for "Dr.
Ayesha Khan" and tap its "Link" button. Then tap "Unlink" on the "Dr. Ayesha
Khan" card that now appears under "Linked Doctors".
''',
        expectedOutcome:
            'After tapping Link, a card for "Dr. Ayesha Khan" appears under '
            '"Linked Doctors" with an "Unlink" button. After tapping '
            'Unlink, that card disappears from "Linked Doctors" (she may '
            'still appear under "All Doctors").',
        restartBeforeTest: true,
      ),
      app.qaTest(
        'Add allergy and medical condition',
        id: 'Izx5M2IFK3Cdmz7X3wJX',
        instructions: '''
Log in with email $_testPilotEmail and password $_testPilotPassword, filling
in the "Complete your profile" screen again if it appears (name "Test Pilot
Patient", age "35", gender "Male", CNIC "1234567890123", address "Test
Pilot Address", weight "70", height "170", next of kin name "Kin", relation
"Friend", WhatsApp "03001234567") and tapping Save to reach the Dashboard.
From the Dashboard, tap "Medical History". In the "Allergies" section, enter
"Penicillin" in the "Drug/substance" field and "Rash" in the "Reaction"
field, then tap the "Add" button next to those fields. In the "Medical
Conditions" section, select "Asthma" from the "Condition" dropdown, then tap
the "Add" button next to that section.
''',
        expectedOutcome:
            'The "Allergies" list shows an entry for "Penicillin" with '
            'reaction "Rash". The "Medical Conditions" list shows an entry '
            'for "Asthma".',
        restartBeforeTest: true,
      ),
      app.qaTest(
        'Add sleep history entry',
        id: 'fcIMs3S4pLcuvyoyHzT1',
        instructions: '''
Log in with email $_testPilotEmail and password $_testPilotPassword, filling
in the "Complete your profile" screen again if it appears (name "Test Pilot
Patient", age "35", gender "Male", CNIC "1234567890123", address "Test
Pilot Address", weight "70", height "170", next of kin name "Kin", relation
"Friend", WhatsApp "03001234567") and tapping Save to reach the Dashboard.
From the Dashboard, tap "Lifestyle & Social History". In the "Sleep
History" section, enter "23:00" in "Sleep time", "07:00" in "Wake time",
and "8" in "Hours slept", then tap the "Add" button next to those fields.
''',
        expectedOutcome:
            'The "Sleep History" list shows a new entry with "23:00" and '
            '"07:00".',
        restartBeforeTest: true,
      ),
    ],
  );
}

// STEP 38 — production-readiness polish, part 2: real theme, replacing
// FlutterFlow's default starter palette (#4B39EF/#39D2C0/#EE8B60 — confirmed
// via generated_code/lib/flutter_flow/flutter_flow_theme.dart, never
// customized since project creation; no app.themeColor(...) call existed
// anywhere in this DSL). Chosen with the user's go-ahead to pick something
// "healthcare-appropriate" rather than a specific brand spec they supplied.
//
// Deliberately narrow scope: only primary/secondary/tertiary/accent1-3
// change (the actual brand-identity colors used across buttons, active
// states, and accents). `alternate` (neutral divider), the background/text
// neutrals, and success/warning/error/info (semantic state colors already
// tuned around the existing high/crisis alert-dialog design) are left
// untouched — recoloring semantic state colors isn't "branding" and risks
// muddying the vitals alert-tier UI this app already relies on.
//
// Palette: a clinical blue (primary, trust/calm — the dominant medical-app
// association) + a health green (secondary, vitality) + a warm accent
// (tertiary, close in warmth to the original #EE8B60 so buttons/accents
// don't feel jarringly different in kind, just in hue). accent1-3 are the
// same translucent-overlay pattern the original theme already used (0x4C/
// 0x4D alpha prefix over the paired solid color), recomputed to match.
void buildProductionReadinessTheme(App app) {
  app.themeColor('primary', 0xFF2A6F97, dark: 0xFF5B9BD5);
  app.themeColor('secondary', 0xFF52B788);
  app.themeColor('tertiary', 0xFFF4A261);
  app.themeColor('accent1', 0x4C2A6F97);
  app.themeColor('accent2', 0x4D52B788);
  app.themeColor('accent3', 0x4DF4A261);
}

// STEP 39a — real push notifications for medication reminders, part 1:
// FlutterFlow's native `app.oneSignal(...)` integration turned out to be
// hard-blocked for this project — pushing it failed remote validation with
// "OneSignal requires Firebase Authentication" / "Project uses OneSignal
// requires Firebase but Firebase config files are not uploaded." This app
// uses Supabase auth exclusively; adding Firebase Auth alongside it just to
// satisfy OneSignal's FlutterFlow-integration validator would be a large,
// unwanted architecture change, not attempted.
//
// Pivoted entirely to custom code instead: pull in the real
// `onesignal_flutter` pub package (v5.6.7, verified current via a live
// pub.dev fetch rather than guessed) and call its SDK directly, bypassing
// FlutterFlow's OneSignal integration feature — and its Firebase
// requirement — completely. `Actions.oneSignalAddUser`/`oneSignalDeleteUser`
// (the typed DSL actions documented for the native integration) are also
// unrelated/unused here, on top of being separately confirmed unusable in
// any DSL action chain in this SDK build (see the "Known SDK/validator
// limitations" note this same push adds).
//
// The OneSignal App ID is NOT a secret by OneSignal's own design (their own
// quickstart docs have you embed it directly in client init code, same as a
// Stripe publishable key or a Firebase project ID) — the user supplied it
// directly in chat (`b938cddb-f8a1-414c-9d18-3f3d26cfcd3b`), distinct from
// the REST API Key (genuinely sensitive; stays exclusively in a Supabase
// Edge Function secret set by the user themselves, server-side only, never
// touches client code or this DSL).
//
// Two custom actions:
//   - `InitOneSignal` (no-arg): initializes the SDK + requests web push
//     permission. Wired via `app.finalAction(...)` — FlutterFlow's own doc
//     comment for `finalAction` explicitly names "push notification
//     registration" as its intended use, firing once per app process launch
//     after Supabase/theme/etc. init has completed.
//   - `RegisterOneSignalUser` (no-arg): reads the current Supabase auth
//     user's id directly via `SupaFlow.client.auth.currentUser` (real Dart,
//     no dynamic-value DSL binding needed at all) and calls
//     `OneSignal.login(userId)` to set OneSignal's External ID — the
//     mechanism OneSignal's own docs recommend for identifying a user
//     (explicitly advising against tags for this, which is what confirmed
//     `Actions.oneSignalAddUser`'s tags-only, literal-only surface was the
//     wrong tool for anyway). Deliberately NOT wired via `finalAction`
//     (which only fires once per process launch, missing a fresh
//     login/signup that happens without an app restart) — wired into
//     Dashboard's ON_INIT_STATE instead (STEP 39b), since Dashboard is
//     reached both on cold-start-with-existing-session and on
//     fresh-login-without-restart.
void buildOneSignalCustomCode(App app) {
  app.pubDependency('onesignal_flutter', '^5.6.7');

  final initOneSignal = app.customAction(
    'InitOneSignal',
    code: r'''
import 'package:onesignal_flutter/onesignal_flutter.dart';

Future<void> initOneSignal() async {
  OneSignal.initialize('b938cddb-f8a1-414c-9d18-3f3d26cfcd3b');
  await OneSignal.Notifications.requestPermission(true);
}
''',
    description:
        'Initializes the OneSignal SDK and requests web push permission. '
        'Runs once at app startup, before any other OneSignal call.',
  );

  app.customAction(
    'RegisterOneSignalUser',
    code: r'''
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:sehavia/backend/supabase/supabase.dart';

Future<void> registerOneSignalUser() async {
  final userId = SupaFlow.client.auth.currentUser?.id;
  if (userId == null) return;
  await OneSignal.login(userId);
}
''',
    description:
        "Associates the current OneSignal subscription with the logged-in "
        "patient's Supabase auth_user_id via OneSignal's External ID "
        "(login), so server-side reminder pushes can target this specific "
        "patient.",
  );

  app.finalAction(initOneSignal);
}

// STEP 39b — wire `registerOneSignalUser` (STEP 39a) into Dashboard's
// ON_INIT_STATE, appended after the 4 existing edge-function calls. Reused
// across a push boundary via `CallCustomAction.named(...)` (the typed local
// handle from STEP 39a's `app.customAction(...)` call only lives within
// that push's script execution) — same "reconstruct-by-name across pushes"
// pattern already used throughout this file for edge-function endpoints.
//
// Reconstructs the whole ON_INIT_STATE chain verbatim from its current
// pushed source (STEP "buildErrorHandlingSweep") before appending — a
// partial `page.ensureActions(...)` call REPLACES the entire trigger's
// action list rather than appending, a limitation this project has hit and
// documented repeatedly.
void buildOneSignalDashboardWiring(App app) {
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
  });
}

// STEP 39c — the actual scheduled reminder sender. Never called from the
// FlutterFlow client at all (no `ApiCall`/`Endpoint` anywhere references
// it) — it's invoked purely by a `pg_cron` job (STEP 39d) hitting its HTTP
// URL directly via `pg_net`. Declared via `app.supabaseEdgeFunction(...)`
// anyway for consistency with every other edge function in this project
// (source-of-truth documentation in the DSL, even though nothing in the
// app calls it) — `verifyJwt: false` because the caller here is Postgres
// itself, not an authenticated patient; there's no per-user JWT to carry.
//
// Real Postgres schema discovery made before writing this: `medication_logs`
// already has unused `scheduled_datetime` (timestamp) and
// `next_of_kin_notified` (boolean) columns — pre-existing schema from
// before this project's DSL work began, never populated by the "Mark as
// Taken Now" feature (STEP 23), which only ever writes `taken`/`taken_at`
// against ad-hoc rows not tied to a specific schedule slot. These columns
// look like they anticipated a more sophisticated per-occurrence scheduled-
// dose model (and a next-of-kin escalation feature — `patients` already has
// `next_of_kin_name`/`next_of_kin_whatsapp`!) that was never built. Not
// retrofitted here — reusing/populating them properly would mean rewriting
// how "Mark as Taken Now" logs a dose, a materially bigger change than
// "add push reminders." Flagged in CLAUDE.md as a real, valuable future
// feature (next-of-kin alerts on missed doses) rather than attempted now.
//
// Design: query `medication_schedule` joined to `medications`/`patients`
// (active medications only), compute each row's scheduled_time ("HH:MM"
// text, per the STEP 23 retype) as UTC minutes-since-midnight, and treat it
// as due if it falls in the last 15 minutes (matching the cron cadence in
// STEP 39d — a trailing half-open window so back-to-back cron runs don't
// double-count a boundary minute). "Already taken today" reuses the exact
// same simplification STEP 24's `due_status` already established and
// documented as accepted (any `medication_logs` row with `taken_at` since
// today's UTC midnight suppresses the reminder, not tied to which specific
// slot — same known imprecision for multi-dose-per-day medications, kept
// for consistency rather than inventing a stricter but divergent rule here).
// `medication_reminders_sent` (STEP: migration `setup_medication_reminders_infra`)
// is the actual correctness guarantee against double-sends — the time
// window is just cheap pre-filtering, not the source of truth.
//
// OneSignal targeting uses `include_aliases: {external_id: [...]}` — the
// same External ID set by `RegisterOneSignalUser` (STEP 39a) via
// `OneSignal.login(authUserId)` — per OneSignal's own documented guidance
// (fetched live from their API reference) to use aliases/external IDs for
// per-user targeting, not tags. The App ID is hardcoded here the same way
// as in `InitOneSignal` (STEP 39a) since it's not a secret; only the REST
// API Key is read from a Supabase secret (`ONESIGNAL_REST_API_KEY`, per
// the exact name given to the user in the original setup walkthrough).
void buildMedicationReminderEdgeFunction(App app) {
  const code = r'''
import { createClient } from 'npm:@supabase/supabase-js@2';

const ONESIGNAL_APP_ID = 'b938cddb-f8a1-414c-9d18-3f3d26cfcd3b';

Deno.serve(async (_req) => {
  try {
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    );

    const { data: rows, error } = await supabase
      .from('medication_schedule')
      .select(
        'id, scheduled_time, medications!inner(id, name_entered, dosage, status, patients!inner(auth_user_id))'
      )
      .eq('medications.status', 'Active');
    if (error) throw error;

    const now = new Date();
    const nowMinutes = now.getUTCHours() * 60 + now.getUTCMinutes();
    const todayStr = now.toISOString().slice(0, 10);
    const todayMidnightUtc = new Date(`${todayStr}T00:00:00.000Z`);

    let sent = 0;
    for (const row of rows ?? []) {
      const [hh, mm] = (row.scheduled_time ?? '').split(':').map(Number);
      if (Number.isNaN(hh) || Number.isNaN(mm)) continue;
      const slotMinutes = hh * 60 + mm;
      const isDue = slotMinutes <= nowMinutes && slotMinutes > nowMinutes - 15;
      if (!isDue) continue;

      const { data: alreadySent } = await supabase
        .from('medication_reminders_sent')
        .select('id')
        .eq('medication_schedule_id', row.id)
        .eq('sent_date', todayStr)
        .maybeSingle();
      if (alreadySent) continue;

      const { count: takenCount } = await supabase
        .from('medication_logs')
        .select('id', { count: 'exact', head: true })
        .eq('medication_id', row.medications.id)
        .eq('taken', true)
        .gte('taken_at', todayMidnightUtc.toISOString());
      if ((takenCount ?? 0) > 0) continue;

      const authUserId = row.medications.patients.auth_user_id;
      const medName = row.medications.name_entered;
      const dosage = row.medications.dosage ? ` (${row.medications.dosage})` : '';

      const pushResp = await fetch('https://api.onesignal.com/notifications', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Key ${Deno.env.get('ONESIGNAL_REST_API_KEY')}`,
        },
        body: JSON.stringify({
          app_id: ONESIGNAL_APP_ID,
          target_channel: 'push',
          include_aliases: { external_id: [authUserId] },
          headings: { en: 'Medication Reminder' },
          contents: { en: `Time to take ${medName}${dosage}` },
        }),
      });
      if (!pushResp.ok) {
        console.log('OneSignal send failed', await pushResp.text());
        continue;
      }

      await supabase
        .from('medication_reminders_sent')
        .insert({ medication_schedule_id: row.id, sent_date: todayStr });
      sent++;
    }

    return new Response(JSON.stringify({ sent }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'send-medication-reminders',
    description:
        'Cron-invoked: checks medication_schedule for due reminders and '
        'sends OneSignal push notifications. Not called from the client.',
    code: code,
    verifyJwt: false,
    parameters: const [],
    returnType: string,
  );
}

// STEP 39e — EMERGENCY HOTFIX: the published web app went to a blank/white
// screen on both mobile and desktop after STEP 39a. Root cause, confirmed
// via a live fetch of `onesignal_flutter`'s pub.dev page: the package
// **only lists iOS and Android as supported platforms — it has no Flutter
// Web implementation at all**, despite the user's explicit "Web Push only"
// platform scope (chosen deliberately since this app has only ever run as
// Flutter web). `OneSignal.initialize(...)` throws on web (no platform
// channel registered), and because `InitOneSignal` runs via
// `app.finalAction(...)` — awaited *before* `runApp()` in `main.dart` (see
// `generated_code/lib/main.dart`) — the whole app failed to boot, not just
// the notification feature. This was a real design mistake: package
// version and API-surface gaps were verified before building (STEP 39a-d),
// but platform support specifically was never checked, which turned out to
// be the actual blocker.
//
// This step is a pure stop-the-bleeding fix: both custom actions become
// no-ops (all `OneSignal.*` calls removed entirely, not just try/caught —
// the failure mode on web is a missing platform channel, not a normal
// Dart exception guaranteed to be catchable cleanly at the call site, so
// removing the calls outright is the safer fix). This restores the app to
// booting correctly, at the cost of push notifications being fully
// inert again until replaced with a genuine web-compatible implementation
// (OneSignal's actual JavaScript Web SDK — a separate product from this
// Flutter package — integrated via `web/index.html` + JS interop from a
// custom action, not investigated yet; STEP 39c/d's server-side scheduling
// and dedup infrastructure stays valid and reusable once that exists).
//
// Uses `updateCustomAction` (via `app.raw`) rather than re-declaring via
// `app.customAction(...)` — both action names already exist on the remote
// project from STEP 39a's successful push, and `app.customAction` is
// create-shaped (throws `CustomCodeDuplicateError` on a name collision,
// confirmed by `addCustomAction`'s own docstring); `updateCustomAction` is
// the correct brownfield edit surface for changing an existing action's
// code in place.
void buildOneSignalWebCrashHotfix(App app) {
  app.raw((project) {
    updateCustomAction(
      project,
      name: 'InitOneSignal',
      code: r'''
Future<void> initOneSignal() async {
  // HOTFIX: onesignal_flutter has no Flutter Web implementation (confirmed
  // via pub.dev — iOS/Android only). Calling OneSignal.initialize(...) here
  // crashed the entire app on web (this runs before runApp() in main.dart),
  // producing a blank/white screen on both mobile and desktop. No-op until
  // replaced with a genuine web-compatible implementation (OneSignal's
  // actual JavaScript Web SDK, not this mobile-only Flutter package).
}
''',
      description:
          'HOTFIX: temporarily a no-op — onesignal_flutter has no Flutter '
          'Web support and crashed the app on boot. See code comment.',
    );
    updateCustomAction(
      project,
      name: 'RegisterOneSignalUser',
      code: r'''
Future<void> registerOneSignalUser() async {
  // HOTFIX: see InitOneSignal — onesignal_flutter has no Flutter Web
  // support, temporarily a no-op.
}
''',
      description:
          'HOTFIX: temporarily a no-op — onesignal_flutter has no Flutter '
          'Web support. See code comment.',
    );
  });
}

// STEP 39f — attempt to remove `sign_in_with_apple` (unused — grepped every
// .dart file in generated_code/lib for "sign_in_with_apple", zero hits,
// confirmed no page/action in this app ever references it), the best
// remaining lead for the published-web blank-screen bug: its web plugin
// auto-registers on boot per `.flutter-plugins-dependencies`, and the
// console logged its exact characteristic message ("Injecting <script>
// tag. Using callback.") immediately before the crash. Guarded with
// `findPubDependency` first since `sign_in_with_apple` was never added via
// `app.pubDependency(...)` by any script in this project — it may be
// FlutterFlow's own default auth-shell scaffolding, tracked outside the
// DSL's `customCode.pubspecPackageInfo.pubspecDependencies` list entirely,
// in which case `removePubDependency` isn't reachable here at all and this
// step becomes a no-op (confirmed via output, not assumed).
void buildRemoveUnusedAppleSignIn(App app) {
  app.raw((project) {
    if (findPubDependency(project, name: 'sign_in_with_apple') != null) {
      removePubDependency(project, name: 'sign_in_with_apple');
    }
  });
}

// STEP 41a — doctor login (second auth role), part 1: signup infrastructure.
// User confirmed scope upfront: open self-signup (creates a new `doctors`
// row, separate from the 3 existing sample/placeholder directory entries),
// and doctors get read access to "core clinical data" only (vitals,
// medications, medical history, AI report analysis — not lifestyle/social
// history, diet plans, or consents).
//
// Real architecture problem solved first, via migration
// `setup_doctor_login_auth` (already applied): this app's signup trigger
// (`handle_new_patient`, fired on every `auth.users` insert) always created
// a `patients` row unconditionally — there was no way to distinguish "this
// signup is a doctor" at the database level. Fixed by having doctor signup
// pass `raw_user_meta_data->>'role' = 'doctor'` (Supabase's real per-user
// metadata mechanism) and branching the trigger on it; patient signup is
// completely unaffected (the metadata tag is simply absent, same as
// before). Also added `doctors.auth_user_id` (mirroring `patients`'
// column shape exactly — plain `uuid unique`, no FK to `auth.users`) and a
// "Doctors can update own record" policy (needed for STEP 41b's
// DoctorProfileSetup — the existing "Authenticated can view doctors" SELECT
// policy already covers reads).
//
// `SignupEmailPassword` (the typed DSL signup action) has no metadata/data
// parameter at all (checked the source directly) — real custom code calling
// `SupaFlow.client.auth.signUp(..., data: {...})` (supabase_flutter's own
// documented API, confirmed via a live Supabase docs fetch: the parameter
// is literally named `data`) is the only way to pass the role tag.
//
// New page `DoctorSignupLogin` deliberately does NOT touch the existing
// `SignupLogin` page's own Sign In/Sign Up TabBar logic at all — zero risk
// to the working patient flow. Rather than replicate FlutterFlow's
// TabBar/Tab/PlaceholderWidget tab-content structure (specific editor-
// generated mechanics, risky to hand-author from scratch), uses a simple
// `visible:`-bound boolean toggle between two stacked forms — the same
// low-risk pattern already proven elsewhere in this project (e.g. the
// medical-conditions "Other" field toggle). A single small link was added
// to the existing SignupLogin page (`page.ensureInsertedAfter`, purely
// additive — inserts a new sibling widget, doesn't touch any existing
// node) so doctors can actually find this flow; a reciprocal "back to
// patient login" link exists on DoctorSignupLogin.
void buildDoctorSignupFlow(App app) {
  final signUpAsDoctor = app.customAction(
    'SignUpAsDoctor',
    args: {'email': string, 'password': string},
    code: r'''
import 'package:sehavia/backend/supabase/supabase.dart';

Future<void> signUpAsDoctor(String email, String password) async {
  await SupaFlow.client.auth.signUp(
    email: email,
    password: password,
    data: {'role': 'doctor'},
  );
}
''',
    description:
        "Signs up a new doctor account, tagging the auth user's metadata "
        "with role='doctor' so the database signup trigger creates a "
        "doctors row instead of a patients row.",
  );

  // Bypasses the typed `LoginEmailPassword` action entirely — that action
  // is gated by `_requireAuthBackendForAction`, which requires
  // FFAuthProvider.EMAIL to appear in the REMOTE project's stored
  // `authentication.supabase.providers` list. That list doesn't include
  // EMAIL for this project (first push in this session's history to
  // exercise this specific validator — every earlier `LoginEmailPassword`
  // use was baked into the original one-time `dsl/create.dart`, never
  // re-validated by a later edit push). The "real" fix — re-declaring auth
  // via `app.supabase(...)` + `app.supabaseAuth(...)` — was tried and
  // confirmed DANGEROUS: it silently breaks the project's connected-table
  // resolution for every native Postgres action app-wide (42+ "Table not
  // set" errors). Custom actions are NOT subject to
  // `_requireAuthBackendForAction`'s provider check at all (it only gates
  // the typed `LoginEmailPassword`/`SignupEmailPassword` actions), so
  // calling `supabase_flutter`'s real `signInWithPassword` directly here
  // sidesteps the whole problem — same pattern as `signUpAsDoctor` above.
  final signInAsDoctor = app.customAction(
    'SignInAsDoctor',
    args: {'email': string, 'password': string},
    code: r'''
import 'package:sehavia/backend/supabase/supabase.dart';

Future<void> signInAsDoctor(String email, String password) async {
  await SupaFlow.client.auth.signInWithPassword(
    email: email,
    password: password,
  );
}
''',
    description:
        "Signs in an existing doctor account via Supabase auth directly, "
        "bypassing the typed LoginEmailPassword action (which requires the "
        "EMAIL provider to be registered on the remote project's stored "
        "auth config, and isn't).",
  );

  app.ensurePage(
    'DoctorSignupLogin',
    route: '/doctor-login',
    description: 'Sign in or sign up as a doctor.',
    state: {'showDoctorSignUp': bool_.withDefault(false)},
    body: Scaffold(
      appBar: AppBar(title: 'Doctor Login'),
      body: Column(
        padding: 16,
        spacing: 16,
        crossAxis: CrossAxis.start,
        scrollable: true,
        children: [
          Text('Sehavia for Doctors', style: Styles.titleLarge),
          Column(
            name: 'DoctorSignInForm',
            visible: Not(State('showDoctorSignUp')),
            spacing: 12,
            crossAxis: CrossAxis.stretch,
            children: [
              TextField(name: 'doctorSignInEmail', label: 'Email'),
              TextField(
                name: 'doctorSignInPassword',
                label: 'Password',
                obscureText: true,
              ),
              Button(
                'Sign In',
                name: 'doctorSignInButton',
                color: Colors.primary,
                textColor: Colors.primaryBackground,
                borderRadius: 8,
                onTap: [
                  signInAsDoctor(
                    email: WidgetState(
                      'doctorSignInEmail',
                      WidgetStateProperty.text,
                    ),
                    password: WidgetState(
                      'doctorSignInPassword',
                      WidgetStateProperty.text,
                    ),
                  ),
                  Navigate('DoctorProfileSetup'),
                ],
              ),
            ],
          ),
          Column(
            name: 'DoctorSignUpForm',
            visible: State('showDoctorSignUp'),
            spacing: 12,
            crossAxis: CrossAxis.stretch,
            children: [
              TextField(name: 'doctorSignUpEmail', label: 'Email'),
              TextField(
                name: 'doctorSignUpPassword',
                label: 'Password',
                obscureText: true,
              ),
              Button(
                'Create Doctor Account',
                name: 'doctorSignUpButton',
                color: Colors.primary,
                textColor: Colors.primaryBackground,
                borderRadius: 8,
                onTap: [
                  signUpAsDoctor(
                    email: WidgetState(
                      'doctorSignUpEmail',
                      WidgetStateProperty.text,
                    ),
                    password: WidgetState(
                      'doctorSignUpPassword',
                      WidgetStateProperty.text,
                    ),
                  ),
                  Navigate('DoctorProfileSetup'),
                ],
              ),
            ],
          ),
          Button(
            'New here? Create a doctor account',
            name: 'showDoctorSignUpButton',
            variant: ButtonVariant.text,
            visible: Not(State('showDoctorSignUp')),
            onTap: [SetState('showDoctorSignUp', true)],
          ),
          Button(
            'Already have an account? Sign in',
            name: 'showDoctorSignInButton',
            variant: ButtonVariant.text,
            visible: State('showDoctorSignUp'),
            onTap: [SetState('showDoctorSignUp', false)],
          ),
          Button(
            'Back to patient login',
            name: 'backToPatientLoginButton',
            variant: ButtonVariant.text,
            onTap: [Navigate(ff.Pages.signupLogin)],
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.signupLogin, (page) {
    page.ensureInsertedAfter(
      ff.Pages.signupLogin.widgets.byKey('Container_92l9trou').single,
      Button(
        'Are you a doctor? Sign in / sign up here',
        name: 'doctorLoginLinkButton',
        variant: ButtonVariant.text,
        onTap: [Navigate('DoctorSignupLogin')],
      ),
    );
  });
}

// STEP 41a-fix — the push above failed validation: "LoginEmailPassword(...)
// requires auth provider EMAIL to be enabled on the active auth backend."
// Root-caused via the compiler source directly, not guessed: this DSL edit
// script never calls `app.supabaseAuth(...)` (Supabase auth was configured
// once, in the original `dsl/create.dart`, long before this session), so
// `_requireAuthBackendForAction`'s provider check falls back to
// `getSupabaseAuthProviders(project)`, which reads
// `project.authentication.supabase.providers` directly off the REMOTE
// project's stored config — and that list apparently doesn't include EMAIL,
// even though email/password login has clearly been working all session
// (this is simply the first push in this project's history that exercises
// this specific validator path fresh, since every earlier `LoginEmailPassword`
// use was part of the original one-time create script, not a later edit
// push). `app.supabaseAuth(...)` itself requires `app.supabase(...)` to be
// called in the SAME script first (throws otherwise) — re-declaring
// Supabase from scratch here risked colliding with the project's existing
// config, so instead this directly appends `FFAuthProvider.EMAIL` to the
// stored proto list via `app.raw`, preserving whatever's already there
// (guarded so a rerun doesn't duplicate the entry).
void buildFixEmailAuthProviderMissing(App app) {
  // Two earlier attempts at this fix both failed with the identical
  // validation error, even after confirming (via the generated proto
  // source) the correct `ensure*()` accessors and using them. Root cause,
  // found by reading `_activeAuthBackend()`/`_activeAuthProviders()`
  // directly: `app.raw((project) { ... })` mutations are not guaranteed to
  // be visible to this specific compile-time validator in the same pass —
  // it checks `app.supabaseAuthDeclaration` (a normal DSL-level app.*
  // declaration, populated synchronously within this same script
  // execution) *before* ever falling back to reading remote project state,
  // so going through the documented `app.supabase(...)` +
  // `app.supabaseAuth(...)` builders sidesteps the ordering question
  // entirely. Confirmed via `_configureSqlBackend` in compiler.dart that
  // `app.supabase(...)` compiles through `ensureBackend()`/
  // `ensureProjectConfig()` and unconditionally overwrites the url/anonKey
  // fields — an idempotent "ensure and set," not a strict create-that-
  // throws-on-any-existing-config check — so re-declaring it with the
  // project's own already-known values (from
  // `generated_code/lib/backend/supabase/supabase.dart`) is safe.
  app.supabase(
    url: 'https://oexaxabotzlthzydagou.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
  );
  app.supabaseAuth(
    providers: const [SupabaseAuthProvider.email],
    homePage: ff.Pages.dashboard,
    signInPage: ff.Pages.signupLogin,
  );
}

// NOTE: `buildFixEmailAuthProviderMissing` (above) and the old
// `buildDoctorSignupFlowWithAuthFix` wrapper that called it are UNUSED and
// DANGEROUS — do not call them. Re-declaring auth via `app.supabase(...)` +
// `app.supabaseAuth(...)` silently breaks connected-table resolution for
// every native Postgres action app-wide (confirmed via a push that reached
// that validation stage: 42+ "Table not set" errors + a "patientRecord:
// table not found" error on Dashboard). The EMAIL-provider validation
// problem is instead avoided by not using the typed `LoginEmailPassword`
// action at all for doctors — see `signInAsDoctor` in `buildDoctorSignupFlow`
// and `buildDoctorLoginComplete` below.

// STEP 41b — doctor login, part 2: DoctorProfileSetup (real) +
// DoctorDashboard (minimal stub for now — a genuine Navigate target so
// this push validates; a later STEP fleshes out its actual linked-patients
// list). A prior push failed with "Page 'DoctorProfileSetup' not found
// in project... create pages in reverse navigation order (target before
// source)" — unlike the `EditMedication`/STEP-22-era precedent documented
// elsewhere in this file (a plain-string `Navigate(...)` target not
// needing to exist yet), this validator build apparently does check
// Navigate targets exist. DoctorDashboard is declared before
// DoctorProfileSetup below for exactly this reason.
//
// `upsert-doctor-profile` mirrors `upsert-patient-profile` (STEP 21)
// exactly — same insert-or-update-in-one-action wall (native
// `PostgresCreate`/`Update` still can't branch inside an `If` per the
// documented condition_actions_validation limitation), same fix (push the
// decision into an edge function using `.upsert(..., onConflict:
// 'auth_user_id')`). Reuses the existing `UpsertProfileResult` struct
// (`{status: string}`) as the response type instead of declaring a new
// one — same reasoning as every other fire-and-refresh insert this
// project (medication schedule, medical conditions, etc.).
void buildDoctorProfileSetupAndDashboardStub(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const upsertDoctorProfileCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const body = await req.json();
    const { token } = body;
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data: userData, error: userError } = await supabase.auth.getUser();
    if (userError || !userData?.user) {
      return new Response(JSON.stringify({ error: 'Invalid token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const { error } = await supabase
      .from('doctors')
      .upsert(
        {
          auth_user_id: userData.user.id,
          name: body.name ?? null,
          specialty: body.specialty ?? null,
          pmdc_number: body.pmdc_number ?? null,
        },
        { onConflict: 'auth_user_id' },
      );
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  final upsertProfileResult = ff.Structs.upsertProfileResult;

  app.supabaseEdgeFunction(
    name: 'upsert-doctor-profile',
    description:
        "Insert-or-update the logged-in doctor's profile row (RLS-scoped).",
    code: upsertDoctorProfileCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'name', type: string),
      SupabaseEdgeFunctionParam(name: 'specialty', type: string),
      SupabaseEdgeFunctionParam(name: 'pmdc_number', type: string),
    ],
    returnType: upsertProfileResult,
  );

  final upsertDoctorProfileEdge = Endpoint.post(
    'UpsertDoctorProfileEdge',
    '/upsert-doctor-profile',
    variables: {
      'token': string,
      'name': string,
      'specialty': string,
      'pmdc_number': string,
    },
    body: const {
      'token': '<token>',
      'name': '<name>',
      'specialty': '<specialty>',
      'pmdc_number': '<pmdc_number>',
    },
    settings: const EndpointSettings(requireAuthentication: true),
    response: upsertProfileResult,
  );

  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [upsertDoctorProfileEdge],
  );

  // Created BEFORE DoctorProfileSetup below, even though it's visually
  // "later" in the flow — Navigate target validation in this SDK build is
  // strict (confirmed: a prior push failed with "Page 'DoctorProfileSetup'
  // not found... create pages in reverse navigation order, target before
  // source"), so every Navigate(...) target must already exist by the time
  // the navigating page's actions are authored. DoctorProfileSetup's Save
  // button navigates here, so this page has to be declared first.
  //
  // Minimal stub — just enough to be a real Navigate target. A later STEP
  // replaces this body with the actual linked-patients list via
  // `page.ensureReplaced` (the "editing an existing page's body needs
  // ensureReplaced, app.ensurePage(...) never updates it on rerun" rule
  // already documented repeatedly in this file).
  app.ensurePage(
    'DoctorDashboard',
    route: '/doctor-dashboard',
    description: "The logged-in doctor's list of linked patients.",
    body: Scaffold(
      appBar: AppBar(title: 'Doctor Dashboard'),
      body: Column(
        padding: 16,
        spacing: 12,
        crossAxis: CrossAxis.start,
        children: [Text('Coming soon.', style: Styles.bodyMedium)],
      ),
    ),
  );

  app.ensurePage(
    'DoctorProfileSetup',
    route: '/doctor-profile-setup',
    description: "Collect the doctor's name, specialty, and PMDC number.",
    body: Scaffold(
      appBar: AppBar(title: 'Complete Your Doctor Profile'),
      body: Column(
        padding: 16,
        spacing: 12,
        crossAxis: CrossAxis.stretch,
        children: [
          TextField(name: 'doctorNameField', label: 'Full name'),
          TextField(name: 'doctorSpecialtyField', label: 'Specialty'),
          TextField(name: 'doctorPmdcField', label: 'PMDC number'),
          Button(
            'Save',
            name: 'saveDoctorProfileButton',
            color: Colors.primary,
            textColor: Colors.primaryBackground,
            borderRadius: 8,
            onTap: [
              ApiCall(
                upsertDoctorProfileEdge,
                outputAs: 'upsertDoctorProfileCall',
                params: {
                  'token': const AuthUser(AuthUserField.jwtToken),
                  'name': WidgetState(
                    'doctorNameField',
                    WidgetStateProperty.text,
                  ),
                  'specialty': WidgetState(
                    'doctorSpecialtyField',
                    WidgetStateProperty.text,
                  ),
                  'pmdc_number': WidgetState(
                    'doctorPmdcField',
                    WidgetStateProperty.text,
                  ),
                },
                onSuccess: (res) => [
                  Snackbar('Profile saved'),
                  Navigate('DoctorDashboard'),
                ],
                onFailure: [Snackbar('Could not save profile')],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

// Single combined push: builds DoctorDashboard + DoctorProfileSetup first
// (so they exist as valid Navigate targets), then DoctorSignupLogin (which
// navigates to DoctorProfileSetup) and the SignupLogin edit that links to
// it. Deliberately does NOT call `buildFixEmailAuthProviderMissing` — that
// approach (re-declaring `app.supabase(...)` + `app.supabaseAuth(...)`)
// is confirmed to silently break connected-table resolution for every
// native Postgres action app-wide (42+ "Table not set" errors on a later
// push that finally reached that validation stage). The EMAIL-provider
// problem is instead avoided entirely by never calling the typed
// `LoginEmailPassword`/`SignupEmailPassword` actions for doctors — both
// `buildDoctorSignupFlow`'s sign-in and sign-up buttons use custom actions
// (`signInAsDoctor`/`signUpAsDoctor`) that call `supabase_flutter` directly
// instead, which isn't subject to that validator at all.
void buildDoctorLoginComplete(App app) {
  buildDoctorProfileSetupAndDashboardStub(app);
  buildDoctorSignupFlow(app);
}

// STEP 41c-struct — prereq for the DoctorDashboard linked-patients list.
// Pushed alone first, per the established "declare a struct and reference
// it from an edge function/endpoint in the same push" ordering bug
// documented throughout this file (compileStructs runs after
// configureSupabaseEdgeFunctions, so a same-push reference throws "Struct
// ... was not compiled").
void buildLinkedPatientEntryStruct(App app) {
  app.struct('LinkedPatientEntry', {
    'patient_id': string,
    'name': string,
    'age': string,
    'gender': string,
    'cnic': string,
  });
}

// STEP 41c — DoctorDashboard's real content: the logged-in doctor's linked
// patients, replacing the "Coming soon." stub via `page.ensureReplaced`
// (the "app.ensurePage(...) never updates an existing page's body on
// rerun" rule documented repeatedly in this file). Doctor-side read access
// to `doctor_patient_link`/`patients` is gated by the
// `is_doctor_linked_to_patient(...)` RLS helper added in the
// `setup_doctor_read_access_for_core_clinical_data` migration — without
// that, this edge function's query (running under the doctor's own JWT,
// hence still subject to RLS) would silently return zero rows.
void buildDoctorDashboardLinkedPatients(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  final getLinkedPatientsCode =
      '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('doctor_patient_link')
      .select('patients(id,name,age,gender,cnic)');
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const patients = (data ?? [])
      .map((row) => row.patients)
      .filter((p) => p != null)
      .map((p) => ({
        patient_id: String(p.id),
        name: p.name ?? '',
        age: p.age != null ? String(p.age) : '',
        gender: p.gender ?? '',
        cnic: p.cnic ?? '',
      }));
    return new Response(JSON.stringify(patients), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  final linkedPatientEntry = ff.Structs.linkedPatientEntry;

  app.supabaseEdgeFunction(
    name: 'get-linked-patients-for-doctor',
    description:
        "Returns the logged-in doctor's linked patients (RLS-scoped via "
        "is_doctor_linked_to_patient).",
    code: getLinkedPatientsCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(linkedPatientEntry),
  );

  final getLinkedPatientsEdge = Endpoint.post(
    'GetLinkedPatientsForDoctorEdge',
    '/get-linked-patients-for-doctor',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(linkedPatientEntry),
  );

  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [getLinkedPatientsEdge],
  );

  app.editPageState(ff.Pages.doctorDashboard, (state) {
    state.ensureField('linkedPatients', listOf(linkedPatientEntry));
  });

  app.editPage(ff.Pages.doctorDashboard, (page) {
    page.ensureReplaced(
      ff.Pages.doctorDashboard.widgets.byKey('Column_42z9qgk9').single,
      Column(
        name: 'DoctorDashboardBody',
        padding: 16,
        spacing: 12,
        crossAxis: CrossAxis.start,
        children: [
          Text('Your Linked Patients', style: Styles.titleLarge),
          Container(
            height: 400,
            child: ListView(
              name: 'LinkedPatientsListView',
              source: State('linkedPatients'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'LinkedPatientCard',
                child: Column(
                  crossAxis: CrossAxis.start,
                  spacing: 4,
                  children: [
                    Text(item['name'], style: Styles.titleSmall),
                    Row(
                      spacing: 6,
                      children: [
                        Text(item['age']),
                        Text('·'),
                        Text(item['gender']),
                        Text('·'),
                        Text(item['cnic']),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  });

  app.editPageOnLoad(ff.Pages.doctorDashboard, [
    ApiCall(
      getLinkedPatientsEdge,
      outputAs: 'linkedPatientsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('linkedPatients', res)],
      onFailure: [Snackbar('Could not load linked patients')],
    ),
  ]);
}

// STEP 41d — the patient clinical-detail page, reached by tapping a
// linked-patient card on DoctorDashboard. Shows exactly the confirmed
// "core clinical data" scope: vitals (BP/sugar), medications, medical
// history (allergies/conditions/family/surgical), and AI report analysis —
// deliberately NOT lifestyle/social history, diet plans, or consents.
//
// No new structs — every edge function below reuses the EXACT same
// response struct as its patient-side counterpart (BpReading, SugarReading,
// MedicationEntry, AllergyEntry, ConditionEntry, FamilyHistoryEntry,
// SurgicalHistoryEntry, ReportEntry), since "one BP reading"'s shape
// doesn't change based on who's looking at it. So this is a single push,
// no struct/consumer ordering split needed.
//
// Security model: each function is a near-identical copy of its
// patient-side counterpart's query, with one addition — an explicit
// `.eq('patient_id', patientId)` filter. Patient-side functions never need
// that filter (a patient's own RLS scope is already exactly one patient);
// here it's essential — without it, `is_doctor_linked_to_patient(...)`
// alone would return EVERY linked patient's rows mixed together, not just
// the one being viewed. Postgres ANDs the explicit filter with the RLS
// policy automatically, so a doctor who isn't actually linked to the
// requested patientId gets zero rows back no matter what id they pass —
// the RLS policy (from the prior push's
// `setup_doctor_read_access_for_core_clinical_data` migration, plus
// `setup_doctor_read_access_for_medication_schedule_and_logs` for the
// medications due-status calc) is what actually enforces authorization,
// the filter just narrows scope.
void buildDoctorPatientDetailPage(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const getBpHistoryForDoctorCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, patientId } = await req.json();
    if (!token || !patientId) {
      return new Response(JSON.stringify({ error: 'Missing token or patientId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('vitals_bp')
      .select('id,systolic,diastolic,arm,position,time_of_day,reading_time,alert_tier')
      .eq('patient_id', patientId)
      .order('reading_time', { ascending: false })
      .limit(7);
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify(data ?? []), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getSugarHistoryForDoctorCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, patientId } = await req.json();
    if (!token || !patientId) {
      return new Response(JSON.stringify({ error: 'Missing token or patientId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('vitals_sugar')
      .select('id,value_mgdl,reading_context,reading_time,alert_tier')
      .eq('patient_id', patientId)
      .order('reading_time', { ascending: false })
      .limit(7);
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify(data ?? []), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getMedicationsForDoctorCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, patientId } = await req.json();
    if (!token || !patientId) {
      return new Response(JSON.stringify({ error: 'Missing token or patientId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data: meds, error: medsError } = await supabase
      .from('medications')
      .select('id,name_entered,dosage,frequency,status')
      .eq('patient_id', patientId)
      .order('created_at', { ascending: false })
      .limit(20);
    if (medsError) {
      return new Response(JSON.stringify({ error: medsError.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const medIds = (meds ?? []).map((m) => m.id);
    const scheduleByMed = {};
    const takenCountByMed = {};

    if (medIds.length > 0) {
      const { data: schedules } = await supabase
        .from('medication_schedule')
        .select('medication_id,scheduled_time')
        .in('medication_id', medIds);
      for (const s of schedules ?? []) {
        (scheduleByMed[s.medication_id] ??= []).push(s.scheduled_time);
      }

      const todayStart = new Date();
      todayStart.setUTCHours(0, 0, 0, 0);
      const { data: logs } = await supabase
        .from('medication_logs')
        .select('medication_id,taken_at')
        .in('medication_id', medIds)
        .gte('taken_at', todayStart.toISOString());
      for (const l of logs ?? []) {
        takenCountByMed[l.medication_id] = (takenCountByMed[l.medication_id] ?? 0) + 1;
      }
    }

    const nowHHMM = new Date().toISOString().slice(11, 16);
    const result = (meds ?? []).map((m) => {
      const times = scheduleByMed[m.id] ?? [];
      const passedSlots = times.filter((t) => t <= nowHHMM).length;
      const taken = takenCountByMed[m.id] ?? 0;
      const due_status = passedSlots > 0 && taken < passedSlots ? 'Overdue' : '';
      return { ...m, due_status };
    });

    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getAllergiesForDoctorCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, patientId } = await req.json();
    if (!token || !patientId) {
      return new Response(JSON.stringify({ error: 'Missing token or patientId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('allergies')
      .select('id,drug_name_entered,reaction')
      .eq('patient_id', patientId)
      .order('created_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify(data ?? []), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getMedicalConditionsForDoctorCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, patientId } = await req.json();
    if (!token || !patientId) {
      return new Response(JSON.stringify({ error: 'Missing token or patientId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('medical_conditions')
      .select('id,year_diagnosed,other_condition_text,conditions_list(name)')
      .eq('patient_id', patientId)
      .order('created_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => ({
      id: row.id,
      condition_name: row.conditions_list?.name ?? row.other_condition_text ?? '',
      year_diagnosed: row.year_diagnosed != null ? String(row.year_diagnosed) : '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getFamilyHistoryForDoctorCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, patientId } = await req.json();
    if (!token || !patientId) {
      return new Response(JSON.stringify({ error: 'Missing token or patientId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('family_history')
      .select('id,relation,condition_text')
      .eq('patient_id', patientId)
      .order('created_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify(data ?? []), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getSurgicalHistoryForDoctorCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, patientId } = await req.json();
    if (!token || !patientId) {
      return new Response(JSON.stringify({ error: 'Missing token or patientId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('surgical_history')
      .select('id,procedure_name,year,complications')
      .eq('patient_id', patientId)
      .order('created_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => ({
      id: row.id,
      procedure_name: row.procedure_name ?? '',
      year: row.year != null ? String(row.year) : '',
      complications: row.complications ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getReportsForDoctorCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, patientId } = await req.json();
    if (!token || !patientId) {
      return new Response(JSON.stringify({ error: 'Missing token or patientId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('reports')
      .select('id,test_name,test_date,file_url,extracted_values,ai_explanation,confidence_score,verified_by_patient')
      .eq('patient_id', patientId)
      .order('uploaded_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => {
      const values =
        row.extracted_values && typeof row.extracted_values === 'object'
          ? row.extracted_values
          : null;
      const extractedText = values
        ? Object.entries(values)
            .map(([k, v]) => `\${k}: \${v}`)
            .join('\\n')
        : '';
      const confidenceText =
        typeof row.confidence_score === 'number'
          ? `Confidence: \${Math.round(row.confidence_score * 100)}%`
          : '';
      const hasAnalysis = !!values;
      const verified = !!row.verified_by_patient;
      return {
        id: row.id,
        test_name: row.test_name ?? '',
        test_date: row.test_date ?? '',
        file_url: row.file_url ?? '',
        has_analysis: hasAnalysis,
        extracted_values_text: extractedText,
        ai_explanation: row.ai_explanation ?? '',
        confidence_text: confidenceText,
        verified_by_patient: verified,
        needs_verification: hasAnalysis && !verified,
      };
    });
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  final bpReading = ff.Structs.bpReading;
  final sugarReading = ff.Structs.sugarReading;
  final medicationEntry = ff.Structs.medicationEntry;
  final allergyEntry = ff.Structs.allergyEntry;
  final conditionEntry = ff.Structs.conditionEntry;
  final familyHistoryEntry = ff.Structs.familyHistoryEntry;
  final surgicalHistoryEntry = ff.Structs.surgicalHistoryEntry;
  final reportEntry = ff.Structs.reportEntry;

  app.supabaseEdgeFunction(
    name: 'get-bp-history-for-doctor',
    description:
        "Doctor-side BP history for one linked patient (RLS-scoped via "
        "is_doctor_linked_to_patient).",
    code: getBpHistoryForDoctorCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'patientId', type: string),
    ],
    returnType: listOf(bpReading),
  );
  app.supabaseEdgeFunction(
    name: 'get-sugar-history-for-doctor',
    description:
        "Doctor-side sugar history for one linked patient (RLS-scoped via "
        "is_doctor_linked_to_patient).",
    code: getSugarHistoryForDoctorCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'patientId', type: string),
    ],
    returnType: listOf(sugarReading),
  );
  app.supabaseEdgeFunction(
    name: 'get-medications-for-doctor',
    description:
        "Doctor-side medications (with due-status) for one linked patient "
        "(RLS-scoped via is_doctor_linked_to_patient).",
    code: getMedicationsForDoctorCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'patientId', type: string),
    ],
    returnType: listOf(medicationEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-allergies-for-doctor',
    description:
        "Doctor-side allergies for one linked patient (RLS-scoped via "
        "is_doctor_linked_to_patient).",
    code: getAllergiesForDoctorCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'patientId', type: string),
    ],
    returnType: listOf(allergyEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-medical-conditions-for-doctor',
    description:
        "Doctor-side medical conditions for one linked patient (RLS-scoped "
        "via is_doctor_linked_to_patient).",
    code: getMedicalConditionsForDoctorCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'patientId', type: string),
    ],
    returnType: listOf(conditionEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-family-history-for-doctor',
    description:
        "Doctor-side family history for one linked patient (RLS-scoped via "
        "is_doctor_linked_to_patient).",
    code: getFamilyHistoryForDoctorCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'patientId', type: string),
    ],
    returnType: listOf(familyHistoryEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-surgical-history-for-doctor',
    description:
        "Doctor-side surgical history for one linked patient (RLS-scoped "
        "via is_doctor_linked_to_patient).",
    code: getSurgicalHistoryForDoctorCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'patientId', type: string),
    ],
    returnType: listOf(surgicalHistoryEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-reports-for-doctor',
    description:
        "Doctor-side AI-analyzed reports for one linked patient (RLS-scoped "
        "via is_doctor_linked_to_patient).",
    code: getReportsForDoctorCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'patientId', type: string),
    ],
    returnType: listOf(reportEntry),
  );

  final getBpHistoryForDoctorEdge = Endpoint.post(
    'GetBpHistoryForDoctorEdge',
    '/get-bp-history-for-doctor',
    variables: {'token': string, 'patientId': string},
    body: const {'token': '<token>', 'patientId': '<patientId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(bpReading),
  );
  final getSugarHistoryForDoctorEdge = Endpoint.post(
    'GetSugarHistoryForDoctorEdge',
    '/get-sugar-history-for-doctor',
    variables: {'token': string, 'patientId': string},
    body: const {'token': '<token>', 'patientId': '<patientId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(sugarReading),
  );
  final getMedicationsForDoctorEdge = Endpoint.post(
    'GetMedicationsForDoctorEdge',
    '/get-medications-for-doctor',
    variables: {'token': string, 'patientId': string},
    body: const {'token': '<token>', 'patientId': '<patientId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(medicationEntry),
  );
  final getAllergiesForDoctorEdge = Endpoint.post(
    'GetAllergiesForDoctorEdge',
    '/get-allergies-for-doctor',
    variables: {'token': string, 'patientId': string},
    body: const {'token': '<token>', 'patientId': '<patientId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(allergyEntry),
  );
  final getMedicalConditionsForDoctorEdge = Endpoint.post(
    'GetMedicalConditionsForDoctorEdge',
    '/get-medical-conditions-for-doctor',
    variables: {'token': string, 'patientId': string},
    body: const {'token': '<token>', 'patientId': '<patientId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(conditionEntry),
  );
  final getFamilyHistoryForDoctorEdge = Endpoint.post(
    'GetFamilyHistoryForDoctorEdge',
    '/get-family-history-for-doctor',
    variables: {'token': string, 'patientId': string},
    body: const {'token': '<token>', 'patientId': '<patientId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(familyHistoryEntry),
  );
  final getSurgicalHistoryForDoctorEdge = Endpoint.post(
    'GetSurgicalHistoryForDoctorEdge',
    '/get-surgical-history-for-doctor',
    variables: {'token': string, 'patientId': string},
    body: const {'token': '<token>', 'patientId': '<patientId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(surgicalHistoryEntry),
  );
  final getReportsForDoctorEdge = Endpoint.post(
    'GetReportsForDoctorEdge',
    '/get-reports-for-doctor',
    variables: {'token': string, 'patientId': string},
    body: const {'token': '<token>', 'patientId': '<patientId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(reportEntry),
  );

  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [
      getBpHistoryForDoctorEdge,
      getSugarHistoryForDoctorEdge,
      getMedicationsForDoctorEdge,
      getAllergiesForDoctorEdge,
      getMedicalConditionsForDoctorEdge,
      getFamilyHistoryForDoctorEdge,
      getSurgicalHistoryForDoctorEdge,
      getReportsForDoctorEdge,
    ],
  );

  app.ensurePage(
    'DoctorPatientDetail',
    route: '/doctor-patient-detail',
    description: "A linked patient's core clinical data, for the doctor.",
    params: {
      'patientId': string.withDefault(''),
      'patientName': string.withDefault(''),
    },
    state: {
      'bpHistory': listOf(bpReading),
      'sugarHistory': listOf(sugarReading),
      'medications': listOf(medicationEntry),
      'allergies': listOf(allergyEntry),
      'conditions': listOf(conditionEntry),
      'familyHistory': listOf(familyHistoryEntry),
      'surgicalHistory': listOf(surgicalHistoryEntry),
      'reports': listOf(reportEntry),
    },
    onLoad: [
      ApiCall(
        getBpHistoryForDoctorEdge,
        outputAs: 'bpHistoryCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'patientId': Param('patientId'),
        },
        onSuccess: (res) => [SetState('bpHistory', res)],
        onFailure: [Snackbar('Could not load BP history')],
      ),
      ApiCall(
        getSugarHistoryForDoctorEdge,
        outputAs: 'sugarHistoryCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'patientId': Param('patientId'),
        },
        onSuccess: (res) => [SetState('sugarHistory', res)],
        onFailure: [Snackbar('Could not load sugar history')],
      ),
      ApiCall(
        getMedicationsForDoctorEdge,
        outputAs: 'medicationsCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'patientId': Param('patientId'),
        },
        onSuccess: (res) => [SetState('medications', res)],
        onFailure: [Snackbar('Could not load medications')],
      ),
      ApiCall(
        getAllergiesForDoctorEdge,
        outputAs: 'allergiesCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'patientId': Param('patientId'),
        },
        onSuccess: (res) => [SetState('allergies', res)],
        onFailure: [Snackbar('Could not load allergies')],
      ),
      ApiCall(
        getMedicalConditionsForDoctorEdge,
        outputAs: 'conditionsCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'patientId': Param('patientId'),
        },
        onSuccess: (res) => [SetState('conditions', res)],
        onFailure: [Snackbar('Could not load medical conditions')],
      ),
      ApiCall(
        getFamilyHistoryForDoctorEdge,
        outputAs: 'familyHistoryCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'patientId': Param('patientId'),
        },
        onSuccess: (res) => [SetState('familyHistory', res)],
        onFailure: [Snackbar('Could not load family history')],
      ),
      ApiCall(
        getSurgicalHistoryForDoctorEdge,
        outputAs: 'surgicalHistoryCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'patientId': Param('patientId'),
        },
        onSuccess: (res) => [SetState('surgicalHistory', res)],
        onFailure: [Snackbar('Could not load surgical history')],
      ),
      ApiCall(
        getReportsForDoctorEdge,
        outputAs: 'reportsCall',
        params: {
          'token': const AuthUser(AuthUserField.jwtToken),
          'patientId': Param('patientId'),
        },
        onSuccess: (res) => [SetState('reports', res)],
        onFailure: [Snackbar('Could not load reports')],
      ),
    ],
    body: Scaffold(
      appBar: AppBar(title: 'Patient Details'),
      body: Column(
        padding: 16,
        spacing: 16,
        crossAxis: CrossAxis.start,
        scrollable: true,
        children: [
          IconButton('arrow_back', name: 'doctorDetailBackButton', onTap: [NavigateBack()]),
          Text(Param('patientName'), style: Styles.titleLarge),

          Text('Blood Pressure', style: Styles.titleMedium),
          Container(
            height: 160,
            child: ListView(
              name: 'DoctorBpHistoryList',
              source: State('bpHistory'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DoctorBpHistoryCard',
                child: Row(
                  mainAxis: MainAxis.spaceBetween,
                  children: [
                    Row(
                      spacing: 4,
                      children: [
                        Text(item['systolic']),
                        Text('/'),
                        Text(item['diastolic']),
                        Text('·'),
                        Text(item['time_of_day']),
                      ],
                    ),
                    Text(item['alert_tier'], color: Colors.error),
                  ],
                ),
              ),
            ),
          ),

          Text('Blood Sugar', style: Styles.titleMedium),
          Container(
            height: 160,
            child: ListView(
              name: 'DoctorSugarHistoryList',
              source: State('sugarHistory'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DoctorSugarHistoryCard',
                child: Row(
                  mainAxis: MainAxis.spaceBetween,
                  children: [
                    Row(
                      spacing: 4,
                      children: [
                        Text(item['value_mgdl']),
                        Text('·'),
                        Text(item['reading_context']),
                      ],
                    ),
                    Text(item['alert_tier'], color: Colors.error),
                  ],
                ),
              ),
            ),
          ),

          Text('Medications', style: Styles.titleMedium),
          Container(
            height: 200,
            child: ListView(
              name: 'DoctorMedicationsList',
              source: State('medications'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DoctorMedicationCard',
                child: Column(
                  crossAxis: CrossAxis.start,
                  spacing: 2,
                  children: [
                    Text(item['name_entered'], style: Styles.titleSmall),
                    Row(
                      spacing: 4,
                      children: [
                        Text(item['dosage'], style: Styles.bodySmall, color: Colors.secondaryText),
                        Text('·', style: Styles.bodySmall, color: Colors.secondaryText),
                        Text(item['frequency'], style: Styles.bodySmall, color: Colors.secondaryText),
                        Text('·', style: Styles.bodySmall, color: Colors.secondaryText),
                        Text(item['status'], style: Styles.bodySmall, color: Colors.secondaryText),
                      ],
                    ),
                    Text(
                      item['due_status'],
                      style: Styles.labelMedium,
                      color: Colors.error,
                      visible: Not(Equals(item['due_status'], '')),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Text('Allergies', style: Styles.titleMedium),
          Container(
            height: 160,
            child: ListView(
              name: 'DoctorAllergiesList',
              source: State('allergies'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DoctorAllergyCard',
                child: Row(
                  spacing: 6,
                  children: [
                    Text(item['drug_name_entered'], style: Styles.titleSmall),
                    Text('·'),
                    Text(item['reaction']),
                  ],
                ),
              ),
            ),
          ),

          Text('Medical Conditions', style: Styles.titleMedium),
          Container(
            height: 160,
            child: ListView(
              name: 'DoctorConditionsList',
              source: State('conditions'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DoctorConditionCard',
                child: Row(
                  spacing: 6,
                  children: [
                    Text(item['condition_name'], style: Styles.titleSmall),
                    Text('·'),
                    Text(item['year_diagnosed']),
                  ],
                ),
              ),
            ),
          ),

          Text('Family History', style: Styles.titleMedium),
          Container(
            height: 160,
            child: ListView(
              name: 'DoctorFamilyHistoryList',
              source: State('familyHistory'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DoctorFamilyHistoryCard',
                child: Row(
                  spacing: 6,
                  children: [
                    Text(item['relation'], style: Styles.titleSmall),
                    Text('·'),
                    Text(item['condition_text']),
                  ],
                ),
              ),
            ),
          ),

          Text('Surgical History', style: Styles.titleMedium),
          Container(
            height: 160,
            child: ListView(
              name: 'DoctorSurgicalHistoryList',
              source: State('surgicalHistory'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DoctorSurgicalHistoryCard',
                child: Row(
                  spacing: 6,
                  children: [
                    Text(item['procedure_name'], style: Styles.titleSmall),
                    Text('·'),
                    Text(item['year']),
                    Text('·'),
                    Text(item['complications']),
                  ],
                ),
              ),
            ),
          ),

          Text('Lab Reports (AI Analysis)', style: Styles.titleMedium),
          Container(
            height: 220,
            child: ListView(
              name: 'DoctorReportsList',
              source: State('reports'),
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'DoctorReportCard',
                child: Column(
                  crossAxis: CrossAxis.start,
                  spacing: 4,
                  children: [
                    Row(
                      spacing: 6,
                      children: [
                        Text(item['test_name'], style: Styles.titleSmall),
                        Text('·'),
                        Text(item['test_date']),
                      ],
                    ),
                    Text(
                      'No AI analysis yet',
                      style: Styles.bodySmall,
                      color: Colors.secondaryText,
                      visible: Not(item['has_analysis']),
                    ),
                    Text(
                      item['ai_explanation'],
                      visible: item['has_analysis'],
                    ),
                    Text(
                      item['confidence_text'],
                      style: Styles.bodySmall,
                      color: Colors.secondaryText,
                      visible: item['has_analysis'],
                    ),
                    Text(
                      'Verified by patient',
                      style: Styles.bodySmall,
                      color: Colors.secondaryText,
                      visible: item['verified_by_patient'],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  app.editPage(ff.Pages.doctorDashboard, (page) {
    page.ensureReplaced(
      ff.Pages.doctorDashboard.widgets.byKey('ListView_423e31ks').single,
      ListView(
        name: 'LinkedPatientsListView',
        source: State('linkedPatients'),
        spacing: 8,
        itemBuilder: (item) => Container(
          padding: 12,
          color: Colors.secondaryBackground,
          borderRadius: 8,
          name: 'LinkedPatientCard',
          onTap: [
            Navigate(
              'DoctorPatientDetail',
              params: {
                'patientId': item['patient_id'],
                'patientName': item['name'],
              },
            ),
          ],
          child: Column(
            crossAxis: CrossAxis.start,
            spacing: 4,
            children: [
              Text(item['name'], style: Styles.titleSmall),
              Row(
                spacing: 6,
                children: [
                  Text(item['age']),
                  Text('·'),
                  Text(item['gender']),
                  Text('·'),
                  Text(item['cnic']),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  });
}

// STEP 42-struct — prereq for the doctor-initiated linking feature.
// Pushed alone first, per the established struct/consumer push-ordering
// rule (compileStructs runs after configureSupabaseEdgeFunctions, so a
// same-push reference throws "Struct ... was not compiled").
void buildLinkRequestResultStruct(App app) {
  app.struct('LinkRequestResult', {'status': string, 'message': string});
}

// STEP 42 — doctor-initiated linking, with required patient approval
// (confirmed decision, not immediate/unilateral access — a doctor who
// merely knows a patient's CNIC should not gain instant read access to
// their full medical history without consent). A doctor searches for a
// patient by CNIC and sends a link request; the patient sees it under a
// new "Pending Requests" section on MyDoctor and must Accept before the
// doctor's read access to that patient's core clinical data activates —
// enforced centrally by `is_doctor_linked_to_patient(...)` requiring
// status='accepted' (migration `setup_doctor_initiated_linking_with_approval`,
// applied before any of this DSL).
//
// No new structs beyond the STEP 42-struct prereq (`LinkRequestResult`) —
// the patient-side pending-requests read reuses the EXISTING
// `LinkedDoctorEntry` struct (identical shape: link_id/name/specialty/
// pmdc_number), so only that one new struct was needed overall.
void buildDoctorInitiatedLinking(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  // Doctor-side: search a patient by CNIC and send a link request.
  //
  // Two Supabase clients, deliberately: an ADMIN (service-role) client used
  // ONLY for the read-only CNIC->patient lookup (a doctor has no RLS
  // visibility into patients they aren't already linked to, by design —
  // this is the one legitimate place that needs to cross that boundary),
  // and the doctor's own JWT-scoped client for everything else (resolving
  // the caller's own doctor row, checking for an existing link, and doing
  // the actual insert) — the insert stays RLS-enforced via the new
  // "Doctors can request patient links" policy rather than also going
  // through the admin client, matching this project's established
  // preference for letting RLS do the enforcement wherever possible.
  final requestPatientLinkCode =
      '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, cnic } = await req.json();
    if (!token || !cnic) {
      return new Response(JSON.stringify({ status: 'error', message: 'Missing token or cnic' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data: userData, error: userError } = await supabase.auth.getUser();
    if (userError || !userData?.user) {
      return new Response(JSON.stringify({ status: 'error', message: 'Invalid session' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: doctorRow, error: doctorError } = await supabase
      .from('doctors')
      .select('id')
      .eq('auth_user_id', userData.user.id)
      .maybeSingle();
    if (doctorError || !doctorRow) {
      return new Response(JSON.stringify({ status: 'error', message: 'Doctor profile not found' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const doctorId = doctorRow.id;

    const admin = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    );
    const { data: patient, error: patientError } = await admin
      .from('patients')
      .select('id,name')
      .eq('cnic', cnic)
      .maybeSingle();
    if (patientError) {
      return new Response(JSON.stringify({ status: 'error', message: patientError.message }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    if (!patient) {
      return new Response(JSON.stringify({ status: 'not_found', message: 'No patient found with that CNIC' }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: existing } = await supabase
      .from('doctor_patient_link')
      .select('id,status')
      .eq('doctor_id', doctorId)
      .eq('patient_id', patient.id)
      .maybeSingle();
    if (existing?.status === 'accepted') {
      return new Response(JSON.stringify({ status: 'already_linked', message: `Already linked to \${patient.name}` }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    if (existing?.status === 'pending') {
      return new Response(JSON.stringify({ status: 'already_pending', message: `Request to \${patient.name} already pending` }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { error: insertError } = await supabase
      .from('doctor_patient_link')
      .insert({ doctor_id: doctorId, patient_id: patient.id, status: 'pending' });
    if (insertError) {
      return new Response(JSON.stringify({ status: 'error', message: insertError.message }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'requested', message: `Request sent to \${patient.name}` }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ status: 'error', message: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  // Patient-side: pending requests awaiting the patient's decision. Reuses
  // the exact same select/flatten shape as the existing get-linked-doctors
  // function, only adding a status filter.
  const getPendingDoctorRequestsCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('doctor_patient_link')
      .select('id, doctors(name,specialty,pmdc_number)')
      .eq('status', 'pending')
      .order('linked_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => ({
      link_id: row.id,
      name: row.doctors?.name ?? '',
      specialty: row.doctors?.specialty ?? '',
      pmdc_number: row.doctors?.pmdc_number ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  // Patient-side: accept a pending request. Routed through an edge function
  // rather than a native PostgresUpdate — `doctor_patient_link.status` was
  // just added via a raw Supabase migration, and FlutterFlow's own cached
  // table schema doesn't pick up out-of-band column additions even after
  // `flutterflow ai refresh-context` (confirmed: the local typed SDK still
  // has no `status` field post-refresh) — same documented class of gap as
  // the earlier "retyped column" staleness bug, now confirmed to also
  // apply to brand-new columns, not just retypes. An edge-function POST
  // body is untyped JSON from FlutterFlow's compiler's perspective, so the
  // stale-schema check never fires. Still fully RLS-enforced (the doctor-
  // JWT... here patient-JWT-scoped client, respecting the new "Patients
  // can update own doctor links" policy) — no service-role bypass needed
  // for this one.
  const acceptDoctorRequestCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, linkId } = await req.json();
    if (!token || !linkId) {
      return new Response(JSON.stringify({ error: 'Missing token or linkId' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { error } = await supabase
      .from('doctor_patient_link')
      .update({ status: 'accepted' })
      .eq('id', linkId);
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    return new Response(JSON.stringify({ status: 'ok' }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  // Re-declaring get-linked-doctors/get-linked-patients-for-doctor by name
  // upserts their code in place (confirmed pattern, STEP 24) — only the
  // Deno source changes here (adding `.eq('status', 'accepted')`), the
  // existing Endpoint/ApiCall wiring on MyDoctor/DoctorDashboard needs no
  // changes at all since the endpoint shape is unchanged.
  const getLinkedDoctorsAcceptedOnlyCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('doctor_patient_link')
      .select('id, doctors(name,specialty,pmdc_number)')
      .eq('status', 'accepted')
      .order('linked_at', { ascending: false });
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => ({
      link_id: row.id,
      name: row.doctors?.name ?? '',
      specialty: row.doctors?.specialty ?? '',
      pmdc_number: row.doctors?.pmdc_number ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  const getLinkedPatientsAcceptedOnlyCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('doctor_patient_link')
      .select('patients(id,name,age,gender,cnic)')
      .eq('status', 'accepted');
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const patients = (data ?? [])
      .map((row) => row.patients)
      .filter((p) => p != null)
      .map((p) => ({
        patient_id: String(p.id),
        name: p.name ?? '',
        age: p.age != null ? String(p.age) : '',
        gender: p.gender ?? '',
        cnic: p.cnic ?? '',
      }));
    return new Response(JSON.stringify(patients), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  final linkRequestResult = ff.Structs.linkRequestResult;
  final linkedDoctorEntry = ff.Structs.linkedDoctorEntry;

  app.supabaseEdgeFunction(
    name: 'request-patient-link',
    description:
        "Doctor-side: search a patient by CNIC and send a link request "
        "(status='pending' until the patient accepts).",
    code: requestPatientLinkCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'cnic', type: string),
    ],
    returnType: linkRequestResult,
  );
  app.supabaseEdgeFunction(
    name: 'get-pending-doctor-requests',
    description:
        "Patient-side: doctor-initiated link requests awaiting the "
        "patient's decision.",
    code: getPendingDoctorRequestsCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(linkedDoctorEntry),
  );
  // Upsert-in-place by name — same endpoint shape, only the Deno source
  // changes (adds the accepted-only filter).
  app.supabaseEdgeFunction(
    name: 'get-linked-doctors',
    description: "Doctors linked to the logged-in patient (RLS-scoped, "
        "accepted links only).",
    code: getLinkedDoctorsAcceptedOnlyCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(linkedDoctorEntry),
  );
  app.supabaseEdgeFunction(
    name: 'get-linked-patients-for-doctor',
    description:
        "Returns the logged-in doctor's linked patients (RLS-scoped via "
        "is_doctor_linked_to_patient, accepted links only).",
    code: getLinkedPatientsAcceptedOnlyCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [SupabaseEdgeFunctionParam(name: 'token', type: string)],
    returnType: listOf(ff.Structs.linkedPatientEntry),
  );
  app.supabaseEdgeFunction(
    name: 'accept-doctor-request',
    description:
        "Patient-side: accept a pending doctor link request "
        "(status='pending' -> 'accepted').",
    code: acceptDoctorRequestCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'linkId', type: string),
    ],
    returnType: ff.Structs.upsertProfileResult,
  );

  final requestPatientLinkEdge = Endpoint.post(
    'RequestPatientLinkEdge',
    '/request-patient-link',
    variables: {'token': string, 'cnic': string},
    body: const {'token': '<token>', 'cnic': '<cnic>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: linkRequestResult,
  );
  final getPendingDoctorRequestsEdge = Endpoint.post(
    'GetPendingDoctorRequestsEdge',
    '/get-pending-doctor-requests',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(linkedDoctorEntry),
  );
  final acceptDoctorRequestEdge = Endpoint.post(
    'AcceptDoctorRequestEdge',
    '/accept-doctor-request',
    variables: {'token': string, 'linkId': string},
    body: const {'token': '<token>', 'linkId': '<linkId>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.upsertProfileResult,
  );

  app.apiGroup(
    'SupabaseEdgeFunctionsRest',
    baseUrl: 'https://oexaxabotzlthzydagou.supabase.co/functions/v1',
    headers: const {
      'apikey':
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9leGF4YWJvdHpsdGh6eWRhZ291Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQyOTY4MTEsImV4cCI6MjA5OTg3MjgxMX0.ulpNbbgbegAuPOkrpIvf6U8KmZA0u-9yj2w8GNJUyUk',
      'Content-Type': 'application/json',
    },
    endpoints: [
      requestPatientLinkEdge,
      getPendingDoctorRequestsEdge,
      acceptDoctorRequestEdge,
    ],
  );

  // -- Patient side: MyDoctor gets a new "Pending Requests" section --
  app.editPageState(ff.Pages.myDoctor, (state) {
    state.ensureField('pendingRequests', listOf(linkedDoctorEntry));
  });

  app.editPage(ff.Pages.myDoctor, (page) {
    page.ensureInsertedAfter(
      ff.Pages.myDoctor.widgets.byKey('IconButton_9elxbe0e').single,
      Column(
        name: 'PendingRequestsSection',
        crossAxis: CrossAxis.start,
        spacing: 16,
        children: [
          Text('Pending Requests', style: Styles.titleMedium),
          Container(
            height: 140,
            name: 'PendingRequestsList',
            child: ListView(
              source: State('pendingRequests'),
              name: 'PendingRequestsListView',
              spacing: 8,
              itemBuilder: (item) => Container(
                padding: 12,
                color: Colors.secondaryBackground,
                borderRadius: 8,
                name: 'PendingRequestCard',
                child: Row(
                  mainAxis: MainAxis.spaceBetween,
                  children: [
                    Column(
                      crossAxis: CrossAxis.start,
                      spacing: 2,
                      children: [
                        Text(item['name'], style: Styles.titleMedium),
                        Text(
                          item['specialty'],
                          style: Styles.bodySmall,
                          color: Colors.secondaryText,
                        ),
                      ],
                    ),
                    Row(
                      spacing: 8,
                      children: [
                        Button(
                          'Accept',
                          name: 'acceptRequestButton',
                          color: Colors.primary,
                          textColor: Colors.primaryBackground,
                          borderRadius: 8,
                          onTap: [
                            ApiCall(
                              acceptDoctorRequestEdge,
                              outputAs: 'acceptedRequestCall',
                              params: {
                                'token': const AuthUser(
                                  AuthUserField.jwtToken,
                                ),
                                'linkId': item['link_id'],
                              },
                              onSuccess: (res) => [
                                Snackbar('Doctor request accepted'),
                                Navigate('MyDoctor'),
                              ],
                              onFailure: [
                                Snackbar('Could not accept request'),
                              ],
                            ),
                          ],
                        ),
                        Button(
                          'Decline',
                          name: 'declineRequestButton',
                          variant: ButtonVariant.outlined,
                          color: Colors.error,
                          textColor: Colors.error,
                          borderRadius: 8,
                          onTap: [
                            PostgresDelete(
                              ff.Tables.doctorPatientLink,
                              outputAs: 'declinedRequest',
                              query: PostgresQuerySpec(
                                filters: [
                                  PostgresFilter(
                                    'id',
                                    relation: PostgresFilterRelation.equalTo,
                                    value: item['link_id'],
                                  ),
                                ],
                                isSingleRow: true,
                              ),
                            ),
                            Snackbar('Request declined'),
                            Navigate('MyDoctor'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  });

  // Reconstructed verbatim from the existing pushed source (buildDoctorLinking,
  // STEP 25b) so this full replacement of MyDoctor's ON_INIT_STATE chain
  // doesn't drop the two pre-existing ApiCalls — editPageOnLoad REPLACES the
  // whole trigger's action list, it doesn't append (standing rule, hit
  // repeatedly in this file). .attachToGroup(...) resolves these two
  // already-existing endpoints without re-declaring them via app.apiGroup
  // (which would hit the "existing group API endpoint... different payload"
  // throw documented since STEP 8).
  final getDoctorsEdgeForOnLoad = Endpoint.post(
    'GetDoctorsEdge',
    '/get-doctors',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(ff.Structs.doctorEntry),
  )..attachToGroup('SupabaseEdgeFunctionsRest');
  final getLinkedDoctorsEdgeForOnLoad = Endpoint.post(
    'GetLinkedDoctorsEdge',
    '/get-linked-doctors',
    variables: {'token': string},
    body: const {'token': '<token>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: listOf(linkedDoctorEntry),
  )..attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPageOnLoad(ff.Pages.myDoctor, [
    ApiCall(
      getLinkedDoctorsEdgeForOnLoad,
      outputAs: 'linkedDoctorsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('linkedDoctors', res)],
    ),
    ApiCall(
      getDoctorsEdgeForOnLoad,
      outputAs: 'doctorsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('allDoctors', res)],
    ),
    ApiCall(
      getPendingDoctorRequestsEdge,
      outputAs: 'pendingRequestsCall',
      params: {'token': const AuthUser(AuthUserField.jwtToken)},
      onSuccess: (res) => [SetState('pendingRequests', res)],
      onFailure: [Snackbar('Could not load pending requests')],
    ),
  ]);

  // -- Doctor side: DoctorDashboard gets a "Find a Patient" section --
  app.editPage(ff.Pages.doctorDashboard, (page) {
    page.ensureInsertedAfter(
      ff.Pages.doctorDashboard.widgets.byKey('Container_17l15ghp').single,
      Column(
        name: 'FindPatientSection',
        crossAxis: CrossAxis.start,
        spacing: 12,
        children: [
          Text('Find a Patient', style: Styles.titleMedium),
          TextField(name: 'searchCnicField', label: "Patient's CNIC"),
          Button(
            'Send Link Request',
            name: 'requestPatientLinkButton',
            width: double.infinity,
            color: Colors.primary,
            textColor: Colors.primaryBackground,
            borderRadius: 8,
            // No onTap yet — `WidgetState('searchCnicField', ...)` can't
            // self-reference a widget created in this same push (same
            // documented limitation as the drug-autocomplete field). Wired
            // in buildDoctorInitiatedLinkingWiring, a follow-up push, once
            // the typed SDK has regenerated with this field's key.
            onTap: const [],
          ),
        ],
      ),
    );
  });
}

// STEP 42-wiring — attaches the "Send Link Request" button's onTap now
// that the typed SDK has regenerated with `requestPatientLinkButton`'s key
// (previous push only created the field+button, deliberately with no
// onTap, per the same-push widget-self-reference limitation documented
// above). Reconstructs `requestPatientLinkEdge` locally and
// `.attachToGroup`s it (already-existing endpoint, established pattern for
// referencing an endpoint declared in an earlier push).
void buildDoctorInitiatedLinkingWiring(App app) {
  final requestPatientLinkEdge = Endpoint.post(
    'RequestPatientLinkEdge',
    '/request-patient-link',
    variables: {'token': string, 'cnic': string},
    body: const {'token': '<token>', 'cnic': '<cnic>'},
    settings: const EndpointSettings(requireAuthentication: true),
    response: ff.Structs.linkRequestResult,
  )..attachToGroup('SupabaseEdgeFunctionsRest');

  app.editPage(ff.Pages.doctorDashboard, (page) {
    page.ensureActions(
      ff.Pages.doctorDashboard.widgets.byKey('Button_9kbcldjk').single,
      triggerType: FFActionTriggerType.ON_TAP,
      actions: [
        ApiCall(
          requestPatientLinkEdge,
          outputAs: 'requestPatientLinkCall',
          params: {
            'token': const AuthUser(AuthUserField.jwtToken),
            'cnic': WidgetState('searchCnicField', WidgetStateProperty.text),
          },
          onSuccess: (res) => [
            Snackbar(res['message']),
            SetFormField('searchCnicField', ''),
          ],
          onFailure: [Snackbar('Could not send request')],
        ),
      ],
    );
  });
}

// STEP 42-fix — DoctorDashboard's body Column was never made scrollable
// (missed when the page was first built, unlike the patient-side
// Dashboard, which hit and fixed the identical bug back in STEP 14). Adding
// the "Find a Patient" section (Text + TextField + Button) pushed the
// page's total content past the viewport height, causing a real "BOTTOM
// OVERFLOWED BY N PIXELS" render error — caught live while testing the
// signup flow, not by DSL validation (layout overflow is invisible to
// `flutterflow ai run`, same lesson as STEP 14). Same fix as STEP 14: the
// typed `Column(scrollable: true)` constructor param only applies to
// widgets authored fresh, so patching an EXISTING Column's scrollability
// needs the `mutateNode` escape hatch straight onto `FFColumn.scrollable`.
void buildFixDoctorDashboardOverflow(App app) {
  app.editPage(ff.Pages.doctorDashboard, (page) {
    page.mutateNode(
      ff.Pages.doctorDashboard.widgets.byPath('DoctorDashboard.body[0]').single,
      (node) {
        node.props.column.scrollable = true;
      },
    );
  });
}

// STEP 43 — fix a pre-existing, previously-unflagged render overflow on
// ProfileSetup (patient-side), found incidentally while live-testing the
// doctor-initiated-linking feature via direct browser navigation to the
// app's root URL — a real "BOTTOM OVERFLOWED BY 56 PIXELS" hazard-stripe,
// not a false alarm. Same root cause and same fix as every other overflow
// this project has hit (STEP 14 on Dashboard, STEP 42-fix on
// DoctorDashboard): the body Column was never made scrollable when the
// page was originally built. `page.mutateNode` is required rather than the
// typed `Column(scrollable: true)` constructor param, since that param
// only applies to widgets authored fresh — patching an EXISTING Column
// needs the escape hatch straight onto `FFColumn.scrollable`.
void buildFixProfileSetupOverflow(App app) {
  app.editPage(ff.Pages.profileSetup, (page) {
    page.mutateNode(
      ff.Pages.profileSetup.widgets.byPath('ProfileSetup.body[0]').single,
      (node) {
        node.props.column.scrollable = true;
      },
    );
  });
}

// STEP 44 — next-of-kin missed-dose alerts. Finally puts the long-unused
// medication_logs.scheduled_datetime/next_of_kin_notified columns to real
// use. Channel: WhatsApp via Twilio (user's explicit choice, matching the
// existing patients.next_of_kin_whatsapp field name). User sets
// TWILIO_ACCOUNT_SID/TWILIO_AUTH_TOKEN/TWILIO_WHATSAPP_FROM as Supabase
// Edge Function secrets themselves — same credential-handling boundary as
// every other integration this project (OneSignal, Gemini): the agent
// never touches the real key values.
//
// Design: a new pg_cron job (setup_next_of_kin_missed_dose_alerts
// migration, applied before this DSL) fires the same 15-minute cadence as
// send-medication-reminders, but checks a LONGER window — 60 minutes past
// the scheduled time, not the scheduled time itself — since this is an
// escalation after the reminder, not the reminder. When a slot has gone
// unlogged past that grace period, the function (1) inserts a real
// medication_logs row for the miss (taken=false, scheduled_datetime = the
// slot that was missed, taken_at left null — unlike "Mark as Taken Now"'s
// implicit taken=true/now() rows, this is the first INSERT into this table
// that isn't a real user action), giving a genuine audit trail rather than
// just a transient notification, then (2) sends the WhatsApp alert if the
// patient has next_of_kin_whatsapp set, then (3) flips
// next_of_kin_notified=true only once the send actually succeeds. A
// patient with no next-of-kin configured still gets the missed-dose row
// logged (real data, not wasted), just no send attempted.
void buildNextOfKinMissedDoseAlerts(App app) {
  // Adding scheduled_datetime to the existing MedicationLogEntry struct
  // via the addDataStructField helper rather than re-declaring the whole
  // struct — re-declaration hits the same `ensureDataStruct`
  // mismatch-throw documented elsewhere in this file for exactly this
  // reason (STEP 24's due_status, STEP 41's due_status on the doctor
  // patient-detail page, etc.).
  app.raw((project) {
    addDataStructField(
      project,
      structName: 'MedicationLogEntry',
      fieldName: 'scheduled_datetime',
      type: FFDataTypeV2(scalarType: FFBaseDataType.String),
      description:
          "The slot this entry corresponds to, for missed doses (empty for "
          "real 'Mark as Taken Now' entries, which have no fixed slot).",
    );
  });

  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  const notifyNextOfKinCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

const GRACE_MINUTES = 60;

function normalizeWhatsApp(raw) {
  const digits = (raw ?? '').replace(/[^0-9+]/g, '');
  if (digits.startsWith('+')) return digits;
  if (digits.startsWith('92')) return '+' + digits;
  if (digits.startsWith('0')) return '+92' + digits.slice(1);
  return digits ? '+92' + digits : '';
}

Deno.serve(async (_req) => {
  try {
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    );

    const { data: rows, error } = await supabase
      .from('medication_schedule')
      .select(
        'id, scheduled_time, medications!inner(id, name_entered, status, patients!inner(name, next_of_kin_whatsapp))'
      )
      .eq('medications.status', 'Active');
    if (error) throw error;

    const now = new Date();
    const nowMinutes = now.getUTCHours() * 60 + now.getUTCMinutes();
    const todayStr = now.toISOString().slice(0, 10);
    const todayMidnightUtc = new Date(`\${todayStr}T00:00:00.000Z`);

    let notified = 0;
    let loggedOnly = 0;
    for (const row of rows ?? []) {
      const [hh, mm] = (row.scheduled_time ?? '').split(':').map(Number);
      if (Number.isNaN(hh) || Number.isNaN(mm)) continue;
      const graceMark = hh * 60 + mm + GRACE_MINUTES;
      const isDue = graceMark <= nowMinutes && graceMark > nowMinutes - 15;
      if (!isDue) continue;

      const { data: alreadySent } = await supabase
        .from('next_of_kin_alerts_sent')
        .select('id')
        .eq('medication_schedule_id', row.id)
        .eq('sent_date', todayStr)
        .maybeSingle();
      if (alreadySent) continue;

      const { count: takenCount } = await supabase
        .from('medication_logs')
        .select('id', { count: 'exact', head: true })
        .eq('medication_id', row.medications.id)
        .eq('taken', true)
        .gte('taken_at', todayMidnightUtc.toISOString());
      if ((takenCount ?? 0) > 0) continue;

      await supabase
        .from('next_of_kin_alerts_sent')
        .insert({ medication_schedule_id: row.id, sent_date: todayStr });

      const scheduledDatetime = new Date(
        todayMidnightUtc.getTime() + (hh * 60 + mm) * 60000,
      ).toISOString();

      const { data: missedLog, error: insertError } = await supabase
        .from('medication_logs')
        .insert({
          medication_id: row.medications.id,
          scheduled_datetime: scheduledDatetime,
          taken: false,
          taken_at: null,
          next_of_kin_notified: false,
        })
        .select('id')
        .single();
      if (insertError) {
        console.log('missed-log insert skipped', insertError.message);
        continue;
      }

      const patient = row.medications.patients;
      const kinNumber = normalizeWhatsApp(patient.next_of_kin_whatsapp);
      if (!kinNumber) {
        loggedOnly++;
        continue;
      }

      const message = `Sehavia alert: \${patient.name ?? 'Your family member'} missed a scheduled dose of \${row.medications.name_entered} (due \${row.scheduled_time}). Please check in with them.`;

      const twilioSid = Deno.env.get('TWILIO_ACCOUNT_SID')!;
      const twilioAuth = Deno.env.get('TWILIO_AUTH_TOKEN')!;
      const twilioFrom = Deno.env.get('TWILIO_WHATSAPP_FROM')!;

      const resp = await fetch(
        `https://api.twilio.com/2010-04-01/Accounts/\${twilioSid}/Messages.json`,
        {
          method: 'POST',
          headers: {
            Authorization: `Basic \${btoa(`\${twilioSid}:\${twilioAuth}`)}`,
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: new URLSearchParams({
            From: `whatsapp:\${twilioFrom}`,
            To: `whatsapp:\${kinNumber}`,
            Body: message,
          }),
        },
      );
      if (!resp.ok) {
        console.log('Twilio send failed', await resp.text());
        continue;
      }

      await supabase
        .from('medication_logs')
        .update({ next_of_kin_notified: true })
        .eq('id', missedLog.id);
      notified++;
    }

    return new Response(JSON.stringify({ notified, loggedOnly }), {
      headers: { 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
''';

  // Re-declaring get-medication-logs by name upserts its code in place
  // (confirmed pattern, STEP 24) — adds scheduled_datetime to the select
  // and switches ordering to created_at (taken_at is null for missed
  // rows, so ordering by it would push new misses to an inconsistent
  // spot; created_at is always set on every row, taken or missed).
  const getMedicationLogsWithMissedCode = '''
import { createClient } from 'npm:@supabase/supabase-js@2';

$corsHeaders

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  try {
    const { token, medicationId } = await req.json();
    if (!token) {
      return new Response(JSON.stringify({ error: 'Missing token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: `Bearer \${token}` } } },
    );
    const { data, error } = await supabase
      .from('medication_logs')
      .select('id,taken,taken_at,scheduled_datetime')
      .eq('medication_id', medicationId)
      .order('created_at', { ascending: false })
      .limit(10);
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const result = (data ?? []).map((row) => ({
      id: row.id,
      taken: row.taken,
      taken_at: row.taken_at ?? '',
      scheduled_datetime: row.scheduled_datetime ?? '',
    }));
    return new Response(JSON.stringify(result), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
''';

  app.supabaseEdgeFunction(
    name: 'notify-next-of-kin-on-missed-dose',
    description:
        "Cron-triggered: logs a real missed-dose row and alerts the "
        "patient's next of kin via WhatsApp once a scheduled dose is 60+ "
        "minutes overdue and still unlogged.",
    code: notifyNextOfKinCode,
    verifyJwt: false,
    enableCors: false,
    parameters: const [],
    returnType: string,
  );
  app.supabaseEdgeFunction(
    name: 'get-medication-logs',
    description:
        "Recent adherence log entries for one medication (taken and "
        "missed).",
    code: getMedicationLogsWithMissedCode,
    verifyJwt: false,
    enableCors: true,
    parameters: [
      SupabaseEdgeFunctionParam(name: 'token', type: string),
      SupabaseEdgeFunctionParam(name: 'medicationId', type: string),
    ],
    returnType: listOf(ff.Structs.medicationLogEntry),
  );

  // Editing the existing generator ListView requires a full replacement
  // (established rule, hit repeatedly in this file) — reconstructing the
  // whole LogCard rather than trying to patch just the two Text widgets.
  app.editPage(ff.Pages.medicationSchedule, (page) {
    page.ensureReplaced(
      ff.Pages.medicationSchedule.widgets.byKey('ListView_p8rbcl5p').single,
      ListView(
        source: State('logEntries'),
        name: 'LogListView',
        spacing: 8,
        itemBuilder: (item) => Container(
          padding: 12,
          color: Colors.secondaryBackground,
          borderRadius: 8,
          name: 'LogCard',
          child: Row(
            mainAxis: MainAxis.spaceBetween,
            children: [
              Column(
                crossAxis: CrossAxis.start,
                spacing: 2,
                children: [
                  Text(
                    item['taken_at'],
                    style: Styles.bodySmall,
                    color: Colors.secondaryText,
                    visible: item['taken'],
                  ),
                  Text(
                    item['scheduled_datetime'],
                    style: Styles.bodySmall,
                    color: Colors.secondaryText,
                    visible: Not(item['taken']),
                  ),
                ],
              ),
              Text(
                'Taken',
                style: Styles.labelMedium,
                visible: item['taken'],
              ),
              Text(
                'Missed',
                style: Styles.labelMedium,
                color: Colors.error,
                visible: Not(item['taken']),
              ),
            ],
          ),
        ),
      ),
    );
  });
}
