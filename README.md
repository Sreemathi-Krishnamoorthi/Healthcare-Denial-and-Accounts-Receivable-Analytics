# Healthcare Denial and Accounts Receivable Analytics
**MySQL (SQL) | Power BI (DAX)**

## Project Overview

This project analyzes claims from a fictional US healthcare system with 7 facilities and 17 payers.

The goal was to understand why claims are denied, how much revenue is at risk, why accounts receivable (AR) balances stay unpaid, and where the organization can improve its revenue cycle process.

I used MySQL to analyze claims, denials, payments and AR aging, and built a 5-page Power BI dashboard on top of the results.

**All data is synthetic. No real patient information was used.**

### Business questions
1. How big is the denial problem, and which payers and facilities drive it?
2. Which denial codes cost the most, and which team owns the fix?
3. How much of the denied money is preventable?
4. How much open AR is old, and which denials are about to miss their appeal deadline?
5. Which appeals are most likely to succeed, and where are payers paying below contract rates?

A PDF export of the full dashboard is available in the [`Power BI/`](Power BI/) folder, so you can view it without opening Power BI.

## Executive Summary

About **12.6%** of claims are denied the first time the payer reviews them. Those denials carry **$81.5M** in allowed value. Of that, **$39.5M** has been written off, **$26.0M** was recovered on appeal, and **$16.1M** is still open.

* About **61%** of denied dollars come from causes the hospital can prevent, mostly eligibility, other-insurance checks, authorization, coding, and billing.
* Ten denial codes account for **67%** of denied dollars.
* **$35.3M** is open with payers, and **58%** of it is older than 90 days.
* **380** open denials (**$5.0M**) have passed their appeal deadline, and **62** more (**$810K**) are due within 30 days.
* Allowed amounts were **$5.6M** below the expected contract rate.

**Key recommendations:** work the near-deadline denials now, add front-end checks for eligibility, other insurance and authorization, prioritize appeals by success rate and dollars, and review underpayments.

> *Note: the estimates in this README are scenarios based on stated assumptions, not forecasts.*

## Tools and Skills

| Tool | Usage |
|---|---|
| MySQL | Created the database, loaded 9 tables, wrote 10 analysis queries and 3 ad hoc requests using joins, CTEs, window functions and views |
| Power BI | Built a 5-page dashboard with 20+ DAX measures and drill-through |
| Documentation | Business requirements document (BRD), KPI dictionary, data dictionary, user stories |

## Dataset

The data covers admissions from January 2024 to September 2026, as of a report date of 29 October 2026.

The dataset was generated with scripts built to my specification (payers, denial codes, facilities, payer-specific denial patterns and work queue behavior). The scripts were written with AI assistance. The analysis, SQL, dashboard and recommendations are my own work.

| Table | Rows | Description |
|---|---:|---|
| encounters | 50,000 | Patient visits, diagnosis, department, provider and payer |
| claims | 50,000 | Billed, allowed, paid and outstanding amounts |
| denials | 9,193 | 6,140 denials and 3,053 adjustments |
| payments | 75,683 | Payer and patient payments |
| payers | 17 | Payer information |
| facilities | 7 | Facility information |
| providers | 168 | Provider information |
| denial_codes | 34 | Denial codes, descriptions, ownership and preventability |
| dim_date | 1,127 | Date table |

The data was checked for row counts, matching keys, date order, payment totals, and consistency across diagnosis and procedure fields. See `sql/data_quality/` and `docs/code_validation_report.md`.

## How to Reproduce

1. Run `sql/schema/01_create_tables.sql` to create the empty tables.
2. Unzip `data/healthcare_rcm_dataset_v2.zip`. In `sql/schema/02_load_data.sql`, replace `C:/RCM/` with the folder that holds the CSV files, then run it. (MySQL `local_infile` must be enabled.)
3. Run `sql/03_code_validation_checks.sql`. Every check should return 0, and the row counts should match the table above.
4. Run `sql/04_kpi_views.sql` to create the KPI views.
5. Run the queries in `sql/05_analysis_queries.sql/` and `sql/adhoc/`.
6. Open the Power BI file in `powerbi/` and point it to your MySQL database.

## Dashboard Overview

| Page | Description |
|---|---|
| Executive Overview | Key KPIs, monthly denial trend, payer and facility performance |
| Denial Analysis | Top denial codes, responsible teams, appeal success, work queue backlog |
| AR and Appeal Risk | AR aging, appeal deadlines, underpayments, payment time |
| Definitions and Notes | KPI definitions, data rules and limitations |
| Claim Detail | Claim-level details using drill-through |

## Business Recommendations

1. Work the 62 denials approaching their appeal deadlines first.
2. Improve eligibility, other-insurance and authorization checks.
3. Focus appeals on denial codes with higher success rates.
4. Review the 380 denials that passed their appeal deadlines and ask payers about late appeals.
5. Prioritize accounts outstanding for more than 120 days.
6. Verify liability and no-fault coverage during patient registration.
7. Review payer payments against expected contract rates.
8. Monitor denial rates with a 3-month rolling trend.

## Estimated Business Impact

| Scenario | Assumption | Result |
| :--- | :--- | :---: |
| **Prevent denials** | Preventable denied value of **$49.4M** falls by 5%, 10% or 20% | **$2.5M, $4.9M or $9.9M** avoided |
| **Recover open denials** | Overall overturn rate of **38.7%** applies to **$16.1M** open | About **$6.2M** |
| **Protect near-deadline denials** | **38.7%** of **$810K** recovered | About **$0.31M** |
| **Review underpayments** | All underpaid claims are valid disputes | Up to **$5.6M** *(upper bound)* |

These are estimates based on assumptions, not actual or guaranteed recoveries. The scenarios overlap and should not be added together. Dollar values use the allowed amount, not cash collected.


## Project Limitations

- The dataset is synthetic and does not represent actual healthcare operations.
- Payer-specific denial patterns were defined during data generation, so they are not discoveries.
- Timely filing limits and appeal deadlines are assumed, not actual payer contract terms.
- The dataset does not include post-payment denials, recoupments, or corrected claim resubmissions.
- Procedure, DRG and HCPCS codes are simplified and were not checked against official code sets.
- Each claim has at most one denial or adjustment record.
- The data is a snapshot as of 29 October 2026, not a live system.
- Estimated financial impacts are scenarios, not forecasts.

## About Me

**Sreemathi Krishnamoorthi**

- LinkedIn: [linkedin.com/in/sreemathi-krishnamoorthi](https://www.linkedin.com/in/sreemathi-krishnamoorthi)
- Email: ksreemathi5@gmail.com
