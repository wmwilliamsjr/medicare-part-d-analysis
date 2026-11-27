# Medicare Part D Prescriber Analysis (2024)

**Author:** Wendell Williams Jr.
**Tools:** MySQL, Python (pandas, matplotlib), Databricks (Spark SQL via Serverless Warehouse)
**Dataset:** CMS Medicare Part D Prescribers - by Provider and Drug, 2024 (~28M rows)

---

## The Business Question

How does Medicare Part D prescribing in Florida compare to the rest of the country, and what does the data reveal about where managed-care plans should focus their pharmacy strategy?

Specifically:
- Who are the highest-spend prescribers and which drugs drive the most cost?
- How does Florida's market structure differ from national norms?
- Where are the leverage points for managed-care cost reduction?

## Why It Matters

Managed-care pharmacy teams at organizations like Molina Healthcare, CVS Caremark, Humana, and state Medicaid plans run analyses exactly like this every quarter to identify high-cost prescribers, target provider outreach, design prior authorization programs, and structure formularies. This project replicates that workflow on publicly available CMS data covering 28 million prescription records and over a million U.S. prescribers, using SQL, Python, and Databricks - the same toolkit used in production pharmacy analytics environments.

---

## What I Found

### 1. National drug spend is concentrated in just a few drug classes

The top 10 drugs by Medicare Part D spend accounted for over $80 billion in 2024. Three classes dominate:

- **Anticoagulants** - Apixaban (Eliquis) leads all Medicare Part D drugs at **$19.9 billion** in annual spend, with Rivaroxaban (Xarelto) adding another $5.4B
- **Diabetes / GLP-1 receptor agonists** - Semaglutide ($13.8B), Tirzepatide ($5.8B), and Dulaglutide ($4.8B) together exceeded **$24 billion** in Medicare spending on GLP-1 drugs alone
- **SGLT2 inhibitors** - Empagliflozin ($10.7B) and Dapagliflozin ($4.7B) for diabetes and heart failure

The combined diabetes-and-cardiometabolic drug class drove approximately $44 billion of the top-20 national spend.

### 2. Florida ranks #43 nationally in cost per beneficiary

Despite housing concentrated specialty centers, Florida ranks **#43 of 51** in Medicare Part D cost per beneficiary at **$247.38** - well below the top: DC ($501.65), NY ($395.82), CT ($378.96), MA ($361.49), NJ ($320.17).

Florida's enormous primary-care prescribing volume (17,710 Nurse Practitioners, 7,495 Internal Medicine physicians, 6,115 Family Practice prescribers) writing predominantly generic anticoagulants, statins, and antihypertensives dilutes the per-beneficiary average. **Florida is a high-volume, mid-cost market - structurally different from the high-cost specialty corridor of the Northeast.**

### 3. Brand-name drugs are 22% of Florida prescriptions but 91% of cost

The single most powerful finding for managed-care strategy:

| Type | Claims | Cost | Cost per Claim |
|---|---|---|---|
| Brand | 22% | 91% | $601 |
| Generic | 78% | 9% | $17 |

A 35x cost-per-claim differential. The 91% brand-cost share likely reflects the GLP-1 explosion and continued biologic spending without proportional biosimilar substitution. **Cost-reduction levers must target the brand-utilization pathway, not generic spending which is already efficient.**

### 4. Florida is over-indexed on Lenalidomide and under-indexed on Adalimumab

Comparing Florida's share of the top 10 national drugs to its expected ~7% share:

- **Lenalidomide (Revlimid, multiple myeloma)** - 8.38% of national beneficiaries, ~20% above expected. Consistent with Florida's concentration of myeloma referrals at Moffitt and Mayo Jacksonville.
- **Apixaban and Rivaroxaban** - 8.4-8.5% of national beneficiaries, consistent with Florida's older atrial fibrillation population.
- **Dulaglutide (Trulicity)** - only 4.78% of national cost (~32% below expected), suggesting in-class prescriber preference rather than overall GLP-1 underuse.
- **Adalimumab (Humira)** - only 5.61% of national cost, potentially reflecting faster biosimilar substitution.

### 5. Specialty-relative outliers reveal patterns invisible in absolute rankings

Using a NTILE(20) window function partitioned by specialty, the analysis identified Florida prescribers in the top 5% of cost-per-beneficiary within their own specialty.

The top peer-relative outliers were not all oncologists. An Internal Medicine physician at $91,980/patient and a General Surgeon at $89,907/patient topped the list. Ten Nurse Practitioners appeared in the top 30 outliers with per-patient costs of $37K-$72K - far exceeding the Florida NP specialty average and consistent with specialty-infusion practice operating under NP NPIs.

---

## Methodology

### Data
- **Source:** CMS Medicare Part D Prescribers - by Provider and Drug (2024 release, ~28 million rows, ~4 GB CSV)
- **Grain:** One row per (prescriber, drug) combination

### Pipeline
1. Python script chunked the 4 GB CSV into a MySQL prescriber_drug table with indexes on state, NPI, and drug name
2. Eight analytical SQL queries covering top prescribers, top drugs, cost-per-beneficiary, specialty mix, peer-relative outliers (window function), brand-vs-generic comparison, Florida-vs-national share, and state ranking
3. Python visualization with matplotlib produced three publication-quality PNG charts
4. Florida subset uploaded to Databricks Serverless SQL Warehouse, cost-per-beneficiary query re-executed in Spark SQL to demonstrate cross-platform portability

### Performance tuning
The initial MySQL configuration (128 MB InnoDB buffer pool) was the wrong tool for a 28M-row dataset - single queries took 10+ minutes due to constant disk I/O. Buffer pool increased to 8 GB and innodb_log_file_size raised to 512 MB. Post-tuning, full-table aggregations completed in 1-3 minutes and Florida-filtered queries in 5-30 seconds.

### SQL techniques demonstrated
- Window functions: NTILE() for specialty-relative bucketing, RANK() for national ranking, SUM() OVER () for percent-of-total
- Common Table Expressions (CTEs) for multi-step analyses
- Conditional aggregation using SUM(CASE WHEN ...) for Florida-vs-national comparison in a single pass
- Proper NULL handling with NULLIF() to prevent divide-by-zero
- Index design at table creation for query-pattern optimization

---

## Key Charts

![Top 10 Drugs by Medicare Part D Spend](charts/01_top_drugs.png)

![Florida Top 10 Prescriber Specialties by Drug Cost](charts/02_florida_specialty.png)

![Medicare Part D Cost per Beneficiary by State](charts/03_state_ranking.png)

---

## Limitations and Honest Caveats

- **Beneficiary counts are not deduplicated across drugs.** The same patient appears on every drug they take, so "cost per beneficiary" is more precisely "cost per beneficiary-drug combination."
- **Brand vs. generic classification uses a name-match heuristic.** In production, NDC-level brand flags are more precise.
- **State codes include territories and military addresses.** The CMS data dictionary indicated 2-character state codes; the actual file contains 61 distinct values. Column widened from VARCHAR(2) to VARCHAR(10) mid-load after a data quality error at row 13,000,000.
- **High prescription costs do not imply inappropriate prescribing.** The analysis identifies patterns worth investigating, not problems to assign.
- **Databricks Free Edition serverless SQL warehouses do not execute PySpark.** The notebook runs Spark SQL only.

---

## Run it

1. Download **Medicare Part D Prescribers - by Provider and Drug** (2024 release) from [data.gov](https://catalog.data.gov/dataset/medicare-part-d-prescribers-by-provider-and-drug) and save it as `data/part_d_prescribers.csv` (about 4 GB; `data/` is not committed).
2. In MySQL, run `sql/00_create_table.sql` to create the `medicare_part_d` database and the `prescriber_drug` table (22 columns, indexed on state, NPI and generic name).
3. Install packages and set your MySQL password for the terminal session (it is never stored in the code):
   ```
   pip install -r requirements.txt
   $env:MYSQL_PASSWORD = "your-password"      # Mac/Linux: export MYSQL_PASSWORD="your-password"
   ```
4. Load the data (30-50 minutes): `cd python` then `python load_data.py`
5. Run the analysis queries in `sql/` in order (01 to 09).
6. Create the charts: `python visualize.py`
7. Optional: `python export_florida.py` writes the Florida subset used in the Databricks notebook.

---

## About the Author

Certified Pharmacy Technician (CPhT) with 10+ years in pharmacy: oncology compounding, drug ordering and inventory at Florida Cancer Specialists, and earlier roles in 340B-covered hospitals and a Federally Qualified Health Center, including drug shortage forecasting at Tallahassee Memorial HealthCare. Pursuing a B.S. in Data Analytics at SNHU (4.0 GPA, President's List); Google Advanced Data Analytics certified.

Open to data analyst roles in healthcare, managed care and pharmacy benefits.

- GitHub: https://github.com/wmwilliamsjr
- LinkedIn: https://www.linkedin.com/in/wendell-williams-jr-a530573a7/
- Location: Tallahassee, FL
