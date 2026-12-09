-- person_age 							Age 
-- person_income 						Annual Income 
-- person_home_ownership 				Home ownership 
-- person_emp_length 					Employment length (in years) 
-- loan_intent 							Loan intent 
-- loan_grade 							Loan grade 
-- loan_amnt 							Loan amount 
-- loan_int_rate 						Interest rate 
-- loan_status 							Loan status (0 is non default 1 is default) 
-- loan_percent_income 					Percent income 
-- cb_person_default_on_file 			Historical default 
-- cb_preson_cred_hist_length 			Credit history length


#
-- ganze datenbank
select * from credit_risk;


#
-- median von person_emp_length ändern für null und ausreißer 
-- Setzt alle NULL-Werte und Ausreißer (> 100) bei person_emp_length direkt auf 4
set sql_safe_updates = 0; 
update credit_risk 
set person_emp_length = 4 
where person_emp_length is null or person_emp_length > 100;
set sql_safe_updates = 1; 
#
-- min max werte jedes grades
select loan_grade, min(loan_int_rate) as min , max(loan_int_rate) as max from credit_risk
group by loan_grade order by loan_grade;

#
-- grade gruppieren, den avg pro grade ausrechnen ohne null
select round(avg(loan_int_rate), 2) , loan_grade from credit_risk
where loan_int_rate is not null group by loan_grade order by loan_grade;

#
-- in loan int rate den berechneten wert eintragen
set sql_safe_updates = 0; 
update credit_risk
set loan_int_rate = case loan_grade
    when 'A' then 7.33  
    when 'B' then 11  
    when 'C' then 13.46 
    when 'D' then 15.36
    when 'E' then 17.01
    when 'F' then 18.61
    when 'G' then 20.25
end
where loan_int_rate is null;
  
set sql_safe_updates = 1; 


#
-- alter bereinigen mit dem median
set sql_safe_updates = 0; 
update credit_risk 
set person_age = 26
where person_age  > 100;
set sql_safe_updates = 1; 


#
-- analyse der daten

#
-- Loan Status abhägig vom alter
select case 
when person_age between 20 and 40 then '20 - 40'
when person_age between 41 and 60 then '41 - 60'
when person_age between 61 and 80 then '61 - 80'
else '81+'
end as 'person_age',
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount ,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1 
from credit_risk
group by 
case 
when person_age between 20 and 40 then '20 - 40'
when person_age between 41 and 60 then '41 - 60'
when person_age between 61 and 80 then '61 - 80'
else '81+'
end
order by min(person_age);


#
-- Loan Status abhägig vom Beschäftigungszeit 
select case 
when person_emp_length between 0 and 10 then '0 - 10'
when person_emp_length between 11 and 20 then '11 - 20'
when person_emp_length between 21 and 30 then '21 - 30'
when person_emp_length between 31 and 40 then '31 - 40'
else '41+'
end as 'Person Emp Length',
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount ,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1 
from credit_risk
group by 
case 
when person_emp_length between 0 and 10 then '0 - 10'
when person_emp_length between 11 and 20 then '11 - 20'
when person_emp_length between 21 and 30 then '21 - 30'
when person_emp_length between 31 and 40 then '31 - 40'
else '41+'
end
order by min(person_emp_length);


#
-- Loan Status abhägig von Wohnhaft
select person_home_ownership,
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1,
case 
when lower(min(person_home_ownership)) in ('own', 'mortgage') then 25
else 0
end as score_home_ownership
from credit_risk
group by person_home_ownership
order by person_home_ownership;


#
-- Loan Status abhägig von dem Einkommen
select 
case 
when person_income < 40000 then '< 40.000'
when person_income between 40000 and 80000 then '40.000 - 80.000'
else '> 80.000'
end as income_bracket,
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1,
case 
when min(person_income) > 80000 then 20
when min(person_income) >= 40000 then 10
else 0
end as score_annual_income
from credit_risk
group by 
case 
when person_income < 40000 then '< 40.000'
when person_income between 40000 and 80000 then '40.000 - 80.000'
else '> 80.000'
end
order by min(person_income); 

#
-- Loan Status abhägig von der Kreditintension
select loan_intent,
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1,
case 
when lower(min(loan_intent)) in ('education', 'medical', 'venture') then 10
else 5
end as score_loan_intent
from credit_risk
group by loan_intent
order by loan_intent;


#
-- Loan Status abhägig von der Kreditstufe
select loan_grade, sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0, 
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1, 
count(*) as amount, 
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1 from credit_risk
group by loan_grade order by loan_grade;


#
-- Loan Status abhägig von der Kredithöhe
select 
case 
when loan_amnt < 5000 then '< 5.000'
when loan_amnt between 5000 and 15000 then '5.000 - 15.000'
else '> 15.000'
end as loan_amount_bracket,
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1,
case 
when min(loan_amnt) < 5000 then 20
when min(loan_amnt) <= 15000 then 10
else 0
end as score_loan_amnt
from credit_risk
group by 
case 
when loan_amnt < 5000 then '< 5.000'
when loan_amnt between 5000 and 15000 then '5.000 - 15.000'
else '> 15.000'
end
order by min(loan_amnt);
 


#
-- Loan Status abhägig vom Kreditsinz
select 
case 
when loan_int_rate < 8 then '< 8%'
when loan_int_rate between 8 and 14 then '8% - 14%'
else '> 14%'
end as loan_int_rate_bracket,
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1,
case 
when min(loan_int_rate) < 8 then 25
when min(loan_int_rate) <= 14 then 10
else -10
end as score_loan_int_rate
from credit_risk
group by 
case 
when loan_int_rate < 8 then '< 8%'
when loan_int_rate between 8 and 14 then '8% - 14%'
else '> 14%'
end
order by min(loan_int_rate);
 


#
-- Loan Status abhägig Kredit pro Einkommen
select 
case 
when loan_percent_income between 0 and 0.09 then '0 - 0.09'
when loan_percent_income between 0.1 and 0.19 then '0.1 - 0.19'
when loan_percent_income between 0.2 and 0.29 then '0.2 - 0.29'
when loan_percent_income between 0.3 and 0.39 then '0.3 - 0.39'
when loan_percent_income between 0.4 and 0.49 then '0.4 - 0.49'
when loan_percent_income between 0.5 and 0.59 then '0.5 - 0.59'
when loan_percent_income between 0.6 and 0.69 then '0.6 - 0.69'
when loan_percent_income between 0.7 and 0.79 then '0.7 - 0.79'
else '0.8+'
end as loan_percent_income,
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as prozent_status_1,
case 
when min(loan_percent_income) < 0.2 then 30
when min(loan_percent_income) <= 0.4 then 15
else -10
end as score_loan_percent_income
from credit_risk
group by 
case 
when loan_percent_income between 0 and 0.09 then '0 - 0.09'
when loan_percent_income between 0.1 and 0.19 then '0.1 - 0.19'
when loan_percent_income between 0.2 and 0.29 then '0.2 - 0.29'
when loan_percent_income between 0.3 and 0.39 then '0.3 - 0.39'
when loan_percent_income between 0.4 and 0.49 then '0.4 - 0.49'
when loan_percent_income between 0.5 and 0.59 then '0.5 - 0.59'
when loan_percent_income between 0.6 and 0.69 then '0.6 - 0.69'
when loan_percent_income between 0.7 and 0.79 then '0.7 - 0.79'
else '0.8+'
end
order by min(loan_percent_income);
 


#
-- Loan Status abhägig des historischen Eintrages über Kreditausfälle
select 
cb_person_default_on_file,
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1,
case 
when lower(min(cb_person_default_on_file)) = 'n' then 25
else -30
end as score_default_on_file
from credit_risk
group by cb_person_default_on_file
order by cb_person_default_on_file;


#
-- Loan Status abhägig von der Länge der bisherigen Kredit-Historie  
select case 
when cb_person_cred_hist_length between 0 and 5 then '0 - 5'
when cb_person_cred_hist_length between 6 and 10 then '6 - 10'
when cb_person_cred_hist_length between 11 and 15 then '11 - 15'
when cb_person_cred_hist_length between 16 and 20 then '16 - 20'
else '21+'
end as cb_person_cred_hist_length,
sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0,
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1,
count(*) as amount ,
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1 
from credit_risk
group by 
case 
when cb_person_cred_hist_length between 0 and 5 then '0 - 5'
when cb_person_cred_hist_length between 6 and 10 then '6 - 10'
when cb_person_cred_hist_length between 11 and 15 then '11 - 15'
when cb_person_cred_hist_length between 16 and 20 then '16 - 20'
else '21+'
end
order by min(cb_person_cred_hist_length);

#
-- Punkteverteilung
USE credit_risk_dataset;

-- Schritt 1: Beide Spalten (total_score und new_loan_grade) zur Tabelle hinzufügen
ALTER TABLE credit_risk 
ADD COLUMN total_score INT,
ADD COLUMN new_loan_grade VARCHAR(2);

-- Schritt 2: Tabelle aktualisieren, sodass Score und Grade für jeden Datensatz berechnet und gespeichert werden
UPDATE credit_risk
SET 
    total_score = (CASE WHEN person_income < 20000 THEN 0 WHEN person_income >= 20000 
AND person_income < 40000 THEN 2 WHEN person_income >= 40000
AND person_income < 60000 THEN 4 WHEN person_income >= 60000 
AND person_income < 80000 THEN 6 WHEN person_income >= 80000 THEN 10 ELSE 0 END
 +
CASE WHEN person_home_ownership IN ('MORTGAGE', 'OWN') THEN 6 ELSE 0 END
 +
CASE WHEN loan_intent IN ('EDUCATION', 'MEDICAL', 'VENTURE') THEN 6 ELSE 2 END 
 +
CASE WHEN loan_amnt <= 10000 THEN 10 WHEN loan_amnt > 10000 AND loan_amnt <= 20000 THEN 5 ELSE 0 END
 +
CASE WHEN loan_int_rate >= 5 
AND loan_int_rate < 10 THEN 8 WHEN loan_int_rate >= 10 
AND loan_int_rate < 15 THEN 6 WHEN loan_int_rate >= 15 
AND loan_int_rate < 20 THEN 3 WHEN loan_int_rate >= 20 THEN 0 ELSE 0 END
 +
CASE WHEN loan_percent_income >= 0 
AND loan_percent_income <= 0.2 THEN 8 WHEN loan_percent_income > 0.2 
AND loan_percent_income <= 0.4 THEN 6 WHEN loan_percent_income > 0.4 
AND loan_percent_income <= 0.6 THEN 4 WHEN loan_percent_income > 0.6 
AND loan_percent_income <= 0.8 THEN 2 WHEN loan_percent_income > 0.8 THEN 0 ELSE 0 END
 +
CASE WHEN cb_person_default_on_file = 'Y' THEN 0 WHEN cb_person_default_on_file = 'N' THEN 5 ELSE 0 END
),
    new_loan_grade = CASE 
        WHEN total_score >= 46 THEN 'A1'
        WHEN total_score >= 39 THEN 'B1'
        WHEN total_score >= 32 THEN 'C1'
        WHEN total_score >= 25 THEN 'D1'
        WHEN total_score >= 18 THEN 'E1'
        WHEN total_score >= 10 THEN 'F1'
        ELSE 'G1'
    END;


select * from credit_risk;

-- bewertung der neuen Punkteverteilung


alter table credit_risk 
add column final_decision varchar(30);

set sql_safe_updates = 0;

update credit_risk
set final_decision = case 
    when new_loan_grade in ('A1', 'B1') then 'Automatically Approved'
    when new_loan_grade in ('C1') then 'Manual Review'
    else 'Automatically Rejected' 
end;

set sql_safe_updates = 1;

 
select new_loan_grade, sum(case when loan_status = 0 then 1 else 0 end) as sum_status_0, 
sum(case when loan_status = 1 then 1 else 0 end) as sum_status_1, 
count(*) as amount, 
round(sum(case when loan_status = 1 then 1 else 0 end) * 100.0 / count(*), 2) as percent_status_1 from credit_risk
group by  new_loan_grade order by new_loan_grade;


