# Engagement Brief: Meridian Retail Group — Analytics Data Foundation

**Client:** Meridian Retail Group (apparel, footwear, electronics, home & beauty; stores in the
US, UK, and India; e-commerce channel; a new UAE market launching Q3 2025)
**Engagement type:** Independent data science consulting engagement
**Your role:** Data Scientist / Analytics Consultant
**Sponsor:** Priya Anand, VP of Analytics & Insights

## Background
Meridian has grown through acquisitions and rapid regional expansion. Its data currently lives in
disconnected systems: a POS platform (migrated mid-2025), a CRM system (migrated in September 2025),
a finance ERP, a warehouse IoT platform, and a marketing automation tool. No one at Meridian has a
single reliable view of a customer, a transaction, or store performance.

## What you were asked to deliver
1. A clean, validated, analysis-ready dataset joining customers, transactions, products, stores,
   and returns — suitable for the BI team's dashboards and for a churn-prediction model the ML
   team wants to build next quarter.
2. A written data-quality assessment: what's wrong with the raw data, how you fixed it, and what
   you could **not** fix (and why).
3. Answers to a set of specific business questions from Finance, Marketing, and Operations (see
   `02_stakeholder_emails.md` — note that these arrived over several weeks and are not all mutually
   consistent; part of the job is noticing that and deciding how to handle it).
4. A short reconciliation of transaction-level revenue against the Finance general ledger, with any
   discrepancies explained.
5. A feature table ready to hand to the ML team for churn modeling, plus documentation of every
   transformation you applied.

## Constraints
- You have read access to the raw extracts in `data/`. Nothing has been cleaned.
- Some data is late, missing, or was exported with bugs. Do not wait for "perfect" data — the
  client wants your best professional judgment, clearly documented, over silence.
- The client's own documentation (`data/data_dictionary.md`) is known to be slightly out of date.
  Verify claims in it against the actual data before relying on them.
