-- KPI views for the Healthcare RCM project (MySQL 8). Run after loading all tables.
USE healthcare_rcm;

-- Report date used for all aging math
CREATE OR REPLACE VIEW vw_params AS SELECT DATE '2026-10-29' AS report_date;

-- 1. Denial rate by payer (true denials only)
CREATE OR REPLACE VIEW vw_denial_rate_by_payer AS
SELECT p.payer_name,
       COUNT(*)                                              AS total_claims,
       SUM(CASE WHEN c.initial_denial_flag = 'Y' THEN 1 ELSE 0 END) AS denied_claims,
       ROUND(100 * AVG(CASE WHEN c.initial_denial_flag = 'Y' THEN 1.0 ELSE 0 END), 2) AS denial_rate_pct,   -- % denied at first pass
       ROUND(SUM(CASE WHEN c.initial_denial_flag = 'Y' THEN c.allowed_amount ELSE 0 END), 0) AS denied_dollars
FROM claims c
JOIN payers p ON p.payer_id = c.payer_id
WHERE c.claim_status <> 'Pending'                            -- skip claims with no payer decision yet
GROUP BY p.payer_name;

SELECT * from vw_denial_rate_by_payer;

-- 2. AR aging buckets
CREATE OR REPLACE VIEW vw_ar_aging AS
SELECT aging_bucket,
       COUNT(*)                                              AS open_claims,
       ROUND(SUM(outstanding_amount), 0)                     AS outstanding_dollars,
       ROUND(100 * SUM(outstanding_amount) / SUM(SUM(outstanding_amount)) OVER (), 1) AS pct_of_ar
FROM claims
WHERE outstanding_amount > 0
GROUP BY aging_bucket;
SELECT * from vw_ar_aging;


-- 3. Days in AR = open AR / average daily billing of last 90 days
CREATE OR REPLACE VIEW vw_days_in_ar AS
SELECT ROUND(SUM(c.outstanding_amount) /
       (SUM(CASE WHEN c.submission_date >= pr.report_date - INTERVAL 90 DAY THEN c.allowed_amount ELSE 0 END) / 90), 1) AS days_in_ar
FROM claims c
CROSS JOIN vw_params pr;

-- 4. Net collection rate by payer = cash collected / what we were allowed to collect
CREATE OR REPLACE VIEW vw_net_collection_rate AS
SELECT p.payer_name,
       ROUND(100 * SUM(c.paid_amount + c.patient_collected_amount) / SUM(c.allowed_amount), 1) AS net_collection_rate_pct
FROM claims c
JOIN payers p ON p.payer_id = c.payer_id
WHERE c.claim_status <> 'Pending'
GROUP BY p.payer_name;

-- 5. Monthly first-pass rate and clean claim rate, with month-over-month change (LAG)
ALTER TABLE dim_date RENAME COLUMN `year_month` TO yr_month;
DESCRIBE dim_date;
CREATE OR REPLACE VIEW vw_monthly_first_pass AS
WITH monthly AS (                                            -- one row per month
  SELECT d.yr_month,
         COUNT(*)                                            AS claims,
         100 * AVG(CASE WHEN c.initial_denial_flag = 'N' THEN 1.0 ELSE 0 END) AS first_pass_rate_pct,
         100 * AVG(CASE WHEN c.claim_status = 'Paid' AND c.initial_denial_flag = 'N' THEN 1.0 ELSE 0 END) AS clean_paid_rate_pct
  FROM claims c
  JOIN dim_date d ON d.full_date = c.submission_date
  WHERE c.claim_status <> 'Pending'
  GROUP BY d.yr_month
)
SELECT yr_month, claims,
       ROUND(first_pass_rate_pct, 1) AS first_pass_rate_pct,
       ROUND(clean_paid_rate_pct, 1) AS clean_paid_rate_pct,
       ROUND(first_pass_rate_pct - LAG(first_pass_rate_pct) OVER (ORDER BY yr_month), 1) AS mom_change_pts
FROM monthly;
select * from vw_monthly_first_pass;

-- 6. Pareto of denial codes (which codes make 80% of the dollars)
CREATE OR REPLACE VIEW vw_denial_pareto AS
WITH by_code AS (
  SELECT d.denial_code, dc.description, dc.root_cause_owner,
         COUNT(*)           AS denials,
         SUM(d.denied_amount) AS denied_dollars
  FROM denials d
  JOIN denial_codes dc ON dc.denial_code = d.denial_code
  WHERE d.denial_type = 'Denial'
  GROUP BY d.denial_code, dc.description, dc.root_cause_owner
)
SELECT denial_code, description, root_cause_owner, denials,
       ROUND(denied_dollars, 0) AS denied_dollars,
       ROUND(100 * SUM(denied_dollars) OVER (ORDER BY denied_dollars DESC)
                 / SUM(denied_dollars) OVER (), 1) AS cumulative_pct   -- running share of total $
FROM by_code;
select * from vw_denial_pareto;

-- 7. Appeal overturn rate by denial code (closed denials only)
CREATE OR REPLACE VIEW vw_overturn_rate_by_code AS
SELECT denial_code,
       SUM(CASE WHEN outcome IN ('Overturned - Paid', 'Written Off') THEN 1 ELSE 0 END) AS closed_denials,
       SUM(CASE WHEN outcome = 'Overturned - Paid' THEN 1 ELSE 0 END) AS overturned,
       ROUND(100.0 * SUM(CASE WHEN outcome = 'Overturned - Paid' THEN 1 ELSE 0 END) /
             NULLIF(SUM(CASE WHEN outcome IN ('Overturned - Paid', 'Written Off') THEN 1 ELSE 0 END), 0), 1) AS overturn_rate_pct
FROM denials
WHERE denial_type = 'Denial'
GROUP BY denial_code;

-- 8. Work queue backlog (open items only)
CREATE OR REPLACE VIEW vw_wq_backlog AS
SELECT wq_name,
       COUNT(*)                 AS open_items,
       ROUND(AVG(wq_days), 0)   AS avg_wq_days,
       MAX(wq_days)             AS max_wq_days,
       ROUND(SUM(denied_amount), 0) AS open_dollars
FROM denials
WHERE outcome IN ('Open in WQ', 'Appeal In Progress', 'Underpayment Open')
GROUP BY wq_name;

-- 9. Underpayments: contract rate vs what payer allowed
CREATE OR REPLACE VIEW vw_underpayments AS
SELECT p.payer_name,
       COUNT(*)                              AS short_paid_claims,
       ROUND(SUM(c.underpayment_amount), 0)  AS underpaid_dollars
FROM claims c
JOIN payers p ON p.payer_id = c.payer_id
WHERE c.underpayment_amount > 0
GROUP BY p.payer_name;

-- 10. Denials that missed the appeal deadline (lost revenue)
CREATE OR REPLACE VIEW vw_missed_appeal_deadlines AS
SELECT p.payer_name, d.denial_code, COUNT(*) AS missed_denials,
       ROUND(SUM(c.outstanding_amount), 0) AS dollars_at_risk
FROM denials d
JOIN claims c ON c.claim_id = d.claim_id
JOIN payers p ON p.payer_id = c.payer_id
WHERE d.appeal_deadline_status = 'Missed - Deadline Passed'
GROUP BY p.payer_name, d.denial_code;

-- 11. Denials by RCM stage and owner (who can fix it?)
CREATE OR REPLACE VIEW vw_denials_by_owner AS
SELECT dc.rcm_stage, dc.root_cause_owner, dc.preventable_flag,
       COUNT(*)                        AS denials,
       ROUND(SUM(d.denied_amount), 0)  AS denied_dollars
FROM denials d
JOIN denial_codes dc ON dc.denial_code = d.denial_code
WHERE d.denial_type = 'Denial'
GROUP BY dc.rcm_stage, dc.root_cause_owner, dc.preventable_flag;

-- 12. Average days from submission to first payer payment, by payer
CREATE OR REPLACE VIEW vw_days_to_pay AS
SELECT p.payer_name,
       ROUND(AVG(DATEDIFF(c.first_payment_date, c.submission_date)), 1) AS avg_days_to_first_payment
FROM claims c
JOIN payers p ON p.payer_id = c.payer_id
WHERE c.first_payment_date IS NOT NULL
GROUP BY p.payer_name;
