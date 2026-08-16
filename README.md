# Sehavia

Sehavia is a chronic-care management app built for Pakistani patients, developed with two doctor co-founders as the domain experts. It's currently in pilot preparation, targeting a 15–20 patient real-world test via TestFlight/Internal Testing before any public launch.

## What it does

**For patients:**
- Profile setup with auto-calculated BMI, next-of-kin contact
- Blood pressure and blood sugar logging, with automatic alert-tier classification (normal / high / crisis) and in-app warnings on dangerous readings
- Medication tracking — add, edit, and set reminder times, with an adherence log ("Mark as Taken Now")
- Push notifications for medication reminders (OneSignal)
- WhatsApp alerts to a next-of-kin contact if a scheduled dose is missed (Meta WhatsApp Cloud API)
- AI-powered lab report reading — upload or link a report, and Google Gemini extracts key values and explains them in plain language
- AI-generated diet plans tailored to the patient's profile, conditions, and lifestyle (Gemini)
- Medical history intake: allergies, medical conditions, family history, surgical history
- Lifestyle & social history: smoking/alcohol/substance use, sleep, exercise, job nature, menstrual cycles
- Link with a doctor for shared visibility into clinical data, with required patient approval before any access is granted
- Consent tracking

**For doctors:**
- Separate signup/login role
- Dashboard listing linked patients
- Read-only clinical detail view per patient (vitals, medications, allergies, conditions, history, reports) — access is enforced server-side via row-level security, not just hidden in the UI
- Doctor-initiated linking by patient CNIC, requiring the patient to accept before any data becomes visible

## Stack

- **Frontend**: [FlutterFlow](https://flutterflow.io) (Flutter/Dart)
- **Backend**: [Supabase](https://supabase.com) — Postgres with row-level security on every patient- and doctor-scoped table, Auth (email/password, two separate roles), Edge Functions (Deno) for logic that needs to run server-side, Storage for uploaded reports
- **AI**: Google Gemini — lab report extraction/explanation, diet plan generation
- **Notifications**: OneSignal (push), Meta WhatsApp Cloud API (next-of-kin WhatsApp alerts)
- **Automation/scheduling**: `pg_cron` + `pg_net` for the medication-reminder and missed-dose-alert jobs

## How this was built

This project was developed using an AI-agent-driven workflow on top of FlutterFlow: app changes are authored as a typed Dart DSL (see `dsl/`) and pushed via the `flutterflow_ai` SDK, with Supabase Edge Functions handling anything (AI calls, atomic upserts, cross-table joins, server-side validation) that the low-code layer alone couldn't express safely.

`CLAUDE.md` is the running engineering log for the project — every feature, bug, root cause, and fix is documented there in detail as it happened, including several real production bugs found and fixed along the way (RLS policy gaps, stale schema caching, a mis-wired button action, a silently-blank dashboard field). It's a good place to look for how the app actually got built, not just what it does.

## Status

Pilot-stage. Core patient and doctor flows are built and verified; not yet publicly launched. Some integrations (WhatsApp alerts) are pending final account/credential setup — see `CLAUDE.md`'s "Outstanding issues" section for current status.
