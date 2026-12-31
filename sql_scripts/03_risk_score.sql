/* The score adds points from three things, exactly as BRD says: contract, tenure and monthly charges.

Factor	          Rule	                                     Points
Contract	      Month-to-month / One year / Two year	     3 / 1 / 0
Tenure            group	0-12 / 13-24 / 25-48 / 49+	         3 / 2 / 1 / 0
Monthly charges   70 or more / 50 to 69.99 / under 50	     2 / 1 / 0
*/

-- Total score is 0 to 8. High = 7 or 8. Medium = 4 to 6. Low = 0 to 3.

drop table if exists telco.customers_risk;

-- Step 1: copy the clean table and add the points
create table telco.customers_risk as
select
*,
case contract
	when 'Month-to-month' then 3
	when 'One year' then 1
	else 0
end as contract_points,

case tenure_group
	when '0-12' then 3
	when '13-24' then 2
	when '25-48' then 1
	else 0
end as tenure_points,

case
	when monthly_charges >= 70 then 2
	when monthly_charges >= 50 then 1
	else 0
end as charge_points

from telco.customers_clean;


-- Check the customers_risk table
select * from telco.customers_risk;


-- Step 2: add the total risk score column and update the total risk score

alter table telco.customers_risk add column risk_score int;

update telco.customers_risk
set risk_score = contract_points + tenure_points + charge_points;

-- Step 3: add the risk level

-- Add another two columns named risk_level and risk_sort

alter table telco.customers_risk add column risk_level text;
alter table telco.customers_risk add column risk_sort int;

-- Update values into the two new columns

update telco.customers_risk
set risk_level = 
case
	when risk_score >= 7 then 'High'
	when risk_score >= 4 then 'Medium'
	else 'Low'
	end,

risk_sort =
case
	when risk_score >= 7 then 3
	when risk_score >= 4 then 2
	else 1
	end;

-- Check the customers_risk table
select * from telco.customers_risk;

-- Add primary key
alter table telco.customers_risk add primary key (customer_id);



-- Check total customers by risk_level

select
	risk_level,
	count(*) as total_customers
from telco.customers_risk
group by risk_level, risk_sort
order by risk_sort desc;




