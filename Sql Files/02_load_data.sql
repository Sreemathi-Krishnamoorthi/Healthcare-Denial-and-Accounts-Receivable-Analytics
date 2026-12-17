-- Load all CSVs into MySQL with LOAD DATA (maps columns BY NAME, no wizard needed).
-- BEFORE YOU RUN:
-- 1. Run 00_schema_v2.sql first (creates the empty tables).
-- 2. Replace C:/RCM/ below with the folder that holds your CSV files (use forward slashes /).
-- 3. Allow local files: run  SET GLOBAL local_infile = 1;  then in Workbench edit the connection >
--    Advanced > Others, add  OPT_LOCAL_INFILE=1  and reconnect.
-- Blank cells become NULL (NULLIF) so dates and numbers do not fail.

USE healthcare_rcm;
SET GLOBAL local_infile = 1;

-- dim_date
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/dim_date.csv'
INTO TABLE dim_date
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @date_key,
  @full_date,
  @year,
  @quarter,
  @month_num,
  @month_name,
  @yr_month,
  @week_of_year,
  @day_of_week,
  @is_weekend
)
SET
  date_key = NULLIF(TRIM(@date_key), ''),
  full_date = NULLIF(TRIM(@full_date), ''),
  year = NULLIF(TRIM(@year), ''),
  quarter = NULLIF(TRIM(@quarter), ''),
  month_num = NULLIF(TRIM(@month_num), ''),
  month_name = NULLIF(TRIM(@month_name), ''),
  yr_month = NULLIF(TRIM(@yr_month), ''),
  week_of_year = NULLIF(TRIM(@week_of_year), ''),
  day_of_week = NULLIF(TRIM(@day_of_week), ''),
  is_weekend = NULLIF(TRIM(@is_weekend), '');


-- facilities
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/facilities.csv'
INTO TABLE facilities
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @hospital_id,
  @facility,
  @facility_name,
  @city,
  @state,
  @facility_type
)
SET
  hospital_id = NULLIF(TRIM(@hospital_id), ''),
  facility = NULLIF(TRIM(@facility), ''),
  facility_name = NULLIF(TRIM(@facility_name), ''),
  city = NULLIF(TRIM(@city), ''),
  state = NULLIF(TRIM(@state), ''),
  facility_type = NULLIF(TRIM(@facility_type), '');

-- payers
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/payers.csv'
INTO TABLE payers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @payer_id,
  @payer_name,
  @insurance_type,
  @payer_type,
  @timely_filing_days,
  @appeal_window_days
)
SET
  payer_id = NULLIF(TRIM(@payer_id), ''),
  payer_name = NULLIF(TRIM(@payer_name), ''),
  insurance_type = NULLIF(TRIM(@insurance_type), ''),
  payer_type = NULLIF(TRIM(@payer_type), ''),
  timely_filing_days = NULLIF(TRIM(@timely_filing_days), ''),
  appeal_window_days = NULLIF(TRIM(@appeal_window_days), '');

-- providers
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/providers.csv'
INTO TABLE providers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @provider_id,
  @hospital_id,
  @facility,
  @specialty,
  @provider_type
)
SET
  provider_id = NULLIF(TRIM(@provider_id), ''),
  hospital_id = NULLIF(TRIM(@hospital_id), ''),
  facility = NULLIF(TRIM(@facility), ''),
  specialty = NULLIF(TRIM(@specialty), ''),
  provider_type = NULLIF(TRIM(@provider_type), '');

-- denial_codes
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/denial_codes.csv'
INTO TABLE denial_codes
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @denial_code,
  @group_code,
  @carc_code,
  @description,
  @category,
  @default_wq_name,
  @denial_type,
  @rcm_stage,
  @root_cause_owner,
  @preventable_flag,
  @appealable_flag
)
SET
  denial_code = NULLIF(TRIM(@denial_code), ''),
  group_code = NULLIF(TRIM(@group_code), ''),
  carc_code = NULLIF(TRIM(@carc_code), ''),
  description = NULLIF(TRIM(@description), ''),
  category = NULLIF(TRIM(@category), ''),
  default_wq_name = NULLIF(TRIM(@default_wq_name), ''),
  denial_type = NULLIF(TRIM(@denial_type), ''),
  rcm_stage = NULLIF(TRIM(@rcm_stage), ''),
  root_cause_owner = NULLIF(TRIM(@root_cause_owner), ''),
  preventable_flag = NULLIF(TRIM(@preventable_flag), ''),
  appealable_flag = NULLIF(TRIM(@appealable_flag), '');

-- encounters
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/encounters.csv'
INTO TABLE encounters
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @encounter_id,
  @patient_id,
  @gender,
  @age,
  @hospital_id,
  @facility,
  @department,
  @provider_id,
  @admission_type,
  @claim_type,
  @admission_date,
  @discharge_date,
  @length_of_stay,
  @prior_inpatient_visits,
  @readmit_30d_flag,
  @diagnosis_code,
  @diagnosis_desc,
  @drg_code,
  @drg_desc,
  @primary_cpt_code,
  @cpt_desc,
  @hcpcs_code,
  @hcpcs_desc,
  @insurance_type,
  @payer_id
)
SET
  encounter_id = NULLIF(TRIM(@encounter_id), ''),
  patient_id = NULLIF(TRIM(@patient_id), ''),
  gender = NULLIF(TRIM(@gender), ''),
  age = NULLIF(TRIM(@age), ''),
  hospital_id = NULLIF(TRIM(@hospital_id), ''),
  facility = NULLIF(TRIM(@facility), ''),
  department = NULLIF(TRIM(@department), ''),
  provider_id = NULLIF(TRIM(@provider_id), ''),
  admission_type = NULLIF(TRIM(@admission_type), ''),
  claim_type = NULLIF(TRIM(@claim_type), ''),
  admission_date = NULLIF(TRIM(@admission_date), ''),
  discharge_date = NULLIF(TRIM(@discharge_date), ''),
  length_of_stay = NULLIF(TRIM(@length_of_stay), ''),
  prior_inpatient_visits = NULLIF(TRIM(@prior_inpatient_visits), ''),
  readmit_30d_flag = NULLIF(TRIM(@readmit_30d_flag), ''),
  diagnosis_code = NULLIF(TRIM(@diagnosis_code), ''),
  diagnosis_desc = NULLIF(TRIM(@diagnosis_desc), ''),
  drg_code = NULLIF(TRIM(@drg_code), ''),
  drg_desc = NULLIF(TRIM(@drg_desc), ''),
  primary_cpt_code = NULLIF(TRIM(@primary_cpt_code), ''),
  cpt_desc = NULLIF(TRIM(@cpt_desc), ''),
  hcpcs_code = NULLIF(TRIM(@hcpcs_code), ''),
  hcpcs_desc = NULLIF(TRIM(@hcpcs_desc), ''),
  insurance_type = NULLIF(TRIM(@insurance_type), ''),
  payer_id = NULLIF(TRIM(@payer_id), '');

-- claims
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/claims.csv'
INTO TABLE claims
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @claim_id,
  @encounter_id,
  @payer_id,
  @claim_type,
  @billed_amount,
  @allowed_amount,
  @expected_reimbursement,
  @underpayment_amount,
  @paid_amount,
  @patient_responsibility,
  @patient_collected_amount,
  @patient_balance,
  @write_off_amount,
  @outstanding_amount,
  @claim_status,
  @initial_denial_flag,
  @submission_date,
  @days_to_submit,
  @timely_filing_deadline,
  @timely_filing_flag,
  @adjudication_date,
  @first_payment_date,
  @last_payment_date,
  @payment_count,
  @ar_age_days,
  @aging_bucket
)
SET
  claim_id = NULLIF(TRIM(@claim_id), ''),
  encounter_id = NULLIF(TRIM(@encounter_id), ''),
  payer_id = NULLIF(TRIM(@payer_id), ''),
  claim_type = NULLIF(TRIM(@claim_type), ''),
  billed_amount = NULLIF(TRIM(@billed_amount), ''),
  allowed_amount = NULLIF(TRIM(@allowed_amount), ''),
  expected_reimbursement = NULLIF(TRIM(@expected_reimbursement), ''),
  underpayment_amount = NULLIF(TRIM(@underpayment_amount), ''),
  paid_amount = NULLIF(TRIM(@paid_amount), ''),
  patient_responsibility = NULLIF(TRIM(@patient_responsibility), ''),
  patient_collected_amount = NULLIF(TRIM(@patient_collected_amount), ''),
  patient_balance = NULLIF(TRIM(@patient_balance), ''),
  write_off_amount = NULLIF(TRIM(@write_off_amount), ''),
  outstanding_amount = NULLIF(TRIM(@outstanding_amount), ''),
  claim_status = NULLIF(TRIM(@claim_status), ''),
  initial_denial_flag = NULLIF(TRIM(@initial_denial_flag), ''),
  submission_date = NULLIF(TRIM(@submission_date), ''),
  days_to_submit = NULLIF(TRIM(@days_to_submit), ''),
  timely_filing_deadline = NULLIF(TRIM(@timely_filing_deadline), ''),
  timely_filing_flag = NULLIF(TRIM(@timely_filing_flag), ''),
  adjudication_date = NULLIF(TRIM(@adjudication_date), ''),
  first_payment_date = NULLIF(TRIM(@first_payment_date), ''),
  last_payment_date = NULLIF(TRIM(@last_payment_date), ''),
  payment_count = NULLIF(TRIM(@payment_count), ''),
  ar_age_days = NULLIF(TRIM(@ar_age_days), ''),
  aging_bucket = NULLIF(TRIM(@aging_bucket), '');

-- denials
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/denials.csv'
INTO TABLE denials
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @denial_id,
  @claim_id,
  @denial_code,
  @denial_type,
  @denial_date,
  @denied_amount,
  @wq_name,
  @wq_days,
  @outcome,
  @resolution_date,
  @appeal_deadline,
  @appeal_deadline_status,
  @days_to_appeal_deadline
)
SET
  denial_id = NULLIF(TRIM(@denial_id), ''),
  claim_id = NULLIF(TRIM(@claim_id), ''),
  denial_code = NULLIF(TRIM(@denial_code), ''),
  denial_type = NULLIF(TRIM(@denial_type), ''),
  denial_date = NULLIF(TRIM(@denial_date), ''),
  denied_amount = NULLIF(TRIM(@denied_amount), ''),
  wq_name = NULLIF(TRIM(@wq_name), ''),
  wq_days = NULLIF(TRIM(@wq_days), ''),
  outcome = NULLIF(TRIM(@outcome), ''),
  resolution_date = NULLIF(TRIM(@resolution_date), ''),
  appeal_deadline = NULLIF(TRIM(@appeal_deadline), ''),
  appeal_deadline_status = NULLIF(TRIM(@appeal_deadline_status), ''),
  days_to_appeal_deadline = NULLIF(TRIM(@days_to_appeal_deadline), '');

-- payments
LOAD DATA LOCAL INFILE 'C:/Users/Sree/GUVI BA course/power bi/healthcare_rcm_dataset_v2/payments.csv'
INTO TABLE payments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  @payment_id,
  @claim_id,
  @payment_source,
  @payer_id,
  @payment_type,
  @payment_date,
  @payment_amount,
  @trace_number
)
SET
  payment_id = NULLIF(TRIM(@payment_id), ''),
  claim_id = NULLIF(TRIM(@claim_id), ''),
  payment_source = NULLIF(TRIM(@payment_source), ''),
  payer_id = NULLIF(TRIM(@payer_id), ''),
  payment_type = NULLIF(TRIM(@payment_type), ''),
  payment_date = NULLIF(TRIM(@payment_date), ''),
  payment_amount = NULLIF(TRIM(@payment_amount), ''),
  trace_number = NULLIF(TRIM(@trace_number), '');

-- Check row counts (expected: dim_date 1127, facilities 7, payers 17, providers 168, denial_codes 34,
-- encounters 50000, claims 50000, denials 9193, payments 75683)
SELECT 'dim_date' AS tbl, COUNT(*) AS rows_loaded FROM dim_date
UNION ALL SELECT 'facilities', COUNT(*) FROM facilities
UNION ALL SELECT 'payers', COUNT(*) FROM payers
UNION ALL SELECT 'providers', COUNT(*) FROM providers
UNION ALL SELECT 'denial_codes', COUNT(*) FROM denial_codes
UNION ALL SELECT 'encounters', COUNT(*) FROM encounters
UNION ALL SELECT 'claims', COUNT(*) FROM claims
UNION ALL SELECT 'denials', COUNT(*) FROM denials
UNION ALL SELECT 'payments', COUNT(*) FROM payments;

USE healthcare_rcm;

-- Row counts (expected: 1127, 7, 17, 168, 34, 50000, 50000, 9193, 75683)
SELECT 'encounters' AS tbl, COUNT(*) AS n FROM encounters
UNION ALL SELECT 'claims', COUNT(*) FROM claims
UNION ALL SELECT 'denials', COUNT(*) FROM denials
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'providers', COUNT(*) FROM providers;

-- Orphan check: claims without an encounter (expect 0)
SELECT COUNT(*) AS orphan_claims
FROM claims c
LEFT JOIN encounters e ON e.encounter_id = c.encounter_id
WHERE e.encounter_id IS NULL;

-- Date check: bad dates load as 0000-00-00 or NULL (expect 0)
SELECT COUNT(*) AS bad_dates FROM claims
WHERE submission_date IS NULL OR submission_date < '2024-01-01';

-- Blanks should be NULL, not empty text (expect 3201 outpatient rows with no DRG)
SELECT COUNT(*) AS no_drg FROM encounters WHERE drg_code IS NULL;