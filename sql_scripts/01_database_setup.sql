-- 01_RAW.SQL

-- Check if the schema exists
drop schema if exists telco;

-- Create schema
create schema telco;

-- Create raw table

drop table if exists telco.customers_raw;

-- Every column is TEXT on purpose. That way the 11 blank TotalCharges values cannot break the import
create table telco.customers_raw (
customerid text,
gender text,
seniorcitizen text,
partner text,
dependents text,
tenure text,
phoneservice text,
multiplelines text,
internetservice text,
onlinesecurity text,
onlinebackup text,
deviceprotection text,
techsupport text,
streamingtv text,
streamingmovies text,
contract text,
paperlessbilling text,
billingmethod text,
monthlycharges text,
totalcharges text,
churn text
);

-- Import the raw data

copy
telco.customers_raw (customerid, gender, seniorcitizen, partner, dependents, tenure, phoneservice, multiplelines, internetservice, onlinesecurity,
onlinebackup, deviceprotection, techsupport, streamingtv, streamingmovies, contract, paperlessbilling, billingmethod,
monthlycharges, totalcharges, churn)
from 'D:\Zidio_internship\Project_three\dataset\archive\WA_Fn-UseC_-Telco-Customer-Churn.csv'
with (format csv, header true, delimiter ',');

-- Check the import
select * from telco.customers_raw;

-- Check 1: rows and unique customers
select
count(*) as total_rows,
count(distinct customerid) as distinct_customers
from telco.customers_raw;

-- Check 2: blank TotalCharges
select
count(totalcharges) as blank_total_charges
from telco.customers_raw
where trim(totalcharges) = '';

-- Check 3: tenure of those blank rows
select
tenure,
count(*) as count_is
from telco.customers_raw
where trim(totalcharges) = ''
group by tenure;

--------------------------------------------------------------------------------------------------------------------------------------------------

-- 02_CLEAN.SQL

drop table if exists telco.customers_clean;

-- Create a clean tabel

create table telco.customers_clean as
select
    trim(customerid)                             as customer_id,
    trim(gender)                                 as gender,
    seniorcitizen::int                           as senior_citizen,
    trim(partner)                                as partner,
    trim(dependents)                             as dependents,
    tenure::int                                  as tenure_months,
    trim(phoneservice)                           as phone_service,
    trim(multiplelines)                          as multiple_lines,
    trim(internetservice)                        as internet_service,
    trim(onlinesecurity)                         as online_security,
    trim(onlinebackup)                           as online_backup,
    trim(deviceprotection)                       as device_protection,
    trim(techsupport)                            as tech_support,
    trim(streamingtv)                            as streaming_tv,
    trim(streamingmovies)                        as streaming_movies,
    trim(contract)                               as contract,
    trim(paperlessbilling)                       as paperless_billing,
    trim(billingmethod)                          as payment_method,
    monthlycharges::numeric(8,2)                 as monthly_charges,
    nullif(trim(totalcharges), '')::numeric(10,2) as total_charges,
    case when trim(churn) = 'Yes' then 1 else 0 end as churn_flag,
    trim(churn)                                  as churn
from telco.customers_raw;

-- Assign customer_id as primary key
alter table telco.customers_clean add primary key (customer_id);

-- Add some another important columns

alter table telco.customers_clean add column tenure_group text;
alter table telco.customers_clean add column senior_level text;
alter table telco.customers_clean add column charge_band text;
alter table telco.customers_clean add column addon_count int;

-- Update the values in the added column

update telco.customers_clean
set tenure_group = case
	when tenure_months <= 12 then '0-12'
	when tenure_months <= 24 then '13-24'
	when tenure_months <= 48 then '25-48'
	else '49+' end,
	
senior_label = case
	when senior_citizen = 1 then 'Senior'
	else 'Non-senior' end,

charge_band = case
    when monthly_charges >= 70 then '3. 70 and above'
    when monthly_charges >= 50 then '2. 50 to 69.99'
    else '1. Under 50' end,

addon_count = (online_security = 'Yes')::int + (online_backup = 'Yes')::int + (device_protection = 'Yes')::int + (tech_support = 'Yes')::int +
(streaming_tv = 'Yes')::int + (streaming_movies = 'Yes')::int;


-- Check the clean table
select * from telco.customers_clean;

-- Check 1: nulls in key columns
select
count(*) filter(where customer_id is null) as null_id,
count(*) filter(where contract is null) as null_contract,
count(*) filter(where monthly_charges is null) as null_monthly_charges,
count(*) filter(where total_charges is null) as null_total_charges,
count(*) filter(where churn is null) as null_churn
from telco.customers_clean;

-- Check 2: duplicate customers (should return no rows)
select
customer_id,
count(*) as count_of_null_customers
from telco.customers_clean
group by customer_id
having count(*) > 1;

-- Check 3: churn values
select
churn,
count(*) as total_count
from telco.customers_clean
group by churn;





