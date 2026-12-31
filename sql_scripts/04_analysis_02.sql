-- Q15: does the score work? churn rate inside each level

select
	risk_level,
	count(*) as total_customers,
	sum(churn_flag) as churned,
	round(sum(churn_flag) * 100.0 / count(*), 2) as churn_rate_pct
from telco.customers_risk
group by risk_level, risk_sort
order by risk_sort desc;

-- Q16: score accuracy and share of churners caught

select
	round(sum(churn_flag) filter (where risk_level = 'High') * 100.0 / count(*) filter (where risk_level = 'High'), 2) as score_accuracy_pct,
	round(sum(churn_flag) filter (where risk_level = 'High') * 100.0 / sum(churn_flag), 2) as churners_caught_pct
from telco.customers_risk;

-- Q17: active customers by risk level (revenue at risk = High row)

select
	risk_level,
	count(*) as active_customers,
	round(sum(monthly_charges), 2) as monthly_revenue
from telco.customers_risk
where churn_flag = 0
group by risk_level, risk_sort
order by risk_sort desc;

-- Q18: where are the high-risk active customers?

select
	contract,
	tenure_group,
	count(*) as high_risk_active_customers
from telco.customers_risk
where churn_flag = 0 and risk_level = 'High'
group by contract, tenure_group
order by high_risk_active_customers desc;


-- Q19: high-risk active revenue by payment method

select
	payment_method,
	count(*) as high_risk_active_customers,
	round(sum(monthly_charges), 2) as monthly_revenue
from telco.customers_risk
where churn_flag = 0 and risk_level = 'High'
group by payment_method
order by  monthly_revenue desc;

-- Q20: top 10 customers to call first (highest bill)

select
	customer_id,
	contract,
	tenure_months,
	monthly_charges,
	payment_method,
	risk_score
from telco.customers_risk
where churn_flag = 0 and risk_level = 'High'
order by monthly_charges desc, customer_id
limit 10;

-- Q21: what if the churn rate falls by 5 percentage points?

select
	round(count(*) * 0.05) as customers_saved,
	round(avg(monthly_charges) filter (where churn_flag = 1), 2) as avg_monthly_churned_charge,
	round(count(*) * 0.05 * avg(monthly_charges) filter (where churn_flag = 1), 2) as monthly_revenue_saved
from telco.customers_risk;













