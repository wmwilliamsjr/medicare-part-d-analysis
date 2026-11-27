-- =====================================================================
-- Project 1: Top 20 Most Expensive Drugs Nationally
-- =====================================================================
-- Business question:
--   Which individual drugs drive the most Medicare Part D spending
--   across all 50 states? These are the drugs a formulary committee
--   or pharmacy benefit manager would scrutinize most.
-- Why it matters:
--   Identifying top-spend drugs is the starting point for formulary
--   management, prior authorization criteria, and price negotiation
--   priorities at any pharmacy benefit manager or health plan.
-- =====================================================================

USE medicare_part_d;

SELECT
    gnrc_name,
    -- Aggregate across all prescribers nationally
    SUM(tot_drug_cst)        AS total_spend,
    SUM(tot_clms)            AS total_claims,
    SUM(tot_benes)           AS total_beneficiaries,
    -- Cost per claim is a useful normalized metric.
    -- NULLIF protects against divide-by-zero for any edge cases.
    ROUND(
        SUM(tot_drug_cst) / NULLIF(SUM(tot_clms), 0),
        2
    ) AS avg_cost_per_claim
FROM prescriber_drug
WHERE tot_drug_cst IS NOT NULL
  AND tot_clms IS NOT NULL
  AND gnrc_name IS NOT NULL
GROUP BY gnrc_name
ORDER BY total_spend DESC
LIMIT 20;