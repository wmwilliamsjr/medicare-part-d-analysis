-- =====================================================================
-- Project 1: State-Level Cost-per-Beneficiary Ranking
-- =====================================================================
-- Business question:
--   Rank all 50 states + DC + territories by Medicare Part D
--   cost-per-beneficiary. Where does Florida sit nationally?
-- Why it matters:
--   Within-state analysis (queries 2-7) tells one story; national
--   ranking puts that story in context. A state that's #1 in spend
--   per beneficiary warrants different managed-care strategy than
--   a state at #40. This is also a standard slide in any internal
--   pharmacy presentation comparing markets.
-- Methodology note:
--   "Cost per beneficiary" here is more precisely "cost per
--   bene-drug combo" — the same person appears multiple times across
--   the drugs they took. This is the natural grain of the CMS file
--   and matches what other state-level analyses publish.
-- =====================================================================

USE medicare_part_d;

SELECT
    prscrbr_state_abrvtn               AS state,
    SUM(tot_drug_cst)                  AS total_state_cost,
    SUM(tot_benes)                     AS total_bene_drug_combos,
    ROUND(
        SUM(tot_drug_cst) / NULLIF(SUM(tot_benes), 0),
        2
    ) AS cost_per_bene_drug,
    -- RANK() assigns a national rank by cost-per-beneficiary descending.
    -- Empty OVER() means rank across the entire result, no partition.
    -- Ties (unlikely with 2-decimal precision) would share rank
    -- and the next rank would skip.
    RANK() OVER (
        ORDER BY SUM(tot_drug_cst) / NULLIF(SUM(tot_benes), 0) DESC
    ) AS national_rank
FROM prescriber_drug
WHERE prscrbr_state_abrvtn IS NOT NULL
  AND tot_benes IS NOT NULL
  AND tot_drug_cst IS NOT NULL
GROUP BY prscrbr_state_abrvtn
ORDER BY cost_per_bene_drug DESC;