-- Code consistency checks (dx, DRG, CPT, HCPCS, age, sex, facility). Every check should return 0 rows / 0 violations.
USE healthcare_rcm;

-- 1. One diagnosis should map to one CPT and one DRG (this dataset's rule)
SELECT diagnosis_code, COUNT(DISTINCT primary_cpt_code) AS cpt_count, COUNT(DISTINCT drg_code) AS drg_count
FROM encounters
GROUP BY diagnosis_code
HAVING COUNT(DISTINCT primary_cpt_code) > 1 OR COUNT(DISTINCT drg_code) > 1;

-- 2. Delivery codes must be female, age 18-45
SELECT COUNT(*) AS violations FROM encounters
WHERE diagnosis_code IN ('O80', 'O82') AND (gender <> 'F' OR age NOT BETWEEN 18 AND 45);

-- 3. Newborn diagnosis = age 0, and age 0 = newborn diagnosis
SELECT COUNT(*) AS violations FROM encounters
WHERE (diagnosis_code IN ('Z38.00', 'Z38.01') AND age <> 0)
   OR (age = 0 AND diagnosis_code NOT IN ('Z38.00', 'Z38.01'));

-- 4. Child-only diagnoses
SELECT COUNT(*) AS violations FROM encounters
WHERE (diagnosis_code = 'J21.9' AND age > 5) OR (diagnosis_code = 'H66.90' AND age > 17);

-- 5. Inpatient claims need a DRG; outpatient claims must not have one
SELECT COUNT(*) AS violations FROM encounters
WHERE (claim_type = 'Inpatient' AND drg_code IS NULL) OR (claim_type = 'Outpatient' AND drg_code IS NOT NULL);

-- 6. Outpatient = same-day (LOS 0); inpatient stays at least 1 day
SELECT COUNT(*) AS violations FROM encounters
WHERE (claim_type = 'Outpatient' AND length_of_stay <> 0) OR (claim_type = 'Inpatient' AND length_of_stay < 1);

-- 7. Service line must match facility type
SELECT department, facility, COUNT(*) AS encounters_found
FROM encounters
WHERE (department = 'Psychiatry' AND facility <> 'MCL')
   OR (department = 'Rehabilitation' AND facility <> 'SRH')
   OR (department IN ('Ophthalmology', 'ENT') AND facility <> 'MEE')
   OR (department IN ('Obstetrics', 'Neonatology') AND facility NOT IN ('MGH', 'BWH', 'NWH'))
GROUP BY department, facility;

-- 8. Date order: admission <= discharge <= claim submission
SELECT COUNT(*) AS violations
FROM claims c JOIN encounters e ON e.encounter_id = c.encounter_id
WHERE e.discharge_date < e.admission_date OR c.submission_date < e.discharge_date;

-- 9. Acute conditions should never be elective
SELECT COUNT(*) AS violations FROM encounters
WHERE admission_type = 'Elective' AND diagnosis_code IN ('A41.9', 'I21.4', 'I63.9', 'J96.01', 'K92.2');

-- 10. Medical vs surgical review (manual): list each diagnosis with its DRG and CPT, then check the pair makes sense
SELECT diagnosis_code, diagnosis_desc, drg_code, drg_desc, primary_cpt_code, cpt_desc, hcpcs_code, COUNT(*) AS encounters
FROM encounters
GROUP BY diagnosis_code, diagnosis_desc, drg_code, drg_desc, primary_cpt_code, cpt_desc, hcpcs_code
ORDER BY diagnosis_code;

-- 11. Payer payments must add up to claim paid_amount
SELECT COUNT(*) AS violations
FROM claims c
JOIN (SELECT claim_id, SUM(payment_amount) AS paid_sum FROM payments WHERE payment_source = 'Payer' GROUP BY claim_id) p
  ON p.claim_id = c.claim_id
WHERE ABS(p.paid_sum - c.paid_amount) > 0.01;
