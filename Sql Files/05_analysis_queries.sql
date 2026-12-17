/* #	Query	Skill
1	Denial rate by payer and facility				-- JOIN, GROUP BY
2	Top 10 denial codes by dollars 					-- 	CTE
3	Rank payers by denial rate within each facility	--	RANK() OVER (PARTITION BY)
4	Month-over-month denial trend					-- LAG()
5	AR aging by payer								-- CASE, SUM
6	Oldest 20 open claims over $50,000				-- WHERE, ORDER BY, LIMIT
7	Days to first payment by payer					--	DATEDIFF
8	Overturn rate by code							-- CASE, NULLIF
9	Denials by RCM stage and owner					-- JOIN with denial_codes
10	Underpayments by payer							-- HAVING */

use healthcare_rcm;
 -- Q1 denial rate by payer and facility
 
 with d as (
	 select ins.payer_id, ins.payer_name,f.facility,
		count(*) as total_claim,
		sum(case when c.initial_denial_flag = 'Y' then 1 else 0 end ) as total_denied_claim
	from payers ins
    join claims c on ins.payer_id = c.payer_id
    join encounters e on c.encounter_id = e.encounter_id
    join facilities f on e.hospital_id = f.hospital_id
    where c.claim_status <> 'Pending'
    group by c.payer_id, ins.payer_name,f.facility
)
select *,
        round(100*total_denied_claim/ nullif(total_claim,0),2) as denial_rate

 from d
 WHERE total_claim >= 100  
 order by denial_rate desc;
    
-- Q2 Top 10 denial codes by dollars 			
select distinct denial_type from denials;
with top_denial_codes as (
	select d.denial_code,count(*) as denied_claims,
    sum(case when c.initial_denial_flag = 'Y' then d.denied_amount else 0 end ) as denied_dollars
    
    from denials d
    join claims c on d.claim_id = c.claim_id
    join denial_codes dc on d.denial_code = dc.denial_code
    where dc.denial_type = 'Denial' and c.claim_status <> 'Pending'
    group by d.denial_code
    )
    select * , round(100*denied_dollars/nullif(sum(denied_dollars)over(),0),2) as denied_amt_pct
    from top_denial_codes
    order by denied_amt_pct desc
    LIMIT 10;
    
    
-- Q3 Rank payers by denial rate within each facility

with p as (
	select ins.payer_id, ins.payer_name,f.facility,
		count(*) as total_claim,
        sum(case when c.initial_denial_flag ='Y' then 1 else 0 end ) as denied_claims
	from claims c
    join payers ins on c.payer_id = ins.payer_id
    join encounters e on c.encounter_id = e.encounter_id
    join facilities f on e.hospital_id = f.hospital_id
    where c.claim_status <> 'Pending'
    group by ins.payer_id, ins.payer_name,f.facility
),
d_rate as (
	select *, round(100*denied_claims/nullif(total_claim,0),2) as denial_rate
from p
)
select *,
		rank()over(partition by facility order by denial_rate desc ) as rnk
from d_rate
where total_claim >= 100 ;

-- Q4 Month-over-month denial trend	

with d as (
	select date_format(adjudication_date, '%Y - %m') as denied_month,
		count(*) as total_claims,
        sum(case when initial_denial_flag = 'Y' then 1 else 0 end ) as denied_claims
	from claims 
    where claim_status <> 'Pending'
    group by date_format(adjudication_date, '%Y - %m')
),
d_rate as (
	select *, round(100*denied_claims/nullif(total_claims,0),2) as denial_rate
    from d
)
select *,
	denial_rate - lag(denial_rate)over(order by denied_month) as MoM_denial_change
from d_rate;

-- Q5 AR aging by payer
select distinct aging_bucket from claims;

select ins.payer_id,ins.payer_name,
		sum(case when c.aging_bucket = '0-30' then c.outstanding_amount else 0 end ) as AR_0_30,
        sum(case when c.aging_bucket = '31-60' then c.outstanding_amount else 0 end ) as AR_30_60,
        sum(case when c.aging_bucket = '61-90' then c.outstanding_amount else 0 end ) as AR_61_90,
        sum(case when c.aging_bucket = '91-120' then c.outstanding_amount else 0 end ) as AR_91_120,
        sum(case when c.aging_bucket = '120+' then c.outstanding_amount else 0 end ) as AR_above_120,
        sum(c.outstanding_amount) as total_outstanding_amount
from payers ins
join claims c on ins.payer_id = c.payer_id
where c.outstanding_amount > 0
group by ins.payer_id,ins.payer_name
order by total_outstanding_amount desc ;
       
-- Oldest 20 open claims over $50,000	

select c.claim_id,ins.payer_id,ins.payer_name,
		c.outstanding_amount,c.ar_age_days
from payers ins
join claims c on ins.payer_id=c.payer_id
where c.outstanding_amount > 50000
order by c.ar_age_days desc
LIMIT 20;

-- Q7 Days to first payment by payer		

select ins.payer_id,ins.payer_name,
		round(avg(datediff(c.first_payment_date,c.submission_date)),2) as avg_days_first_payment
from payers ins
join claims c on ins.payer_id= c.payer_id
where c.first_payment_date is not null
group by ins.payer_id,ins.payer_name
order by avg_days_first_payment desc ;
    
-- Q8 Overturn rate by code
SELECT DISTINCT OUTCOME FROM DENIALS;

with ot as (
	select denial_code,
		sum(case when outcome = 'Overturned - Paid' then 1 else 0 end ) as overturned,
        sum(case when outcome in ('Overturned - Paid', 'Written Off' ) then 1 else 0 end ) as closed_denials
	from denials
    where denial_type = 'Denial'
    group by denial_code

)
select *, round(100*overturned/nullif(closed_denials,0),2) as overturn_rate
from ot
order by overturn_rate desc;

-- Q9 Denials by RCM stage and owner

WITH D as (
	select dc.rcm_stage,dc.root_cause_owner,dc.preventable_flag, count(*) as denials,
		sum(d.denied_amount) as denied_dollars
	from denials d
    join denial_codes dc on d.denial_code = dc.denial_code
    where d.denial_type = 'Denial'
    group by dc.rcm_stage,dc.root_cause_owner,dc.preventable_flag
)
select *, round(100.0*denied_dollars/nullif(sum(denied_dollars)over(),0),2) as dollars_pct
from d
order by dollars_pct desc;

-- Q10 Underpayments by payer

select ins.payer_id,ins.payer_name,
	count(*) as underpaid_claims,
	sum(c.underpayment_amount) as underpaid_amount
from payers ins
join claims c on ins.payer_id = c.payer_id
where c.underpayment_amount >0
group by ins.payer_id,ins.payer_name
having sum(c.underpayment_amount) > 100000
order by underpaid_amount desc;
	
