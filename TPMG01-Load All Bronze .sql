use database LDE_TEST;
create schema if not exists  LDE_TEST.BRONZE;
create schema if not exists  LDE_TEST.SILVER;
create schema if not exists  LDE_TEST.GOLD;

-- time to load all the bronze tables with the timestamp to preserve when it was loaded

create or replace table LDE_TEST.BRONZE.BRONZE_POSITION_FILE
as select *, current_timestamp() as UPLOAD_TS from LANDING.RAW_POSITION_FILE;
select * from LDE_TEST.BRONZE.BRONZE_POSITION_FILE;


create or replace table LDE_TEST.BRONZE.BRONZE_FUND
as select *, current_timestamp() as UPLOAD_TS from LANDING.RAW_FUND;
select * from LDE_TEST.BRONZE.BRONZE_FUND;

create or replace table LDE_TEST.BRONZE.BRONZE_FUND_ENTITLEMENT
as select *, current_timestamp() as UPLOAD_TS from LANDING.RAW_FUND_ENTITLEMENT;
select * from LDE_TEST.BRONZE.BRONZE_FUND_ENTITLEMENT;


create or replace table LDE_TEST.BRONZE.BRONZE_FX_RATE
as select *, current_timestamp() as UPLOAD_TS from LANDING.RAW_FX_RATE;
select * from LDE_TEST.BRONZE.BRONZE_FX_RATE;

create or replace table LDE_TEST.BRONZE.BRONZE_INST_SNAPSHOT
as select *, current_timestamp() as UPLOAD_TS from LANDING.RAW_INSTRUMENT_SNAPSHOT;
select * from LDE_TEST.BRONZE.BRONZE_INST_SNAPSHOT;
