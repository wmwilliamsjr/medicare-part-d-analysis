-- =====================================================================
-- Project 1: Florida Within-Specialty Outliers (Window Function)
-- =====================================================================
-- Business question:
--   Within each prescriber specialty in Florida, who are the
--   statistical outliers — prescribers whose cost-per-beneficiary
--   is in the top 5% relative to peers in their OWN specialty?
-- Why it matters:
--   Absolute-cost rankings (queries 1, 4) identify big-dollar
--   prescribers but tell you little about whether their spending is
--   unusual for their specialty. A $500K/patient oncologist is
--   normal; a $500K/patient internist is anomalous. Peer-relative
--   ranking surfaces the prescribers worth investigating regardless
--   of specialty.
-- Methodology:
--   - Filter to prescribers with at least 50 total beneficiaries to
--     avoid micro-panel noise (a doctor with 3 patients on one
--     expensive drug would dominate otherwise).
--   - NTILE(20) splits each specialty into 20 equal buckets ranked by
--     cost-per-beneficiary. Bucket 20 = top 5% within that specialty.
-- =====================================================================

USE medicare_part_d;

-- Step 1: Aggregate to one row per prescriber within Florida
WITH prescriber_summary AS (
    SELECT
        prscrbr_npi,
        prscrbr_last_org_name,
        prscrbr_first_name,
        prscrbr_type,
        prscrbr_city,
        SUM(tot_drug_cst) AS total_cost,
        SUM(tot_benes)    AS total_benes,
        -- Cost-per-beneficiary at the prescriber level
        SUM(tot_drug_cst) / NULLIF(SUM(tot_benes), 0) AS cost_per_bene
    FROM prescriber_drug
    WHERE prscrbr_state_abrvtn = 'FL'
      AND tot_benes IS NOT NULL
      AND tot_drug_cst IS NOT NULL
      AND prscrbr_type IS NOT NULL
    GROUP BY
        prscrbr_npi, prscrbr_last_org_name, prscrbr_first_name,
        prscrbr_type, prscrbr_city
    -- Require at least 50 beneficiaries to make the ratio meaningful
    HAVING SUM(tot_benes) >= 50
),
-- Step 2: Within each specialty, rank prescribers into 20 buckets
-- by cost_per_bene. Bucket 20 = top 5% within that specialty.
ranked AS (
    SELECT
        *,
        NTILE(20) OVER (
            PARTITION BY prscrbr_type
            ORDER BY cost_per_bene
        ) AS specialty_ventile
    FROM prescriber_summary
)
-- Step 3: Keep only the top 5% within each specialty,
-- then sort by absolute cost-per-beneficiary descending.
SELECT
    prscrbr_npi,
    prscrbr_last_org_name,
    prscrbr_first_name,
    prscrbr_type,
    prscrbr_city,
    ROUND(cost_per_bene, 2) AS cost_per_beneficiary,
    total_benes,
    ROUND(total_cost, 2) AS total_cost
FROM ranked
WHERE specialty_ventile = 20
ORDER BY cost_per_bene DESC
LIMIT 30;