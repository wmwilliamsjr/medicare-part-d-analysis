-- =====================================================================
-- Project 1: Top 20 Florida Prescribers by Total Drug Cost
-- =====================================================================
-- Business question:
--   Which Florida-based Medicare Part D prescribers drive the highest
--   total drug costs across all the drugs they prescribe?
-- Why it matters:
--   In managed care, identifying high-spend prescribers is the first
--   step in provider engagement programs, formulary education, and
--   audit prioritization. This is a standard pharmacy-team analysis.
-- =====================================================================

USE medicare_part_d;

SELECT
    prscrbr_npi,
    prscrbr_last_org_name,
    prscrbr_first_name,
    prscrbr_type,
    prscrbr_city,
    -- Aggregate across all drugs each prescriber prescribed
    SUM(tot_drug_cst)        AS total_drug_cost,
    SUM(tot_clms)            AS total_claims,
    SUM(tot_benes)           AS total_beneficiaries,
    COUNT(DISTINCT gnrc_name) AS distinct_drugs_prescribed
FROM prescriber_drug
WHERE prscrbr_state_abrvtn = 'FL'
  AND tot_drug_cst IS NOT NULL
GROUP BY
    prscrbr_npi,
    prscrbr_last_org_name,
    prscrbr_first_name,
    prscrbr_type,
    prscrbr_city
ORDER BY total_drug_cost DESC
LIMIT 20;