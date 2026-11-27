-- =====================================================================
-- Project 1: Florida vs. National Comparison for Top 10 Drugs
-- =====================================================================
-- Business question:
--   For the top 10 drugs by national Medicare Part D spend, how does
--   Florida's share compare to its expected share (~7% of national)?
-- Why it matters:
--   Florida is ~7% of US Medicare beneficiaries. Drugs where Florida
--   exceeds that share reveal concentrated patient populations (e.g.,
--   retirement-driven autoimmune, cancer referral centers, ATTR
--   cardiomyopathy). Drugs below 7% may reveal access gaps or
--   prescriber preference differences. Geographic-share analysis is a
--   standard tool for managed-care market planning.
-- Methodology:
--   1. Subquery finds the 10 drugs with highest national total spend.
--   2. Main query joins those drugs back to the full table and
--      computes Florida and national totals via CASE WHEN aggregation.
--   3. Calculates Florida's percentage share of national.
-- =====================================================================

USE medicare_part_d;

-- Step 1: Identify the top 10 drugs by national spend.
-- This is a derived table — runs first, produces a 10-row list.
WITH top_drugs AS (
    SELECT gnrc_name
    FROM prescriber_drug
    WHERE tot_drug_cst IS NOT NULL
      AND gnrc_name IS NOT NULL
    GROUP BY gnrc_name
    ORDER BY SUM(tot_drug_cst) DESC
    LIMIT 10
)
-- Step 2: For each of those drugs, compute FL and national totals.
SELECT
    p.gnrc_name,
    -- CASE WHEN inside SUM = conditional aggregation.
    -- This lets us compute Florida-only AND national totals in
    -- one pass through the data, no second query needed.
    SUM(CASE WHEN p.prscrbr_state_abrvtn = 'FL'
             THEN p.tot_drug_cst ELSE 0 END) AS fl_cost,
    SUM(CASE WHEN p.prscrbr_state_abrvtn = 'FL'
             THEN p.tot_benes ELSE 0 END)    AS fl_benes,
    SUM(p.tot_drug_cst) AS national_cost,
    SUM(p.tot_benes)    AS national_benes,
    -- Florida's % share of national spend for this drug
    ROUND(
        100.0 * SUM(CASE WHEN p.prscrbr_state_abrvtn = 'FL'
                         THEN p.tot_drug_cst ELSE 0 END)
        / NULLIF(SUM(p.tot_drug_cst), 0),
        2
    ) AS fl_pct_of_national_cost,
    -- Florida's % share of national beneficiaries (sanity check)
    ROUND(
        100.0 * SUM(CASE WHEN p.prscrbr_state_abrvtn = 'FL'
                         THEN p.tot_benes ELSE 0 END)
        / NULLIF(SUM(p.tot_benes), 0),
        2
    ) AS fl_pct_of_national_benes
-- INNER JOIN forces the row to exist in both tables —
-- effectively filters to just the top 10 drugs we identified.
FROM prescriber_drug p
INNER JOIN top_drugs t ON p.gnrc_name = t.gnrc_name
WHERE p.tot_drug_cst IS NOT NULL
GROUP BY p.gnrc_name
ORDER BY national_cost DESC;