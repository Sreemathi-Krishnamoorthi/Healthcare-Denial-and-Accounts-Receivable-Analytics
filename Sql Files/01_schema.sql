-- Healthcare RCM project v2 (synthetic data) - MySQL 8 schema
CREATE DATABASE IF NOT EXISTS healthcare_rcm;
USE healthcare_rcm;

-- Date dimension (for star schema and time analysis)
CREATE TABLE dim_date (
  date_key     INT PRIMARY KEY,          -- yyyymmdd
  full_date    DATE,
  year         INT,
  quarter      CHAR(2),
  month_num    INT,
  month_name   VARCHAR(10),
  yr_month   CHAR(7),
  week_of_year INT,
  day_of_week  VARCHAR(10),
  is_weekend   CHAR(1)
);

-- Hospitals
CREATE TABLE facilities (
  hospital_id   VARCHAR(10) PRIMARY KEY,
  facility      VARCHAR(10),
  facility_name VARCHAR(100),
  city          VARCHAR(50),
  state         CHAR(2),
  facility_type VARCHAR(50)
);

-- Insurance companies
CREATE TABLE payers (
  payer_id            VARCHAR(10) PRIMARY KEY,
  payer_name          VARCHAR(50),
  insurance_type      VARCHAR(30),
  payer_type          VARCHAR(20),
  timely_filing_days  INT,               -- assumption, not a real contract term
  appeal_window_days  INT                -- assumption, not a real contract term
);

-- Doctors (synthetic IDs only)
CREATE TABLE providers (
  provider_id   VARCHAR(10) PRIMARY KEY,
  hospital_id   VARCHAR(10),
  facility      VARCHAR(10),
  specialty     VARCHAR(40),
  provider_type VARCHAR(30),
  FOREIGN KEY (hospital_id) REFERENCES facilities(hospital_id)
);

-- Denial and adjustment code lookup
CREATE TABLE denial_codes (
  denial_code      VARCHAR(10) PRIMARY KEY,
  group_code       CHAR(2),
  carc_code        INT,
  description      VARCHAR(200),
  category         VARCHAR(60),
  default_wq_name  VARCHAR(40),
  denial_type      VARCHAR(15),          -- Denial or Adjustment
  rcm_stage        VARCHAR(15),          -- Front-End / Mid-Cycle / Back-End
  root_cause_owner VARCHAR(50),
  preventable_flag VARCHAR(10),          -- Yes / Partially / No / N/A
  appealable_flag  VARCHAR(5)
);

-- One row per patient visit
CREATE TABLE encounters (
  encounter_id           VARCHAR(12) PRIMARY KEY,
  patient_id             VARCHAR(12),
  gender                 CHAR(1),
  age                    INT,
  hospital_id            VARCHAR(10),
  facility               VARCHAR(10),
  department             VARCHAR(40),
  provider_id            VARCHAR(10),
  admission_type         VARCHAR(15),
  claim_type             VARCHAR(12),    -- Inpatient / Outpatient
  admission_date         DATE,
  discharge_date         DATE,
  length_of_stay         INT,
  prior_inpatient_visits INT,
  readmit_30d_flag       CHAR(1),
  diagnosis_code         VARCHAR(10),
  diagnosis_desc         VARCHAR(150),
  drg_code               INT NULL,       -- blank for outpatient
  drg_desc               VARCHAR(120),
  primary_cpt_code       VARCHAR(10),
  cpt_desc               VARCHAR(120),
  hcpcs_code             VARCHAR(10) NULL,   -- Level II drug/supply code, blank if none
  hcpcs_desc             VARCHAR(120),
  insurance_type         VARCHAR(30),
  payer_id               VARCHAR(10),
  FOREIGN KEY (hospital_id) REFERENCES facilities(hospital_id),
  FOREIGN KEY (provider_id) REFERENCES providers(provider_id),
  FOREIGN KEY (payer_id)    REFERENCES payers(payer_id)
);

-- One row per claim
CREATE TABLE claims (
  claim_id                VARCHAR(12) PRIMARY KEY,
  encounter_id            VARCHAR(12),
  payer_id                VARCHAR(10),
  claim_type              VARCHAR(12),
  billed_amount           DECIMAL(12,2),
  allowed_amount          DECIMAL(12,2),
  expected_reimbursement  DECIMAL(12,2), -- contract rate
  underpayment_amount     DECIMAL(12,2), -- expected minus allowed
  paid_amount             DECIMAL(12,2),
  patient_responsibility  DECIMAL(12,2),
  patient_collected_amount DECIMAL(12,2),
  patient_balance         DECIMAL(12,2),
  write_off_amount        DECIMAL(12,2),
  outstanding_amount      DECIMAL(12,2), -- payer balance still open
  claim_status            VARCHAR(20),
  initial_denial_flag     CHAR(1),       -- Y = denied at first pass
  submission_date         DATE,
  days_to_submit          INT,
  timely_filing_deadline  DATE,
  timely_filing_flag      VARCHAR(15),
  adjudication_date       DATE,
  first_payment_date      DATE,
  last_payment_date       DATE,
  payment_count           INT,
  ar_age_days             INT,
  aging_bucket            VARCHAR(10),
  FOREIGN KEY (encounter_id) REFERENCES encounters(encounter_id),
  FOREIGN KEY (payer_id)     REFERENCES payers(payer_id)
);

-- One row per denial or adjustment
CREATE TABLE denials (
  denial_id               VARCHAR(12) PRIMARY KEY,
  claim_id                VARCHAR(12),
  denial_code             VARCHAR(10),
  denial_type             VARCHAR(15),
  denial_date             DATE,
  denied_amount           DECIMAL(12,2),
  wq_name                 VARCHAR(40),
  wq_days                 INT,           -- days in work queue
  outcome                 VARCHAR(30),
  resolution_date         DATE,
  appeal_deadline         DATE,
  appeal_deadline_status  VARCHAR(30),
  days_to_appeal_deadline INT,
  FOREIGN KEY (claim_id)    REFERENCES claims(claim_id),
  FOREIGN KEY (denial_code) REFERENCES denial_codes(denial_code)
);

-- One row per payment (split payments = 2 rows)
CREATE TABLE payments (
  payment_id     VARCHAR(12) PRIMARY KEY,
  claim_id       VARCHAR(12),
  payment_source VARCHAR(10),            -- Payer or Patient
  payer_id       VARCHAR(10) NULL,
  payment_type   VARCHAR(20),            -- EFT / Check / Virtual Card / Card / Portal
  payment_date   DATE,
  payment_amount DECIMAL(12,2),
  trace_number   VARCHAR(15),
  FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);

-- Load order: dim_date, facilities, payers, providers, denial_codes, encounters, claims, denials, payments
-- Example:
-- LOAD DATA LOCAL INFILE 'dim_date.csv' INTO TABLE dim_date
--   FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' IGNORE 1 LINES;
-- Blank CSV cells load as '' in some MySQL setups; use NULLIF(@var,'') in the load statement for date/int columns.