library;

import 'dart:io';

import 'package:flutterflow_ai/flutterflow_ai.dart';
import 'package:sehavia/flutterflow_project.dart' as ff;

Future<void> main(List<String> args) async {
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      autoAnalyzeReportOnAdd,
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
Redeclare add-report (source of truth only -- pushing this does NOT deploy
the function code to Supabase) with the merged auto-analysis version: after
inserting the report row, best-effort runs the same Gemini analysis
analyze-report already does, so the AI explanation is ready without a
separate manual "Analyze with AI" tap. Deploy the matching code separately
via the Dashboard or mcp__supabase__deploy_edge_function -- see
add-report.ts in the scratch edge-functions folder.

Usage:
  dart run dsl/auto_analyze_report_on_add.dart [options]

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

void autoAnalyzeReportOnAdd(App app) {
  const corsHeaders = '''
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};''';

  final addReportCode =
      '''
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
      { global: { headers: { Authorization: \`Bearer \${token}\` } } },
    );
    const { data: inserted, error } = await supabase
      .from('reports')
      .insert({
        test_name: testName || null,
        test_date: testDate || null,
        file_url: fileUrl || null,
      })
      .select('id')
      .single();
    if (error) {
      return new Response(JSON.stringify({ error: error.message }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    if (fileUrl) {
      try {
        let bytes;
        let mimeType = 'application/pdf';
        if (fileUrl.startsWith('http://') || fileUrl.startsWith('https://')) {
          const fileRes = await fetch(fileUrl);
          if (fileRes.ok) {
            mimeType = fileRes.headers.get('content-type') || 'application/pdf';
            bytes = new Uint8Array(await fileRes.arrayBuffer());
          }
        } else {
          const { data: fileBlob, error: downloadError } = await supabase.storage
            .from('reports')
            .download(fileUrl);
          if (!downloadError && fileBlob) {
            mimeType = fileBlob.type || 'application/pdf';
            bytes = new Uint8Array(await fileBlob.arrayBuffer());
          }
        }

        if (bytes) {
          let binary = '';
          const chunkSize = 0x8000;
          for (let i = 0; i < bytes.length; i += chunkSize) {
            binary += String.fromCharCode(...bytes.subarray(i, i + chunkSize));
          }
          const base64Data = btoa(binary);

          const prompt = [
            'You are a medical lab report reader helping a patient in Pakistan understand their report.',
            \`Report label: \${testName || 'unlabeled'}.\`,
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
          const raw = geminiJson?.candidates?.[0]?.content?.parts?.[0]?.text;
          if (geminiRes.ok && raw) {
            const parsed = JSON.parse(raw);
            const extractedValues =
              parsed.extracted_values && typeof parsed.extracted_values === 'object'
                ? parsed.extracted_values
                : {};
            const explanation = typeof parsed.explanation === 'string' ? parsed.explanation : '';
            const confidence =
              typeof parsed.confidence === 'number'
                ? Math.max(0, Math.min(1, parsed.confidence))
                : null;
            await supabase
              .from('reports')
              .update({
                extracted_values: extractedValues,
                ai_explanation: explanation,
                confidence_score: confidence,
              })
              .eq('id', inserted.id);
          }
        }
      } catch (_analysisError) {
        // Swallow — the report itself was saved successfully; analysis can
        // still be retried manually via the "Analyze with AI" button.
      }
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
    description:
        'Adds a medical report for the logged-in patient, then '
        'best-effort auto-analyzes it with Gemini if a file is present.',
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
}
