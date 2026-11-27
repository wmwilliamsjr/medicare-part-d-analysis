-- =====================================================================
-- Project 1: Florida Cost per Beneficiary by Drug
-- =====================================================================
-- Business question:
--   For drugs prescribed to Florida Medicare patients, which ones cost
--   the most PER beneficiary served? High cost-per-beneficiary flags
--   drugs that warrant prior authorization, step therapy, or specialty
--   pharmacy routing in a managed-care formulary.
-- Why it matters:
--   Total spend (query 2) and per-patient cost are different questions
--   with different operational responses. A pharmacy team uses both:
--   total spend to set priorities, per-patient cost to design
--   utilization management policies.
-- Methodology note:
--   Filter to drugs with at least 100 Florida beneficiaries to avoid
--   noise from rare/orphan drugs serving 5-10 patients. Small-N
--   averages are unstable and would dominate a naive ranking.
-- =====================================================================

USE medicare_part_d;

SELECT
    gnrc_name,
    SUM(tot_drug_cst)        AS fl_total_spend,
    SUM(tot_benes)           AS fl_total_beneficiaries,
    SUM(tot_clms)            AS fl_total_claims,
    -- Cost per beneficiary served in Florida
    ROUND(
        SUM(tot_drug_cst) / NULLIF(SUM(tot_benes), 0),
        2
    ) AS cost_per_beneficiary
FROM prescriber_drug
WHERE prscrbr_state_abrvtn = 'FL'
  AND tot_benes IS NOT NULL
  AND tot_drug_cst IS NOT NULL
GROUP BY gnrc_name
-- HAVING filters AFTER the GROUP BY, unlike WHERE which filters BEFORE.
-- We need HAVING here because tot_benes is summed, not a raw column.
HAVING SUM(tot_benes) >= 100
ORDER BY cost_per_beneficiary DESC
LIMIT 25;