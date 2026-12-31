-- Q1: revenue lost to churn (monthly)

select
	round(sum(monthly_charges), 2) as total_monthly_revenue, -- 4.56 Lakh
	round(sum(monthly_charges) filter (where churn_flag = 1), 2) as revenue_lost, -- 1.39 Lakh
	round(sum(monthly_charges) filter (where churn_flag = 1) * 100 / sum(monthly_charges), 2) as revenue_lost_pct -- 30.50 %
from telco.customers_clean;

-- Q2: churn by senior citizen

select
	senior_label,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by senior_label;

-- Q2.1: How much monthly revenue is lost from senior citizens who churned, and what share of the total lost revenue is that?

select
	round(sum(monthly_charges) filter (where senior_citizen = 1 and churn_flag = 1), 2) as revenue_lost_by_senior_citizen,
	round(sum(monthly_charges) filter (where senior_citizen = 1 and churn_flag = 1) * 100 / sum(monthly_charges) filter (where churn_flag = 1), 2)
	as revenue_lost_pct_by_senior_citizen
from telco.customers_clean;

-- Q3: churn by gender

select
	gender,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by gender;

-- Q4: partner and dependents (churn and average stay)

select
	partner,
	dependents,
	count(*) as total_customers,
	round(avg(tenure_months), 2) as avg_tenure_months,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by partner, dependents

-- Q5: customer profiles with the highest churn

select
	senior_label,
	partner,
	dependents,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by senior_label, partner, dependents
having count(*) >= 100
order by churn_rate_pct desc;

-- Q6: churn by contract

select
	contract,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by contract
order by churn_rate_pct desc;

-- Q7: churn by payment method

select
	payment_method,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by payment_method
order by churn_rate_pct desc;

-- Q8: churn by paperless billing

select
	paperless_billing,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by paperless_billing
order by churn_rate_pct desc;

-- Q9: do leavers pay more per month?

select
	churn,
	round(avg(monthly_charges), 2) as avg_monthly_charge
from telco.customers_clean
group by churn
order by avg_monthly_charge desc;

-- Q10: churn by monthly charge band

select
	charge_band,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by charge_band
order by churn_rate_pct desc;

-- Q11: churn by internet service

select
	internet_service,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by internet_service
order by churn_rate_pct desc;

-- Q12: tech support and online security (internet customers only)

select
	'Tech Support' as service,
	tech_support as has_service,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
where internet_service <> 'No'
group by tech_support

union all

select
	'Online Security',
	online_security,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
where internet_service <> 'No'
group by online_security
order by service, has_service;

-- Q13: more add-on services, longer stay? (internet customers only)

select
	addon_count,
	count(*) as total_customers,
	round(avg(tenure_months), 2) as avg_tenure_months,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
where internet_service <> 'No'
group by addon_count
order by addon_count;

-- Q14: churn by tenure group

select
	tenure_group,
	count(*) as total_customers,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_clean
group by tenure_group
order by churn_rate_pct desc;

