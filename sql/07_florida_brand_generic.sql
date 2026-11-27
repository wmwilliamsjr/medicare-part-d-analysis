-- =====================================================================
-- Project 1: Florida Brand vs. Generic Prescribing
-- =====================================================================
-- Business question:
--   What share of Florida Medicare Part D prescribing is brand-name
--   vs. generic, and how does cost differ per claim?
-- Why it matters:
--   Generic substitution is the highest-leverage cost lever in
--   pharmacy benefit management. Brand-name drugs typically cost
--   5-20x more per claim than their generic equivalents for the
--   same clinical effect. Quantifying the existing split tells a
--   pharmacy team how much room remains for cost reduction via
--   generic substitution programs, mandatory generic policies, or
--   physician education.
-- Methodology:
--   This is a simplified heuristic: a prescription is "Generic" if
--   the brand name matches the generic name (UPPER comparison handles
--   case differences). In production, NDC-level brand flags are more
--   accurate — but for a population-scale ratio analysis, the name
--   match is well within acceptable error.
-- =====================================================================

USE medicare_part_d;

SELECT
    -- Classify each row by brand vs. generic using a simple heuristic
    CASE
        WHEN UPPER(brnd_name) = UPPER(gnrc_name) THEN 'Generic'
        ELSE 'Brand'
    END AS prescription_type,
    -- Aggregate counts and dollars across all FL rows
    COUNT(*)            AS num_prescription_lines,
    SUM(tot_clms)       AS total_claims,
    SUM(tot_drug_cst)   AS total_cost,
    -- Cost per claim is the headline comparison metric.
    -- A brand-vs-generic cost ratio of 10x+ is typical.
    ROUND(
        SUM(tot_drug_cst) / NULLIF(SUM(tot_clms), 0),
        2
    ) AS cost_per_claim,
    -- Share of total claims for percentage framing
    ROUND(
        100.0 * SUM(tot_clms) / SUM(SUM(tot_clms)) OVER (),
        2
    ) AS pct_of_claims,
    -- Share of total cost — much different than claim share
    ROUND(
        100.0 * SUM(tot_drug_cst) / SUM(SUM(tot_drug_cst)) OVER (),
        2
    ) AS pct_of_cost
FROM prescriber_drug
WHERE prscrbr_state_abrvtn = 'FL'
  AND brnd_name IS NOT NULL
  AND gnrc_name IS NOT NULL
  AND tot_clms IS NOT NULL
  AND tot_drug_cst IS NOT NULL
GROUP BY prescription_type;