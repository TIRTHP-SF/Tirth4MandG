--- lets do some checks too. the sample size is small so the expected rows are known. in prod we will need more time to get test cases

select count(*) from LDE_TEST.GOLD.FUND_POSITION; --should be 14
select count(*) from LDE_TEST.GOLD.INSTRUMENT; -- should be 17

--lets check some duplicates- hopefully none !

select ( select count(*)  from  (select  fund_code, instrument_id, as_of_date from LDE_TEST.GOLD.FUND_POSITION group by 1,2,3 having count(*) >1)  
);

select ( select count(*)  from  (select  instrument_id, as_of_date from LDE_TEST.GOLD.instrument group by 1,2 having count(*) >1)  
);

select is_placeholder from lde_test.gold.instrument where instrument_id='I999'; -- check if the placeholfer flag is true - can also run by changing the equal to to a NOT to se if other rows appear

select * from lde_test.silver.silver_fx_rate where is_current_row=0; -- to check if we are dropping the correct row for ccy


--Add one example query showing how a consumer would combine them to get each position's country and rating on the position's as-of date.

select  fp.as_of_date, fp.fund_code,  fp.instrument_id, i.instrument_name, i.instrument_type, i.country_code, i.credit_rating, fp.mv_base,fp.mv_local, fp.base_currency, fp.position_currency, fp.weight, fp.is_fund_data_incomplete,fp.is_missing_fx,fp.is_negative_mv from lde_test.gold.fund_position fp inner join lde_test.gold.instrument i

on fp.instrument_id=i.instrument_id
and fp.as_of_date=i.as_of_date;





