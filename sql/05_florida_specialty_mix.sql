-- =====================================================================
-- Project 1: Florida Prescriber Specialty Mix
-- =====================================================================
-- Business question:
--   Which prescriber specialties drive Medicare Part D prescription
--   volume and cost in Florida? Different specialties warrant
--   different managed-care interventions.
-- Why it matters:
--   A pharmacy benefit manager designs different programs by specialty:
--     - Oncology: prior authorization, specialty pharmacy routing
--     - Primary care: generic substitution, adherence programs
--     - Cardiology: anticoagulant management, statin step therapy
--   Knowing where the dollars and volume sit by specialty is the
--   first step in any pharmacy-team strategic plan.
-- Methodology note:
--   Aggregates at the (state, specialty) level using existing index
--   on prscrbr_state_abrvtn. Filters out null specialties (~1-2% of
--   rows) to keep the ranking clean.
-- =====================================================================

USE medicare_part_d;

SELECT
    prscrbr_type,
    -- COUNT(DISTINCT NPI) gives us the number of UNIQUE prescribers,
    -- not the row count. One prescriber appears many times in the data
    -- (once per drug they prescribed), so DISTINCT matters here.
    COUNT(DISTINCT prscrbr_npi)   AS num_prescribers,
    SUM(tot_clms)                 AS total_claims,
    SUM(tot_drug_cst)             AS total_cost,
    -- Average spend per prescriber in this specialty — a useful
    -- normalized metric. An oncologist will have huge per-prescriber
    -- spend; an NP much lower.
    ROUND(
        SUM(tot_drug_cst) / NULLIF(COUNT(DISTINCT prscrbr_npi), 0),
        0
    ) AS avg_cost_per_prescriber
FROM prescriber_drug
WHERE prscrbr_state_abrvtn = 'FL'
  AND prscrbr_type IS NOT NULL
GROUP BY prscrbr_type
ORDER BY total_cost DESC
LIMIT 20;