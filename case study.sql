-- =============================================================================
-- CASE STUDY: HEALTHCARE ANALYTICS (CITY GENERAL HOSPITAL)
-- ============================================================================

create database hospital_management;
use hospital_management;
show tables;

select * from appointments; -- appointment_id,patient_id,doctor_id
select * from billing; -- bill_id,patient_id,treatment_id
select * from doctors; -- doctor_id
select * from patients; -- patient_id
select * from treatments; -- treatment_id,appointment_id

-- =============================================================================
-- PART 2: DATA EXPLORATION & INITIAL UNDERSTANDING
-- =============================================================================

-- 2.1 Exploring the patients Table
-- Q1. Total number of registered patients

select count(*) as total_patients from patients; -- 50

-- Q2. Preview patient records

select * from patients limit 10;

-- 2.2 Exploring the doctors Table
-- Q3. Total number of doctors

select count(*) as total_doctors from doctors; -- 10

-- Q4. List of medical specializations

 select distinct specialization from doctors;
 
 -- 2.3 Exploring the appointments Table
-- Q5. Total number of appointments

select count(*) as total_appointments from appointments; -- 200

-- Q6. Appointment status distribution
 
 select status,count(*) as appointment_count from appointments group by status;
 
 -- 2.4 Exploring the treatments Table
-- Q7. Total treatments recorded

select count(*) as treatments_record from treatments; -- 200

-- Q8. Treatment cost range

select 
min(cost) as min_cost,
max(cost) as max_cost,
avg(cost) as avg_cost
from treatments;

-- 2.5 Exploring the billing Table
-- Q9. Total billing records

select count(*) as billing_record from billing; -- 200

-- Q10. Payment status distribution

select payment_status,count(*) as billing_count from billing group by payment_status;

-- Q11. Billing amount statistics

select
min(amount) as min_amount,
max(amount) as max_amount,
avg(amount) as avg_amount
from billing;

-- 2.6 Initial Data Quality Checks
-- Q12. Patients without appointments

select count(*) as patients_without_appointments from patients p
left join appointments a on p.patient_id = a.patient_id 
where a.appointment_id is null; -- 2

-- =============================================================================
-- PART 3: PATIENT AND DOCTOR SEGMENTATION ANALYSIS
-- =============================================================================

-- Task Set A: Patient Segmentation
-- A1. Patient distribution by address:
--     - How many patients are registered from each address?

select address,count(*) as patient_count from patients group by address order by patient_count desc;

--     - Which addresses show the highest patient concentration?

select address,count(*) as patient_count from patients group by address order by patient_count desc limit 1;

--     - Are there addresses with repeat patient registrations?

select address,count(*) as patient_count from patients group by address having count(*) > 1 order by patient_count desc;

-- A2. Age-Based Patient Segmentation:
--     - What is the age distribution of patients? (Derived from Date of Birth)

select patient_id,concat(first_name," ",last_name) as patient_name,gender,
timestampdiff(year,date_of_birth,curdate()) as age from patients;

--     - How are patients distributed across age groups (Under 18, 18-35, 36-55, 56+)?

select 
case 
when timestampdiff(year,date_of_birth,curdate()) < 18 then 'Under 18'
when timestampdiff(year,date_of_birth,curdate()) between 18 and 35 then '18-35'
when timestampdiff(year,date_of_birth,curdate()) between 36 and 55 then '36-55'
else '56+'
end as age_group,
count(*) as patient_count
from patients
group by age_group
order by patient_count desc;

-- A3. Patient Registration Trend (Month-wise):
--     - Which months had higher patient registrations?

select year(registration_date) as year,month(registration_date) as month,count(*) as patient_count
from patients group by year,month order by year,month;

-- Task Set B: Doctor & Specialization Analysis
-- B1. Doctor Specialization Demand:
--     - Which medical specializations are most in demand based on appointment volume?

select d.specialization,count(a.appointment_id) as total_appointments
from appointments a join doctors d on a.doctor_id = d.doctor_id 
group by d.specialization order by total_appointments desc;

-- B2. Specialization Coverage Risk Analysis:
--     - Are there medical specializations with very limited doctor availability that could pose an operational risk?

select specialization,count(*) as total_doctors
from doctors group by specialization having count(*) <= 2;

-- =============================================================================
-- PART 4: CROSS-TABLE ANALYSIS – CONNECTING THE DOTS
-- =============================================================================

-- 4.1 Patient–Doctor–Appointment Integration:
--     - Can we view appointments with patient details and doctor specialization instead of just IDs?

select a.appointment_id,concat(d.first_name," ",d.last_name) as doctor_name,concat(p.first_name," ",p.last_name) as patient_name,
d.specialization,a.appointment_date,a.appointment_time,a.reason_for_visit,a.status
from appointments a
join patients p on a.patient_id = p.patient_id 
join doctors d on a.doctor_id = d.doctor_id 
order by a.appointment_date desc limit 5;

-- 4.2 Treatment ↔ Billing Gap Analysis (Revenue Leakage Check):
--     - Are there appointments where treatments were provided but billing was not generated

select t.treatment_id,t.appointment_id,t.treatment_type,t.cost,t.treatment_date
from treatments t 
left join billing b on t.treatment_id = b.treatment_id
where b.bill_id is null;

-- 4.3 Complete Patient Journey View (End-to-End Analysis):
--     - Can we see the entire journey of a patient — from appointment → treatment → billing — in one integrated view?

select p.patient_id,concat(p.first_name," ",p.last_name) as patient_name,
a.appointment_id,a.appointment_date,a.status as appointment_status,
t.treatment_id,t.treatment_type,t.cost as treatment_cost,
b.bill_id,b.amount as billed_amount,b.payment_status
from patients p
join appointments a on p.patient_id = a.patient_id
left join treatments t on a.appointment_id = t.appointment_id
left join billing b on t.treatment_id = b.treatment_id 
order by p.patient_id,a.appointment_date;

-- =============================================================================
-- PART 5: FINANCIAL & PERFORMANCE METRICS
-- =============================================================================

-- 5.1 Overall Revenue Analysis:
--     - What is the total revenue generated by the hospital?

select round(sum(amount),2) as total_revenue from billing
where payment_status = 'Paid';

-- 5.2 Payment Risk Analysis:
--     - How much revenue is not yet realized due to pending or failed payments?

select payment_status,
count(payment_status) as billing_count,
round(sum(amount),2) as total_amount from billing
group by payment_status;

-- 5.3 Appointment → Revenue Conversion Efficiency:
--     - How effectively do appointments convert into billed revenue?

select count(distinct a.appointment_id) as total_appointments,
count(distinct b.bill_id) as total_bills,
round(sum(amount),2) as total_revenue
from appointments a 
left join treatments t on a.appointment_id = t.appointment_id
left join billing b on t.treatment_id = b.treatment_id 
where payment_status = 'Paid';

-- =============================================================================
-- PART 6: TRENDS, RISK & ANOMALY DETECTION
-- =============================================================================

-- 6.1 Payment Failure Risk Analysis:
--     - Is there a risk of financial leakage due to failed payments?

select count(*) as failed_bill_count,
round(sum(amount),2) as failed_amount
from billing 
where payment_status = 'Failed';

-- 6.2 High-Cost Treatment Outlier Detection:
--     - Are there treatments with unusually high costs that require review?

select treatment_id,treatment_type,cost from treatments
where cost > (select avg(cost) + 2 * stddev(cost)
from treatments);

-- 6.3 Patient Utilization Risk (Single-Visit Patients):
--     - Are there patients who registered but had only one appointment, indicating retention risk?

select p.patient_id,concat(first_name," ",last_name) as patient_name,
count(a.appointment_id) as appointment_count
from patients p 
left join appointments a on p.patient_id = a.patient_id
group by p.patient_id,patient_name
having appointment_count = 1;

-- =============================================================================
-- PART 7: TIME-SERIES ANALYSIS & RANKING
-- =============================================================================

-- Task Set A: Ranking & Performance Analysis
-- 7.1 Rank Doctors by Total Appointments:
--     - Who are the top-performing doctors based on appointment volume?

select d.doctor_id,concat(first_name," ",last_name) as doctor_name,d.specialization,
count(a.appointment_id) as total_appointments
from doctors d
join appointments a on d.doctor_id = a.doctor_id 
group by d.doctor_id,doctor_name,d.specialization
order by total_appointments desc
limit 5;

-- 7.2 Rank Treatments by Frequency:
--     - How do medical treatments rank by overall frequency?

select treatment_type,
count(*) as treatment_count,
rank() over(order by count(*) desc) as Frequency_rank
from treatments
group by treatment_type;

-- Task Set B: Time-Based Analysis
-- 7.3 Monthly Appointment Trend:
--     - What are the monthly appointment volume patterns (seasonality)?

select year(appointment_date) as year,
month(appointment_date) as month,
count(*) as appointment_count 
from appointments 
group by year,month
order by year,month;

-- 7.4 Monthly Revenue Trend:
--     - What is the monthly realized revenue trend over time?

select year(bill_date) as year,
month(bill_date) as month,
round(sum(amount),2) as total_amount
from billing 
where payment_status = 'Paid'
group by year,month
order by year,month;

-- Task Set C: Window Functions
-- 7.5 Appointment Sequence per Patient:
--     - What is the sequential visit number for each patient appointment?

select patient_id,appointment_id,appointment_date,
row_number() over(partition by patient_id order by appointment_date) as visit_number
from appointments;

-- =============================================================================
-- PART 8: STRATEGIC REPORTING & AUTOMATION
-- =============================================================================

-- Task Set A: Reusable CTEs
-- 8.1 Patient Lifetime Value (PLV) CTE:
--     - How can total visits, total spend, and average spend per patient be modeled for lifetime value segmentation?

with patient_ltv as 
(select p.patient_id,concat(p.first_name," ",p.last_name) as patient_name,
count(distinct a.appointment_id) as total_visits,
round(sum(b.amount),2) as total_spend,
round(avg(b.amount),2) as avg_spend 
from patients p
left join appointments a on p.patient_id = a.patient_id 
left join billing b on p.patient_id = b.patient_id 
and b.payment_status = 'Paid'
group by p.patient_id,patient_name)
select * from patient_ltv;

-- 8.2 Patient Risk Segmentation CTE:
--     - How can we identify high-risk patients based on long inactivity (>180 days), frequent drop-offs (>=2), or pending payments (>=1)

with patient_risk as 
(select p.patient_id,
max(a.appointment_date) as last_visits,
sum(case when a.status in ('Cancelled','No-show') then 1 else 0 end) as dropoffs,
sum(case when b.payment_status = 'Pending' then 1 else 0 end) as pending_payments
from patients p 
left join appointments a on p.patient_id = a.patient_id
left join billing b on p.patient_id = b.patient_id 
group by p.patient_id)
select * from patient_risk 
where datediff(curdate(),last_visits) > 180
or dropoffs >= 2
or pending_payments >= 1;

-- Task Set B: Database Views
-- 8.3 Patient 360 View:
--     - How can we create an automated database view combining patient summary details, total visits, total spend, and last visit date?

create or replace view patient_360 as 
select p.patient_id,
concat(p.first_name," ",p.last_name) as patient_name,
count(distinct a.appointment_id) as total_appointments,
round(sum(b.amount),2) as total_spend,
max(a.appointment_date) as last_visit
from patients p 
left join appointments a on p.patient_id = a.patient_id 
left join billing b on p.patient_id = b.patient_id and b.payment_status = 'Paid'
group by p.patient_id,patient_name;

select * from patient_360;




