use healthcare_rcm;
/* 
Request 1: Authorization denials (from the Patient Access Lead)
“Which payer has the most authorization denials, and which facility drives it?” */


-- authorization means CO-197 and CO-288.

-- Request 1a: which payer has the most authorization denials (count and dollars)

select ins.payer_id,ins.payer_name,count(*) as count_of_auth_denial,
		sum(case when d.denial_code = 'CO-197' then 1 else 0 end ) as CO_197,
		sum(case when d.denial_code = 'CO-288' then 1 else 0 end ) as CO_288,
        sum(d.denied_amount) as Denied_dollars
from payers ins
join encounters e on ins.payer_id = e.payer_id
join claims c on e.encounter_id = c.encounter_id
join denials d on c.claim_id = d.claim_id
where d.denial_code in ( 'CO-197','CO-288')
group by ins.payer_id,ins.payer_name
order by Denied_dollars desc;

-- Request 1b: which facilities drive it.

select f.facility, count(*) as count_of_auth_denial,
		sum(case when d.denial_code = 'CO-197' then 1 else 0 end ) as CO_197,
		sum(case when d.denial_code = 'CO-288' then 1 else 0 end ) as CO_288,
        sum(d.denied_amount) as Denied_dollars
from
 encounters e
join facilities f on e.hospital_id = f.hospital_id
join claims c on e.encounter_id = c.encounter_id
join denials d on c.claim_id = d.claim_id
where d.denial_code in ( 'CO-197','CO-288')
group by f.facility
order by Denied_dollars desc;

-- Answer: Humana has the most authorization denials: 163 claims, about $1.8M (22% of $8.1M).
-- UHC is second (74 claims, $1.1M). MGH is the largest facility overall ($2.2M) and for Humana ($582K).
-- Next step: review Humana authorization and notification steps at MGH.
 
/* Request 2: Appeal deadline risk (from the Denial Manager)
“Which open denials will pass their appeal deadline in the next 30 days, and what are they worth?” */

--  Request 2a: open denials with appeal deadline in the next 30 days (sum
SELECT COUNT(*) AS denials, round(sum(c.outstanding_amount),2) as total_outstanding_amount
from denials d
join claims c on d.claim_id = c.claim_id
where d.outcome= 'Open in WQ' AND d.days_to_appeal_deadline between 0 and 30;

-- Request 2b: top 10 by dollars, with payer and denial code

select ins.payer_id,ins.payer_name,d.denial_code, c.outstanding_amount, d.appeal_deadline, d.days_to_appeal_deadline as days_left
from denials d
join claims c on d.claim_id = c.claim_id
join payers ins on c.payer_id = ins.payer_id
where d.outcome = 'Open in WQ' and (d.days_to_appeal_deadline between 0 and 30)
order by c.outstanding_amount DESC 
limit 10;

-- Request 2c: already past the deadline (reported separately, assumed missed)
SELECT COUNT(*) AS denials, round(sum(c.outstanding_amount),2) as total_outstanding_amount
from denials d
join claims c on d.claim_id = c.claim_id
where d.outcome= 'Open in WQ' AND d.days_to_appeal_deadline < 0;

/* “As of the 29 Oct report date, 62 open denials worth about $810K reach their appeal deadline within 30 days, and two are due that day. 
The largest is a Medicare CO-27 claim for $66.7K with 22 days left. Separately, 380 denials worth about $5.0M have already passed the deadline.
 I’d appeal the top 10 first, starting with those due this week, and ask the payers whether late appeals are accepted for the 380.”
*/

/*
Request 3: Denial rate spike (from the Finance Director)
“Did any payer’s denial rate jump sharply in one month? What happened?”
*/
-- Request 3: payer denial rate by month, change vs previous month
WITH monthly AS (
  SELECT p.payer_id, p.payer_name,
         DATE_FORMAT(c.adjudication_date, '%Y-%m') AS claim_month,
         COUNT(*) AS decided_claims,
         SUM(CASE WHEN c.initial_denial_flag = 'Y' THEN 1 ELSE 0 END) AS denied_claims
  FROM claims c
  JOIN payers p ON p.payer_id = c.payer_id
  WHERE c.adjudication_date IS NOT NULL                         -- payer has decided
  GROUP BY p.payer_id, p.payer_name, DATE_FORMAT(c.adjudication_date, '%Y-%m')
),
rates AS (
  SELECT *,
         100.0 * denied_claims / decided_claims AS denial_rate,
         LAG(100.0 * denied_claims / decided_claims) OVER (PARTITION BY payer_name ORDER BY claim_month) AS prev_rate,
         LAG(decided_claims) OVER (PARTITION BY payer_name ORDER BY claim_month) AS prev_claims
  FROM monthly
)
SELECT payer_id, payer_name, claim_month, decided_claims, prev_claims,
       ROUND(prev_rate, 1) AS prev_rate_pct,
       ROUND(denial_rate, 1) AS denial_rate_pct,
       ROUND(denial_rate - prev_rate, 1) AS change_pts
FROM rates
WHERE decided_claims >= 30 AND prev_claims >= 30                -- both months need enough claims
ORDER BY change_pts DESC
LIMIT 5;
    
-- Answer: No payer shows a sustained spike. The largest one-month jumps were MGBHP in Sep 2026 (+18.9 points, 44 claims)
-- and Motor Vehicle in Aug 2025 (+17.7 points, 53 claims). Each rests on fewer than 60 claims, and neither held the next
-- month, so the swings look like small-sample noise. Track a 3-month rolling rate and investigate only changes that last.
