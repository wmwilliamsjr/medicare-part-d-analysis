-- =====================================================================
-- Project 1: Database and table setup
-- Run once before python/load_data.py. Schema exported from the original
-- database with SHOW CREATE TABLE prescriber_drug.
-- Note: prscrbr_state_abrvtn is VARCHAR(10), not 2, because the CMS file
-- includes territories and military addresses (61 distinct values).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS medicare_part_d;
USE medicare_part_d;

CREATE TABLE IF NOT EXISTS prescriber_drug (
  prscrbr_npi           BIGINT        DEFAULT NULL,
  prscrbr_last_org_name VARCHAR(255)  DEFAULT NULL,
  prscrbr_first_name    VARCHAR(255)  DEFAULT NULL,
  prscrbr_city          VARCHAR(255)  DEFAULT NULL,
  prscrbr_state_abrvtn  VARCHAR(10)   DEFAULT NULL,
  prscrbr_state_fips    VARCHAR(10)   DEFAULT NULL,
  prscrbr_type          VARCHAR(255)  DEFAULT NULL,
  prscrbr_type_src      VARCHAR(50)   DEFAULT NULL,
  brnd_name             VARCHAR(255)  DEFAULT NULL,
  gnrc_name             VARCHAR(255)  DEFAULT NULL,
  tot_clms              INT           DEFAULT NULL,
  tot_30day_fills       DECIMAL(15,2) DEFAULT NULL,
  tot_day_suply         INT           DEFAULT NULL,
  tot_drug_cst          DECIMAL(15,2) DEFAULT NULL,
  tot_benes             INT           DEFAULT NULL,
  ge65_sprsn_flag       VARCHAR(5)    DEFAULT NULL,
  ge65_tot_clms         INT           DEFAULT NULL,
  ge65_tot_30day_fills  DECIMAL(15,2) DEFAULT NULL,
  ge65_tot_drug_cst     DECIMAL(15,2) DEFAULT NULL,
  ge65_tot_day_suply    INT           DEFAULT NULL,
  ge65_bene_sprsn_flag  VARCHAR(5)    DEFAULT NULL,
  ge65_tot_benes        INT           DEFAULT NULL,
  KEY idx_state (prscrbr_state_abrvtn),
  KEY idx_npi   (prscrbr_npi),
  KEY idx_drug  (gnrc_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
