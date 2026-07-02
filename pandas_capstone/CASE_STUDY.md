# Meridian Retail Group — Analytics Data Foundation
## Capstone Case Study & Professional-Level Pandas Assessment

You are the analytics consultant described in `docs/01_project_brief.md`. Read that file, then
`docs/02_stakeholder_emails.md` and `docs/03_schema_change_log.md`, before starting — several tasks
below only make sense in light of what the stakeholders told you, and some early instructions are
later revised. Part of what's being assessed is whether you actually use that context instead of
treating each dataset in isolation.

All source data is in `data/`. Nothing has been cleaned. `data/data_dictionary.md` is the client's
own documentation — it is known to be partially inaccurate; verifying it against reality is part of
the job, not a distraction from it.

**How to work through this:** there is no single correct notebook structure. Work phase by phase;
later phases depend on decisions you make in earlier ones (e.g., how you resolve the customer-ID
casing issue in Phase 2 affects every merge afterward). Keep a running decision log — Phase 14 asks
for it explicitly, but you'll want it long before then. Where a task doesn't name a specific
function, that's deliberate: choose your own approach and be ready to justify it.

Tasks are numbered T1–T~110 for reference. They are not independent exam questions — they are the
natural steps of one evolving engagement.

---

## Phase 0 — Environment & Ingestion

**T1.** Load all nine tabular/semi-structured sources in `data/` (`customers_master.csv`,
`customers_crm_export.json`, the three `transactions_2025_q*.csv` files, `products.csv`,
`stores.tsv`, `employees.csv`, `marketing_campaigns.json`, `warehouse_sensor_logs.csv`,
`weather_daily.csv`, `returns_log.csv`, `fx_rates.csv`, and the three `inventory_2025-*.csv`
snapshots) into appropriately-named pandas objects. Note which ones need non-default arguments and
why.

**T2.** `stores.tsv` has no header row. Load it correctly with sensible column names and the right
delimiter, and explain how you knew what the columns meant without being told inline.

**T3.** `customers_crm_export.json` and `marketing_campaigns.json` are nested (objects containing
objects and lists). Load them into flat, analysis-ready DataFrames, deciding what to do with the
nested `address` object and the `target_segments`/`regions` lists.

**T4.** Load `finance_erp_export.sql` and get it into a DataFrame. There is more than one
reasonable way to do this — pick one and justify it in a sentence.

**T5.** For every DataFrame you loaded, inspect shape, dtypes, and memory usage, and produce a short
table (however you like) summarizing row counts and any column whose inferred dtype looks wrong
given what the column actually contains.

**T6.** Using `sample()`, `head()`, and `tail()` together (not just `head()`), find at least three
data quality problems that `head()` alone would have hidden from you. Explain why sampling mattered
here specifically.

---

## Phase 1 — Data Quality Audit

**T7.** Systematically quantify missing values across every dataset (counts and percentages per
column). Which missingness looks structural/expected (e.g., a field that's only populated for a
subset by design) versus which looks like a genuine data quality problem?

**T8.** Check `customer_id` in `customers_master.csv` for true uniqueness. Does it hold? Cross-check
against what the data dictionary claims and note the discrepancy.

**T9.** Check `transaction_id` for uniqueness *within* each quarterly file and then *across* all
three files combined. You should find more than one kind of problem. Characterize each distinctly —
they do not have the same cause and should not be fixed the same way.

**T10.** Find the exact-duplicate row in `employees.csv`. Then find a *near*-duplicate customer pair
in `customers_master.csv` that a naive `drop_duplicates()` would never catch. Explain what evidence
(within this dataset alone, without outside information) makes you suspect they're the same person,
and what evidence would let you confirm it.

**T11.** Audit the categorical columns (`segment`, `status`, `marketing_opt_in` in
`customers_master.csv`; `category`, `discontinued` in `products.csv`) for inconsistent representations
of the same underlying value. List every distinct raw value you find per column and the canonical
value you'd map it to.

**T12.** `customers_master.csv` has a `birth_year` column with at least two implausible values.
Identify them, explain why each is implausible given the customer's other attributes, and propose a
handling strategy (not necessarily deletion — justify your choice).

**T13.** `products.csv` has malformed `launch_date` values that will silently become `NaT` (or worse)
under a careless parse. Find them, and explain the difference in downstream risk between a date that
fails to parse loudly versus one that parses to a wrong-but-valid date.

**T14.** `weather_daily.csv` mixes date formats in a single column and has at least one missing
numeric value. Find both. Separately, find the city-name mismatch between this file and
`stores.tsv`/`customers_master.csv` that will silently break a join if you don't fix it first.

**T15.** `returns_log.csv` references `transaction_id` values that don't exist in any transactions
file. Quantify how many, and propose two different plausible business explanations for why that
might legitimately happen (not just "bad data").

**T16.** Write a one-page (however you choose to format it) data-quality summary suitable for
`docs/`, covering everything found in T7–T15, organized by severity/impact rather than by which file
it came from.

---

## Phase 2 — Cleaning & Standardization

**T17.** Standardize `customer_id` formatting across `customers_master.csv` so that casing and
whitespace variants collapse to one canonical form. Use the CRM export (which shows the same
customer with clean casing) as corroborating evidence where you have it, per T8/T10.

**T18.** Convert `marketing_opt_in` to a proper boolean, handling every raw representation you found
in T11.

**T19.** Parse `signup_date` in `customers_master.csv`, which contains at least three different date
formats plus missing values. Do not assume `pd.to_datetime` will get every row right on the first
try — verify.

**T20.** Decide on and implement a handling strategy for the `birth_year` outliers from T12 (e.g.,
null out impossible values, cap, or flag with a boolean column) and derive an `age` (or age-bucket)
feature. State your reasoning for the cutoff you chose.

**T21.** Standardize `segment` and `status` to a fixed, canonical category set. Convert `segment` to
a pandas `Categorical` with a meaningful, ordered category order (Bronze < Silver < Gold <
Platinum) — explain what capability an ordered categorical gives you that a plain string column
doesn't.

**T22.** Standardize `category` and `discontinued` in `products.csv` in the same way, resolving the
mixed True/False/1/0/"yes" encodings for `discontinued` into a single boolean dtype.

**T23.** Handle the malformed `launch_date` values from T13. You do not have to recover the "true"
date for every row — for rows you can't confidently fix, decide what to do and document it rather
than guessing a plausible-looking value.

**T24.** Clean `reason_code` in `returns_log.csv` into a small, consistent set of categories from the
messy free text (inconsistent casing, double spaces, blanks, "N/A"). Decide how to treat truly blank
reasons versus explicit "N/A" — are they the same thing?

**T25.** Fix the `weather_daily.csv` mixed-date-format column and the missing precipitation value
from T14, and standardize the Bengaluru/Bangalore city name mismatch so this file can later be
joined against store/customer city fields without silent row loss.

**T26.** Persist your cleaned versions of the customer, product, and weather tables to disk in a
format that preserves dtypes (not plain CSV, or if CSV, explain what you'd lose and how you'd guard
against it on reload).

---

## Phase 3 — Building the Customer 360

**T27.** Merge `customers_master.csv` (cleaned) with `customers_crm_export.json` following Fatima's
rule exactly: CRM wins for email/tier when both exist, master's `full_name` wins on conflict, and
customers appearing in only one source are kept. Do not lose anyone.

**T28.** Map the CRM's `loyaltyTier` (Tier1–Tier4) to the master's `segment` labels (Platinum/Gold/
Silver/Bronze) using Fatima's mapping, and reconcile it against each customer's existing `segment`
where both are known. Quantify how many customers actually match Fatima's offhand claim that "8
customers were never migrated to Platinum" — does the data support that number?

**T29.** Add a `source` (or lineage) column to the unified customer table indicating whether each
row came from `master_only`, `crm_only`, or `both`. What does the relative size of these three
groups suggest about how complete each source is on its own?

**T30.** Validate that `customer_id` is truly unique in your final unified customer dimension. If
your merge produced duplicates you didn't expect, find out exactly why before moving on — don't
just `drop_duplicates()` and hope.

**T31.** Produce a summary of customer counts by country and by (now-standardized) segment. Sanity
check it against the raw row counts from Phase 0 — do the totals reconcile?

**T32.** The new UAE customers (see the schema change log) have no matching row in `stores.tsv` or
`fx_rates.csv`. Decide how your customer dimension should represent them, and flag — don't silently
drop — anything downstream that can't yet be computed for that market.

---

## Phase 4 — Transaction Reconciliation & Currency Normalization

**T33.** Concatenate the three quarterly transaction files into one DataFrame, reconciling the
schema drift between them (renamed `currency`/`currency_code` column, `discount_pct` and `channel`
missing in Q1, `return_flag` missing in Q1/Q2, reordered columns in Q3). Choose sensible fill values
for columns that don't exist yet in earlier quarters and be explicit about why those defaults are
safe.

**T34.** Parse `txn_timestamp` across all three quarters into one consistent, timezone-aware UTC
datetime column, given that Q1 is UTC with `Z`, Q2 is naive (timezone unknown — but you know which
system produced it and roughly what it should be from the schema change log), and Q3 has explicit
per-row UTC offsets (plus a few `Z`-suffixed online transactions). State your assumption for Q2
explicitly since it can't be derived from the data alone.

**T35.** Resolve the `transaction_id` collision Chris warned you about between Q1 and Q2. Show that
it's a genuine collision (two different real transactions sharing an ID) rather than a duplicate
extract of the same transaction, and construct a reliable unique transaction key for the rest of the
analysis.

**T36.** Identify the point-of-sale correction rows (negative `quantity`) per Neha's email. Net each
one against its original transaction rather than treating it as a separate line or as a formal
return. Explain how you're distinguishing a "correction" from a legitimate negative-quantity data
error, if any exist.

**T37.** Join `fx_rates.csv` to your transaction table to convert every amount to USD. Rates are
published monthly but transactions happen daily — pick and justify a join strategy that doesn't
require an exact date match, and handle the fact that `fx_rates.csv` has no rate for the transactions
priced implicitly against the UAE market.

**T38.** Compute gross transaction-level revenue in USD. Then join `returns_log.csv` (also
multi-currency — check whether `refund_currency` always matches the original transaction's currency)
to compute net-of-returns revenue, per the CFO's final instruction to report both, not just one.

**T39.** Produce gross and net revenue by store and by month, clearly labeled as two separate
figures per Marcus's revised request — and note where an earlier draft of yours (if you built one
before his second email) would have reported the wrong thing.

**T40.** Flag `ONLINE` transactions and guest-checkout (`CUST-9xxx`) transactions in the final
transaction table with explicit indicator columns, rather than leaving them to be silently mishandled
downstream by anyone who assumes every transaction has a matching store and a matching known
customer.

**T41.** After applying the correction-netting logic from T36, verify that your revenue figures
don't have any surprising sign errors — sanity-check that total revenue is positive at every
store/month, and if it isn't, find out whether that's real (e.g., a return-heavy month) or a bug in
your logic.

**T42.** Write a short note (2–4 sentences) on what you'd need from Meridian to fully validate T34's
Q2 timezone assumption, and what the practical impact would be on reported daily revenue if your
assumption is off by a few hours in either direction.

---

## Phase 5 — GroupBy & Aggregation Analysis

**T43.** Compute total gross revenue, transaction count, and average order value per store per
month using named aggregations in a single `groupby` call.

**T44.** Find the top 3 products by revenue and, separately, by units sold, within each country.
Are they the same products? What does a divergence tell a merchandiser that either ranking alone
wouldn't?

**T45.** Build a customer-level summary table: total spend (USD), number of orders, average order
value, first purchase date, and last purchase date — one row per customer, using as few passes over
the data as you can justify.

**T46.** Using `groupby(...).transform(...)`, add a column to the transaction table showing each
transaction's revenue as a percentage of that customer's total spend, without collapsing the
transaction-level granularity.

**T47.** Use `groupby(...).filter(...)` to isolate customers with two or more orders. How does the
size of this group compare to the total customer count, and why does that number matter for the
churn model Priya asked for?

**T48.** Write a custom aggregation (via `.agg()` with a named function, or `.apply()`) that computes
the interquartile range of order value per store. Which stores have the widest spread, and what
would you check before concluding that's a meaningful signal rather than noise from a small sample?

**T49.** Rank stores within each country by monthly revenue (1 = best that month). Identify any
store whose rank is highly volatile month to month versus one that's consistently at the top or
bottom — what's the practical difference in the story you'd tell about each?

**T50.** Compare average `discount_pct` by `channel` and by `segment`. Is there a combination that
stands out, and is the sample size behind it large enough to trust?

**T51.** Compute month-over-month revenue growth per store as a percentage, and identify the
store/month with the single largest swing in either direction. Investigate whether it's explained by
something else you already found (a data issue) or looks like a real business event.

---

## Phase 6 — Combining Data & Validating Joins

**T52.** Merge cleaned transactions with `products.csv`. Confirm the relationship is many-to-one as
expected, and check for any `product_id` in transactions with no match in the catalog.

**T53.** Merge transactions with your unified customer dimension using an indicator to see the match
outcome for every row. Quantify how many "unmatched" rows are guest checkouts (expected, per Neha)
versus something else (not expected) — and describe how you told the two apart.

**T54.** Merge transactions with `stores.tsv` to attach store metadata (country, city, format).
Handle the `ONLINE` rows so they don't simply vanish from a left join's usefulness — what
store-level attributes, if any, make sense to assign to them?

**T55.** Here is a colleague's merge code for attaching each store's manager's name to every
transaction via `employees.csv`:
```python
result = transactions.merge(
    employees, left_on="store_id", right_on="store_id", how="left"
)
```
Run something equivalent and compare `len(result)` to `len(transactions)`. Explain precisely why
they differ, tracing it back to a specific row (or rows) you already found earlier in this project,
and fix the merge so it produces one manager per transaction as intended.

**T56.** Concatenate the three `inventory_2025-*.csv` snapshots into one table, recovering the
snapshot date from each filename (it is not a column in the data). Confirm the resulting table has
the date correctly attached to every row, not just the first.

**T57.** Merge the combined inventory table with `products.csv` and `stores.tsv` to compute, for
each month-end snapshot, which store/product combinations are at or below `reorder_level`. Answer
Neha's question: is the stockout situation improving or worsening from January to March?

**T58.** Use `merge(..., validate=...)` deliberately on at least one of your joins above to catch an
unintended one-to-many fan-out before it happens, rather than after. Show a case where adding
`validate` would have caught a mistake you might otherwise have missed.

**T59.** Reconcile your transaction-level gross revenue (aggregated to store/month) against
`finance_erp_export.sql`'s `general_ledger` table. Resolve the duplicate S01/January row per Marcus's
"later row wins" instruction, and explicitly handle the missing S08/March row — do not let a missing
ledger row silently read as zero and don't let it silently disappear from your reconciliation report
either. Report the percentage gap per store/month and flag anything over 2%, per the CFO's threshold.

**T60.** For any store/month where your reconciliation gap exceeds 2%, list the plausible
contributing causes from everything you've learned so far (currency conversion source mismatch,
grain mismatch, timing of month-end cutoffs, guest checkouts, etc.) — you don't need to fully resolve
every gap, but you do need to show you're reasoning about *why*, not just reporting the number.

---

## Phase 7 — Reshaping for Reporting

**T61.** Build a pivot table of gross revenue with stores as rows and months as columns. Then
`melt()` it back to long format and confirm you get back (up to row order) what you started with.

**T62.** Produce a `crosstab` of customer counts by segment and country. Add row and column margins
and interpret what the margin totals represent.

**T63.** Take a `groupby(["country", "store_id"]).agg(...)` result with a MultiIndex and `unstack()`
one level to produce a wide table suitable for a spreadsheet-style report. Then `stack()` it back.
When would you actually prefer to ship the wide version to a stakeholder versus the long version to
a plotting library?

**T64.** Reshape the warehouse sensor readings so you have one row per day per warehouse with
temperature and humidity as separate columns (they may currently be one row per reading with gaps).
Where a day has no reading at all for a warehouse, decide how that should appear in the reshaped
table and why.

**T65.** Build a MultiIndex summary table of gross revenue with levels `country → store_id → month`,
and show two different ways of retrieving "all of India's rows" from it.

**T66.** Take the wide, pivoted revenue-by-store-by-month table from T61 and explain, concretely,
why it would be a poor input to a churn feature table or an ML pipeline generally, compared to the
long/tidy transaction-level or customer-level tables from earlier phases.

**T67.** Build a `pivot_table` of average order value by `segment` (rows) and `channel` (columns),
using a non-default aggregation function, and explain what `pivot_table`'s handling of missing
segment/channel combinations gives you for free that a manual `groupby` + reshape wouldn't.

---

## Phase 8 — Time Series

**T68.** Build a single, clean, timezone-aware datetime index for the sensor readings from each
warehouse (resolving the mixed `Z` / offset / naive timestamp formats — note WH2's naive timestamps
need the same kind of judgment call as the Q2 transactions did in T34, but for a different country).

**T69.** For each warehouse, identify the gaps in the reading schedule (missing expected days) using
`resample` or `asfreq` rather than eyeballing it. Which warehouse has the most gaps?

**T70.** Compute a rolling 3-reading average temperature per warehouse and flag any point where the
rolling average itself (not just a single reading) exceeds a cold-chain-relevant threshold you
choose and justify for WH1 specifically (it's the cold-storage site).

**T71.** Handle the `-999` sensor reading. Is it more appropriate to treat it as missing data, an
outlier to cap, or something else? Justify against how you'd treat it differently from the
legitimate 9.6°C excursion in the same file.

**T72.** Using an expanding window, compute cumulative gross revenue by month for the company as a
whole, and separately per country. At what point in the year does India overtake (or fail to
overtake) the UK in cumulative revenue, if at all?

**T73.** Create a lag/shift feature showing each store's prior month's revenue alongside its current
month's revenue, and use it to compute month-over-month growth (if you didn't already build this
exact feature differently in T51, reconcile any difference between the two approaches).

**T74.** Resample daily transaction revenue to weekly totals per country. Which week had the single
highest company-wide revenue, and does it line up with anything in `marketing_campaigns.json`?

**T75.** Using `merge_asof`, join the (now city-standardized) `weather_daily.csv` to transactions by
nearest date within each city, and test Ops's hunch: is there a measurable difference in in-store
revenue on/near high-precipitation or extreme-temperature days versus typical days? State clearly
whether your evidence is strong, weak, or inconclusive given the sample size — don't overclaim.

**T76.** Build two recency/frequency features for the churn table: days since each customer's last
purchase (as of 2025-09-30) and number of purchases in the trailing 90 days. Handle customers with
zero purchases in the window without introducing a silent divide-by-zero or a misleading default.

---

## Phase 9 — MultiIndex

**T77.** Build the revenue-by-`country`/`store_id`/`month` table from T65 with an explicit
`set_index`, and show it is sorted correctly for fast, warning-free partial-label slicing — start
from an unsorted version and demonstrate the specific problem that causes.

**T78.** Using `.xs()`, extract every row for `store_id == "S04"` regardless of country/month level
position, and explain when you'd reach for `.xs()` over `.loc` with a tuple.

**T79.** `swaplevel` the country and store levels of your MultiIndex table and re-sort it. Confirm
that a slice which worked before the swap now needs to be written differently.

**T80.** Take a `groupby(["store_id", "channel"]).agg(...)` result that produces a MultiIndex on the
*columns* (from multiple named aggregations), and flatten it into single-level, readable column
names suitable for a CSV export to a non-technical stakeholder.

**T81.** Demonstrate the `reset_index()` → transform → `set_index()` round trip on one of your
MultiIndex tables, and explain a concrete situation from this project where working with the index
reset (flat) was actually easier than keeping the MultiIndex.

**T82.** Deliberately trigger and then explain a `KeyError` from attempting to `.loc` into a
MultiIndex with a level value that doesn't exist at that position (e.g., using a store_id at the
position where a country is expected). What does the error tell you about how MultiIndex label
lookup actually works?

**T83.** Using hierarchical aggregation, compute India's total revenue directly from the
`country`/`store_id`/`month` MultiIndex table two different ways (e.g., a level-based `groupby` sum
versus a slice-then-sum) and confirm they agree.

---

## Phase 10 — Performance

**T84.** You need to convert every transaction's local-currency amount to USD. Compare (conceptually
or by timing it) a vectorized merge-and-multiply approach against an `apply(axis=1)` row-wise lookup
approach and a plain Python loop with `iterrows()`. Report the pattern you'd actually ship and why.

**T85.** Compute `memory_usage(deep=True)` for your cleaned transaction table before and after
converting appropriate repeated-string columns (e.g., `store_id`, `currency`, `channel`) to
`category` dtype. Quantify the savings and explain why `category` helps here specifically but
wouldn't help much for a column like `transaction_id`.

**T86.** Here is a snippet a colleague wrote to flag high-value transactions:
```python
high_value = transactions[transactions["store_id"] == "S01"]
high_value["flag"] = high_value["revenue_usd"] > 500
```
Explain what warning this throws, why, and rewrite it correctly.

**T87.** Compare filtering the transaction table with boolean indexing versus an equivalent
`.query()` expression for a multi-condition filter (e.g., country == "IN" and revenue over some
threshold and within a date range). Are the results identical? Is one clearly preferable here, and
would your answer change on a table 100x larger?

**T88.** Downcast the numeric columns of `warehouse_sensor_logs.csv` (temperature, humidity) to the
smallest safe dtypes and report the memory savings. Is this optimization worth doing for a table this
size in practice, or is it the kind of thing that only matters at a much larger scale? Justify either
answer.

**T89.** Here is a colleague's approach to computing each customer's total spend:
```python
totals = {}
for cust in transactions["customer_id"].unique():
    totals[cust] = transactions[transactions["customer_id"] == cust]["revenue_usd"].sum()
```
Identify why this scales badly, and replace it with an equivalent, efficient pandas expression.

**T90.** Sort the full multi-quarter transaction table once and reuse it for both T51-style
month-over-month calculations and any nearest-date joins (T75), rather than re-sorting per
operation. Explain, in terms of what pandas actually has to do internally, why repeated unnecessary
sorts on a large table are a performance smell worth catching in code review.

---

## Phase 11 — EDA & Statistical Validation

**T91.** Produce descriptive statistics (`describe()`, plus at least one statistic it doesn't give
you by default, such as skew or a percentile it omits) for order value, segmented by customer
`segment`. What's notable about how the shape of the distribution changes across segments?

**T92.** Using the IQR method (or another method of your choice, justified), flag customer-level
total-spend outliers. Manually inspect the top few — do they look like legitimate high-value
customers, or like a data problem you haven't caught yet?

**T93.** Compare average order value across US, UK, and India. Do this both on raw local-currency
figures (explaining why that comparison is misleading) and on your USD-normalized figures
(explaining why that one is fair), to make the point concrete rather than abstract.

**T94.** Examine the relationship between `discount_pct` and `quantity` purchased. Is there a
visible relationship, and what's a plausible confound (something else that varies alongside both)
that would stop you from calling it causal?

**T95.** For each marketing campaign, compute conversion rate (`conversions / clicks`) and
click-through rate (`clicks / impressions`). Which channel performs best on each metric separately —
and does the "best" channel change depending on which metric you lead with?

**T96.** Construct a scenario, using the store-level and country-level revenue data you already
built, where an aggregated (country-level) trend and the underlying per-store trends tell visibly
different stories. Explain in your own words why this kind of thing (an aggregation masking or
reversing a pattern present in subgroups) is a risk any time you report a single rolled-up number.

**T97.** Estimate what share of total gross revenue comes from guest checkouts (`CUST-9xxx`) versus
identified customers. Does that share change your confidence in any customer-level conclusion you
drew earlier in the project (e.g., in T45 or T92)?

**T98.** Before finalizing any numbers for the board deck, run a smoke test: is total company gross
revenue for the three quarters in a plausible range given store count, average order value, and
rough order volume? If your number is off by an order of magnitude from a back-of-envelope estimate,
where would you go looking first?

---

## Phase 12 — ML Feature Engineering Prep

**T99.** Implement the compound churn label exactly as Priya specified: churned if no purchase in
the trailing 180 days as of 2025-09-30, **or** `status == "churned"` in the master file regardless of
recent activity — including the case of a customer with a recent reactivation purchase who should
still be labeled churned per her note. Exclude guest checkouts from this table entirely, as
instructed, rather than labeling them either way.

**T100.** Build recency, frequency, and monetary (RFM) features per customer as of the 2025-09-30
cutoff, using only transactions on or before that date — call out anywhere you'd risk leaking
information from after the cutoff if you weren't careful.

**T101.** Encode `segment` and `country` for modeling (one-hot or another approach of your choice),
and explain your choice given that `segment` is ordinal (per T21) while `country` is not.

**T102.** Decide how to handle the customer-level outliers you flagged in T92 for the modeling table
specifically — the right answer for a feature table isn't necessarily the same as the right answer
for a summary report, explain why.

**T103.** Assemble the final feature table (one row per non-guest customer) joining RFM features,
demographic features, churn label, and segment/country encodings. Verify there are no unexpected
nulls introduced by the joins themselves.

**T104.** Export the final feature table to a format appropriate for handing to an ML team (not
necessarily CSV — justify your choice), and write a short data card documenting every column, its
source, and any transformation applied to it.

**T105.** Write 3–5 sentences documenting, precisely, why guest checkouts were excluded rather than
labeled, and what the ML team should do if they later want to score a guest checkout for churn risk
using this pipeline as a template.

---

## Phase 13 — Debugging Challenges

For each snippet below (all inspired by real mistakes made earlier in this project's data), state
what it actually does, why that's wrong given what you now know about this dataset, and provide a
corrected version.

**T106.**
```python
transactions["revenue_usd"] = transactions["unit_price"] * transactions["quantity"] * transactions["rate_to_usd"]
```
(assume `rate_to_usd` was merged in from `fx_rates.csv` as in T37)

**T107.**
```python
customer_totals = transactions.groupby("customer_id")["revenue_usd"].transform("sum")
transactions["pct_of_total"] = transactions["revenue_usd"] / customer_totals
top_customers = transactions.groupby("customer_id").agg({"pct_of_total": "sum"})
```

**T108.**
```python
q1 = pd.read_csv("data/transactions_2025_q1.csv")
q2 = pd.read_csv("data/transactions_2025_q2.csv")
all_txns = pd.concat([q1, q2], axis=1)
```

**T109.**
```python
recent = transactions[transactions["txn_timestamp"] >= "2025-07-01"]
recent = recent[recent["txn_timestamp"] < "2025-08-01"]
recent.dropna(inplace=True)
july_total = recent.revenue_usd.sum()
```
(assume this is meant to compute total July revenue across *all three* quarterly files, not just
one)

**T110.** A colleague claims this correctly finds every customer who has never made a purchase:
```python
never_purchased = customers[~customers["customer_id"].isin(transactions["customer_id"])]
```
Given everything you know about `CUST-9xxx` guest IDs and the master/CRM merge from Phase 3, explain
the specific way this could mislead someone, even if it "runs fine."

---

## Phase 14 — Communicating Findings

**T111.** Write the data-quality memo referenced in T16 as a finished, stakeholder-ready document —
assume the reader is Priya, who is technical but has not looked at the raw files herself.

**T112.** Write the revenue reconciliation memo for Marcus (CFO), explaining your gross/net
methodology, the S01 duplicate and S08 missing-row handling, and any store/month over the 2% gap
threshold with your best explanation for each.

**T113.** Write the short methodology paragraph for the ML team covering the churn definition,
exclusions, and cutoff date from Phase 12, suitable for inclusion in a model card.

**T114.** Write a half-page executive summary covering: top-line gross and net revenue, the
best- and worst-trending store, the cold-chain risk flag from T70/T71, and the stockout finding from
T57 — written for someone who will read only this page and nothing else you produced.

**T115.** Finalize your decision log: for every place in this project where you made a judgment call
because the data or the instructions were ambiguous or genuinely conflicting (there are at least a
dozen), record what you decided and why in one or two sentences each.

**T116.** Revisit `data/data_dictionary.md` one more time now that the project is done. List every
specific claim in it that turned out to be false, and for each one, name the task above where you
discovered it.

---

*End of case study. There is no answer key included in this folder. If you want your work checked
against a structured rubric and concept-by-concept breakdown, ask for it explicitly.*
