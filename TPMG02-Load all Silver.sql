create  or replace table LDE_TEST.SILVER.silver_POSITION_FINALISED as 
with semi_holdings as 
(
select  file_name, loaded_at, payload:as_of_date::date as_of_date,
payload:file_version::integer as file_version,
payload:fund_code::varchar as fund_code,
payload:holdings as holdings ---split out the holdings from the main table to flatten in the next step
from lde_test.bronze.bronze_position_file),

flattened_holdings as 
(
select file_name, loaded_at, as_of_date, file_version, upper(trim(fund_code)) as FUND_CODE, 
upper(trim(h.value:instrument_id::varchar)) as instrument_id,  
upper(trim(h.value:currency::varchar)) as currency, --flatten out the holdings so you get a separate row for all the holdings. 
try_cast(h.value:mv_local::varchar as number(18,2)) as mv_local
from semi_holdings sh, lateral flatten(input => sh.holdings) h),

max_file_version as  --- we need to get the latest file version  as that is the correct one to pick for the load
(select fund_code, as_of_date, max(file_version) as max_file_version from flattened_holdings group by 1,2),

max_loaded_at as  -- if version is same then we need to pick the latest file - n/a for this example
(select fh.fund_code, fh.as_of_date, fh.file_version, max(fh.loaded_at) as max_loaded_at from flattened_holdings fh 
inner join max_file_version mfv 
on fh.fund_code=mfv.fund_code
and fh.as_of_date=mfv.as_of_date
and fh.file_version=mfv.max_file_version group by 1,2,3),

all_holdings as (
select fh.file_name,fh.loaded_at, fh.file_version, fh.fund_code, fh.as_of_date, fh.instrument_id, fh.currency, fh.mv_local, 1 as is_current_row from flattened_holdings fh inner join max_loaded_at mla 
on fh.fund_code=mla.fund_code
and fh.as_of_date=mla.as_of_date
and fh.file_version=mla.file_version
and fh.loaded_at=mla.max_loaded_at

union all --- this union all is needed as i want to set a consistent is_current_row =1 for selection but we also need the other rows for audit and compliance

select fh.file_name,fh.loaded_at, fh.file_version,fh.fund_code, fh.as_of_date, fh.instrument_id, fh.currency, fh.mv_local, 0 as is_current_row from flattened_holdings fh left join max_loaded_at mla 
on fh.fund_code=mla.fund_code
and fh.as_of_date=mla.as_of_date
and fh.file_version=mla.file_version
and fh.loaded_at=mla.max_loaded_at
where mla.fund_code is null)

-- this is done to ensure that MV is summed 
select file_name, loaded_at, file_version, fund_code, as_of_date, instrument_id, currency, is_current_row, sum(mv_local) as mv_local from all_holdings
group by all ;



------------------------all the below tables follow the same PATTERN
-- 1. clean the table
-- 2.pick the max loaded at date
-- 3. join the table back to set an is_current_row=1 or 0 and in the gold layer we wil only select is_current_row=1-----------------------------
create or replace table lde_test.silver.silver_fund as 
with cleansed_fund as (
select upper(trim(fund_code)) as fund_code, trim(fund_name) as fund_name, upper(trim(base_currency)) as Base_Currency, upper(trim(investment_team)) as investment_team, loaded_at from lde_test.bronze.bronze_fund),

max_loaded_at  as (select fund_code, max(loaded_at) as max_loaded_at from cleansed_fund group by fund_code )

select cf.fund_code, cf.fund_name, cf.Base_Currency, cf.investment_team, cf.loaded_at, case when cf.loaded_at= mla.max_loaded_at then 1 else 0 end as is_current_row from cleansed_fund cf
left join max_loaded_at mla on
cf.fund_code=mla.fund_code;




-----------------------------------------------------
create or replace table lde_test.silver.silver_fx_rate as 
with cleansed_fx as (
select rate_date, upper(trim(from_ccy)) as from_ccy, upper(trim(to_ccy)) as to_ccy, rate, loaded_at from lde_test.bronze.bronze_fx_rate),

max_loaded_at  as (select rate_date, from_ccy, to_ccy,  max(loaded_at) as max_loaded_at from cleansed_fx group by 1,2,3 )

select cfx.rate_date, cfx.from_ccy, cfx.to_ccy, cfx.rate, cfx.loaded_at, case when cfx.loaded_at= mla.max_loaded_at then 1 else 0 end as is_current_row from cleansed_fx cfx
left join max_loaded_at mla on
cfx.from_ccy=mla.from_ccy
and cfx.rate_date=mla.rate_date
and cfx.to_ccy=mla.to_ccy;




create or replace table lde_test.silver.silver_fund_entitlement as select 
upper(trim(investment_team) ) as Investment_Team,
upper(trim(fund_code )) as Fund_code from lde_test.bronze.bronze_fund_entitlement;




create or replace table lde_test.silver.silver_inst_snapshot as 
with cleansed_inst as 
(select snapshot_date, upper(trim(instrument_id)) as instrument_id,
trim(instrument_name) as instrument_name,
upper(trim(instrument_type)) as instrument_type,
upper(trim(currency)) as currency,
upper(nullif(trim(country_code),'')) as Country_code,
upper(nullif(trim(credit_rating),'')) as credit_rating,
upper(nullif(trim(lookthrough_fund_code),'')) as Lookthrough_fund_code,
loaded_at 
from lde_test.bronze.bronze_inst_snapshot),

max_loaded_at as 
(select snapshot_date, instrument_id, max(loaded_at) as max_loaded_at from cleansed_inst group by 1,2)

select ci.snapshot_date,
ci.instrument_id,
ci.instrument_name,
ci.instrument_type,
ci.currency,
ci.country_code,
ci.credit_rating,
ci.lookthrough_fund_code,
ci.loaded_at,
case when ci.loaded_at=mla.max_loaded_at then 1 else 0 end as is_current_row
from cleansed_inst ci left join max_loaded_at mla
on ci.snapshot_date=mla.snapshot_date
and ci.instrument_id=mla.instrument_id;
