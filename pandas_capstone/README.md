# Meridian Retail Group — Pandas Capstone Assessment

This is a single, integrated capstone case study for evaluating professional-level pandas fluency —
not a set of isolated exercises. It's built to be solved with pandas + a Jupyter/script environment
of your own.

## Folder structure

```
pandas_capstone/
├── CASE_STUDY.md              ← start here: the assessment itself (116 tasks, 15 phases)
├── data/                      ← all raw source files (nothing pre-cleaned)
│   ├── customers_master.csv
│   ├── customers_crm_export.json
│   ├── transactions_2025_q1.csv / _q2.csv / _q3.csv   ← note: schema changes each quarter
│   ├── products.csv
│   ├── stores.tsv              ← tab-delimited, no header row
│   ├── employees.csv
│   ├── marketing_campaigns.json
│   ├── warehouse_sensor_logs.csv
│   ├── weather_daily.csv
│   ├── returns_log.csv
│   ├── fx_rates.csv
│   ├── inventory_2025-01-31.csv / _02-28.csv / _03-31.csv
│   ├── finance_erp_export.sql
│   └── data_dictionary.md      ← the client's own docs — known to be partially wrong
└── docs/
    ├── 01_project_brief.md     ← the engagement scope
    ├── 02_stakeholder_emails.md ← business rules, arrive in order, some revise earlier ones
    └── 03_schema_change_log.md ← what changed, when, and why
```

## How to use this

1. Read `docs/01_project_brief.md`, then `02_stakeholder_emails.md`, then `03_schema_change_log.md`.
   The emails matter — several tasks in the case study only make sense with that context, and one
   business rule (revenue reporting) is explicitly revised partway through.
2. Work through `CASE_STUDY.md` phase by phase. It's one continuous engagement: decisions in early
   phases (e.g., how you resolve a customer-ID formatting issue) deliberately affect later ones.
3. There are no hints or solutions in this folder by design — this is meant to test independent,
   professional judgment, the same way messy production data would.

## About grading

A detailed rubric and task-by-task concept/answer blueprint exists but is intentionally **not**
included here, so it doesn't bias how you approach the work. Once you've completed (or attempted)
the case study, ask for it and it'll be shared — including common mistakes each task is designed to
expose, alternative valid solutions and their trade-offs, and a rubric distinguishing syntax
recall from expert-level mastery.
