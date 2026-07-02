-- Meridian Retail Group: General Ledger export from the ERP finance system
-- Grain: one row per store per calendar month (NOT per transaction)
-- Figures are already expressed in USD, converted by Finance's own FX process --
-- which runs on a different schedule than the fx_rates.csv table used by Marketing/Analytics.
-- Exported 2025-04-02 by finance-etl-service. See docs/03_schema_change_log.md for known issues.

CREATE TABLE general_ledger (
    store_id      TEXT,
    period        TEXT,   -- 'YYYY-MM'
    revenue_usd   REAL,
    cogs_usd      REAL,
    opex_usd      REAL
);

INSERT INTO general_ledger (store_id, period, revenue_usd, cogs_usd, opex_usd) VALUES
('S01', '2025-01', 42500.00, 21000.00, 9800.00),
('S01', '2025-01', 44120.00, 21500.00, 9800.00),
('S01', '2025-02', 39800.00, 19500.00, 9600.00),
('S01', '2025-03', 47250.00, 23100.00, 10100.00),
('S02', '2025-01', 31200.00, 15400.00, 7800.00),
('S02', '2025-02', 29900.00, 14700.00, 7700.00),
('S02', '2025-03', 33500.00, 16200.00, 8000.00),
('S03', '2025-01', 22100.00, 10800.00, 6200.00),
('S03', '2025-02', 21400.00, 10500.00, 6100.00),
('S03', '2025-03', 24300.00, 11900.00, 6400.00),
('S04', '2025-01', 28900.00, 14100.00, 7100.00),
('S04', '2025-02', 27600.00, 13500.00, 7000.00),
('S04', '2025-03', 30200.00, 14800.00, 7300.00),
('S05', '2025-01', 19800.00, 9700.00, 5400.00),
('S05', '2025-02', 18900.00, 9200.00, 5300.00),
('S05', '2025-03', 21100.00, 10300.00, 5600.00),
('S06', '2025-01', 26500.00, 12900.00, 6800.00),
('S06', '2025-02', 25100.00, 12200.00, 6700.00),
('S06', '2025-03', 28800.00, 14000.00, 7000.00),
('S07', '2025-01', 17200.00, 8400.00, 4900.00),
('S07', '2025-02', 16500.00, 8100.00, 4800.00),
('S07', '2025-03', 18700.00, 9100.00, 5000.00),
('S08', '2025-01', 12400.00, 6100.00, 3600.00),
('S08', '2025-02', 11900.00, 5800.00, 3500.00),
('ONLINE', '2025-01', 15600.00, 7200.00, 4100.00),
('ONLINE', '2025-02', 16800.00, 7700.00, 4300.00),
('ONLINE', '2025-03', 19200.00, 8800.00, 4700.00);

-- KNOWN ISSUE (logged 2025-04-02 by finance-etl-service):
-- S08 (Delhi) March 2025 row failed to load because of an ERP timeout.
-- Finance has NOT yet re-run the export. Do not assume $0 revenue for S08 in March.
