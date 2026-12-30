-- - **`FUND_POSITION`**: one row per fund, as-of date, and instrument, with the market value in the fund's base currency and the position's weight in the fund. Don't include instrument attributes here.
-- - **`INSTRUMENT`**: one row per instrument and as-of date, with the instrument attributes (name, type, currency, country, rating) as they were on that date. **Every position in `FUND_POSITION` must have a matching `INSTRUMENT` row** for its instrument and as-of date, so consumers can always use an inner join. If the security master has no record for an instrument, add a clearly flagged placeholder row.

-- Both tables are keyed on an **as-of date**. Add one example query showing how a consumer would combine them to get each position's country and rating on the position's as-of date.

-- **No position may be lost.** Every holding in the current version of each position file must appear in `FUND_POSITION`, even if reference or market dat`a for it is missing. Flag problems; don't drop rows.


create or replace table lde_test.gold.INSTRUMENT as 

with inst_rows as 
(select * from lde_test.silver.silver_inst_snapshot where is_current_row=1),

 position_rows as 
(select  distinct as_of_date, instrument_id, is_current_row from lde_test.silver.silver_position_finalised where is_current_row=1)

select coalesce(i.snapshot_date , p.as_of_date) as as_of_date
, coalesce(i.instrument_id,  p.instrument_id) as instrument_id
,i.instrument_name
,i.instrument_type
,i.currency
,i.country_code
,i.credit_rating
,i.lookthrough_fund_code
, case when i.instrument_id is null then true else false end as is_placeholder

from inst_rows i
full outer join  position_rows p


on i.instrument_id=p.instrument_id
and i.snapshot_date=p.as_of_date;


-----------------------------------------------------------
create or replace table lde_test.gold.FUND_POSITION as

with converted_position as 
(select p.fund_code, p.as_of_date,p.instrument_id, p.currency, f.base_currency,p.mv_local, 
case when p.currency=f.base_currency then 1 else fx.rate end as fx_rate,
case when p.currency=f.base_currency then p.mv_local else p.mv_local*fx.rate end as mv_base


from lde_test.silver.silver_position_finalised p 
left join lde_test.silver.silver_fund f
on p.fund_code=f.fund_code
and f.is_current_row=1


left join lde_test.silver.silver_fx_rate fx
on fx.rate_date=p.as_of_date
and fx.to_ccy=f.base_currency
and fx.from_ccy=p.currency
and fx.is_current_row=1
where  p.is_current_row=1

),

total_fund as 
(select fund_code, as_of_date, sum(mv_base) as mv_base_total, max(case when mv_base is null then 1 else 0 end) as has_missing_mv_base from converted_position group by 1,2)


select 
c.fund_code,
c.as_of_date,
c.instrument_id,
c.base_currency,
c.currency as position_currency,
c.fx_rate,
c.mv_base,
c.mv_local,
case when tf.mv_base_total is null or tf.mv_base_total =0 then null else c.mv_base/tf.mv_base_total end as weight,
case when c.fx_rate is null then true else false end as is_missing_fx,
case when mv_local <0 then true else false end as is_negative_mv,
case when tf.has_missing_mv_base >0 then true else false end as is_fund_data_incomplete 

from converted_position c left join total_fund tf on c.fund_code=tf.FUND_CODE
and c.as_of_date=tf.AS_OF_DATE ;