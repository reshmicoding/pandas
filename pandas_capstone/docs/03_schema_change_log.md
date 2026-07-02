# Schema / System Change Log

**2025-01-01** — Legacy POS system (used since 2019) exporting Q1 2025 transactions. Timestamps in
UTC (`Z` suffix). Currency stored per store's local currency. No discount or channel tracking.

**2025-04-01** — POS migration phase 1 (US stores + online) cut over to the new POS platform.
New export adds `discount_pct` and `channel` columns. Timestamps are exported *naive* (no timezone
marker) — the new vendor's default export strips tz info. Analytics has filed a ticket; no fix ETA.

**2025-04-02** — Finance ERP export (`finance_erp_export.sql`) generated for Q1. A sync timeout
caused the S08 (Delhi) March row to be dropped. Finance has not re-run the export as of this
engagement. Do not treat the missing row as zero revenue.

**2025-07-01** — POS migration phase 2 (UK + India stores) completed. New export reorders columns,
renames `currency` to `currency_code`, adds `return_flag`, and now includes explicit UTC offsets
per store's local timezone (finally fixing the tz-loss bug from phase 1 — but only going forward;
Q2 data is not backfilled).

**2025-09-01** — CRM vendor migration completed. New export (`customers_crm_export.json`) uses
`loyaltyTier` codes (Tier1–Tier4) instead of the old `segment` labels, and nests address fields.
It is a delta export (changed/active customers only), not a full snapshot — the old
`customers_master.csv` (frozen 2025-03-31) is still the only source with a complete customer roster.

**2025-09-01** — UAE market soft-launched. Customers and campaign data exist for this market, but
it is not yet in `stores.tsv`, `fx_rates.csv`, or the finance ERP export. Treat as a known gap —
flag it, don't silently drop it.

**Open issue (unresolved as of engagement start):** Marketing's `fx_rates.csv` and Finance's
internal USD conversions in `finance_erp_export.sql` are produced independently and are not
guaranteed to agree. Nobody has reconciled them before.
