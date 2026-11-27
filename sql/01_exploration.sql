-- =====================================================================
-- Project 1: Exploration Queries
-- Purpose: Build familiarity with the dataset before writing analytical
-- queries. Outputs are for human inspection — not portfolio deliverables.
-- =====================================================================

USE medicare_part_d;

-- Q1: What does a typical row look like?
SELECT *
FROM prescriber_drug
LIMIT 3;

-- Q2: Which states have the most prescribing activity?
SELECT prscrbr_state_abrvtn,
       COUNT(*) AS row_count,
       COUNT(DISTINCT prscrbr_npi) AS prescriber_count
FROM prescriber_drug
GROUP BY prscrbr_state_abrvtn
ORDER BY row_count DESC
LIMIT 10;

-- Q3: What are the most-prescribed drugs (by claim count)?
SELECT gnrc_name,
       COUNT(*) AS prescriber_drug_combos,
       SUM(tot_clms) AS total_claims
FROM prescriber_drug
WHERE gnrc_name IS NOT NULL
GROUP BY gnrc_name
ORDER BY total_claims DESC
LIMIT 10;

-- Q4: How does NULL distribute across critical columns?
-- (Suppression flags exist because CMS hides small counts for privacy.)
SELECT
    SUM(CASE WHEN tot_drug_cst IS NULL THEN 1 ELSE 0 END) AS null_drug_cost,
    SUM(CASE WHEN tot_benes IS NULL THEN 1 ELSE 0 END) AS null_benes,
    SUM(CASE WHEN gnrc_name IS NULL THEN 1 ELSE 0 END) AS null_gnrc_name,
    COUNT(*) AS total_rows
FROM prescriber_drug;

-- Q5: What prescriber specialties show up most often in Florida?
SELECT prscrbr_type,
       COUNT(DISTINCT prscrbr_npi) AS num_fl_prescribers
FROM prescriber_drug
WHERE prscrbr_state_abrvtn = 'FL'
  AND prscrbr_type IS NOT NULL
GROUP BY prscrbr_type
ORDER BY num_fl_prescribers DESC
LIMIT 15;