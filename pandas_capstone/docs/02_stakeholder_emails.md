# Stakeholder Communications (chronological)

---
**From:** Priya Anand, VP Analytics & Insights
**To:** You (Analytics Consultant)
**Date:** 2025-10-03
**Subject:** Welcome aboard — kickoff

Thanks for taking this on. To start: build us a single clean customer table, a clean transaction
table, and reconcile revenue against Finance's numbers. The ML team wants a churn feature table
by the end of the engagement too — I'll send the churn definition once I've confirmed it with
Ops. Loop in Fatima (Marketing), Neha (Ops), Marcus (CFO) and Chris (Data Eng) directly, they'll
each have asks. Flag anything in the data that looks wrong rather than guessing silently — I'd
rather you over-communicate assumptions.

---
**From:** Fatima Al-Sayed, Head of Marketing
**To:** You
**Date:** 2025-10-04
**Subject:** Loyalty tiers — CRM migration mapping

Heads up, the new CRM export uses `Tier1`–`Tier4` instead of our old segment names. Mapping is:
Tier1 = Platinum, Tier2 = Gold, Tier3 = Silver, Tier4 = Bronze.

Where a customer appears in both the old master file and the new CRM export, treat the CRM export
as more current and let it win for segment/tier and email — except `full_name`, which the CRM
migration sometimes garbled, so keep the master file's name if they disagree.

Also — for the campaign ROI analysis, budgets are campaign-total figures in USD, not daily. One of
our campaigns (Loyalty Appreciation Week) has a data-entry bug where the end date is before the
start date; I don't have a corrected date from the agency yet, so use your judgment and note the
assumption.

---
**From:** Neha Verma, Regional Ops Analyst
**To:** You
**Date:** 2025-10-06
**Subject:** Guest checkouts and POS "corrections"

Two things that trip people up in the transaction data:

1. Customer IDs like `CUST-9001` are guest checkouts. We don't create a real CRM profile until a
   guest makes a second purchase, so these will never match `customers_master.csv` or the CRM
   export. That's expected, not a data error — please keep them in revenue calculations but flag
   them as "unattributed" customers in the churn feature table (churn doesn't really make sense
   for a single-purchase guest).

2. You'll see a handful of transaction rows with negative quantity. Those are point-of-sale price/
   quantity corrections a cashier entered against the *same* transaction, not formal returns —
   formal returns only go through `returns_log.csv`. Net them against the original line when you
   compute revenue per transaction, but don't double-count them against `returns_log.csv` too.

Separately — can you tell us which store/product combinations are at risk of stockout (on-hand
below reorder level) as of the March snapshot, and whether the trend from Jan to March is getting
better or worse?

---
**From:** Marcus Webb, CFO
**To:** You, Priya
**Date:** 2025-10-08
**Subject:** Revenue reporting for the board

For the board deck, report **net revenue** — i.e., after backing out formal returns from
`returns_log.csv`. Please also reconcile your transaction-level revenue by store and month against
our general ledger export (`finance_erp_export.sql`) and explain any gap over 2%.

One data issue on our end: you'll find a duplicated store/period row for S01 in January in the
ledger export — that's a re-run after we fixed a coding error upstream. When you see a duplicate
store+period combination, the later row in file order is the corrected one; use that.

---
**From:** Chris Yoder, Data Engineer
**To:** You
**Date:** 2025-10-09
**Subject:** Two gotchas before you get too far

1. `transaction_id` is *not* guaranteed unique across the three quarterly files — the old and new
   POS systems assigned IDs independently for a few weeks during migration, and we've confirmed at
   least one exact collision between Q1 and Q2. If you're deduplicating or joining on
   `transaction_id` alone across files, you may silently merge two unrelated transactions. I'd
   treat `(transaction_id, source file/timestamp)` as the safer key, or just flag collisions for
   manual review.

2. Warehouse IDs (`WH1`, `WH2`, `WH3` in the sensor logs) are a completely separate ID space from
   store IDs — please don't join sensor data to stores on any transformation of the numeric suffix,
   they don't correspond store-for-store. If you need to relate a warehouse to a region, do it by
   the country it serves (WH1 = US, WH2 = UK, WH3 = India), which isn't written down anywhere
   except this email, unfortunately.

---
**From:** Marcus Webb, CFO
**To:** You, Priya
**Date:** 2025-10-14
**Subject:** RE: Revenue reporting for the board — change of plan

Board asked for gross revenue as the headline number after all, with returns shown as a separate
deduction line rather than netted out silently — apparently a board member got burned by a "net"
number once and doesn't trust it without seeing the gross. Sorry for the whiplash. Can you produce
**both** gross revenue and net-of-returns revenue, by store and month, clearly labeled? Keep the
reconciliation against the ledger on gross revenue, since that's what Finance's export represents.

---
**From:** Priya Anand, VP Analytics & Insights
**To:** You
**Date:** 2025-10-16
**Subject:** Churn definition, finally confirmed

Sorry for the delay. Definition, per Ops and Marketing agreement:

A customer is **churned** as of 2025-09-30 if either:
(a) they have no transaction in the trailing 180 days ending 2025-09-30, **or**
(b) their `status` in `customers_master.csv` is already `churned`, regardless of recent activity
    (a few of these customers had a single reactivation purchase that shouldn't undo the churn
    label — that was a known data quality issue in how status gets updated).

Guest checkouts (see Neha's email) should be excluded from the churn table entirely rather than
labeled either way — we don't have enough history to call it.

Also, separately: Ops mentioned a hunch that extreme weather (heavy rain/snow, or the temperature
swings we saw in the sensor logs) correlates with softer in-store sales that week. No pressure, but
if you have time before the retro, a quick look would be appreciated. Don't forget Bengaluru in the
weather feed is the same city as "Bangalore" in our store list — one of our vendors never
standardized that spelling.
