-- | Persona | Needs |
-- |---|---|
-- | Deployment service | Owns and deploys all objects |
-- | Portfolio data engineer | Reads and writes their domain. Reads only the gold layer of other domains. |
-- | Risk analyst | Reads gold for all funds |
-- | Fund manager | Reads gold for **their team's funds only** (see `RAW_FUND_ENTITLEMENT`) |



grant usage on database lde_test to role accountadmin;
grant select on all tables in database lde_test to role accountadmin;
grant usage on all schemas in  database lde_test to role accountadmin;
grant create database role on database LDE_TEST to role accountadmin;
grant create row access policy on schema LDE_TEST.GOLD to role accountadmin;



create role if not exists SFK_TPMG_DEPLOYMENT_SERVICE;
create role if not exists SFK_TPMG_DATA_ENGINEER;
create role if not exists SFK_TPMG_RISK_ANALYST;
create role if not exists SFK_TPMG_FM_FIXED_INCOME;
create role if not exists SFK_TPMG_FM_EQUITY;
create role if not exists SFK_TPMG_FM_MULTI_ASSET;
--use database LDE_TEST;
create database role if not exists SFK_LDE_TEST_DB_RW;-- database role to read and write 
create database role if not exists SFK_LDE_TEST_DB_RO; -- database role to read only especially for GOLD




--first do the databases
grant usage on database lde_test to  database role SFK_LDE_TEST_DB_RW;
grant usage on database lde_test to  database role SFK_LDE_TEST_DB_RO;

-- | Deployment service | Owns and deploys all objects |


grant ownership on database LDE_TEST to role SFK_TPMG_DEPLOYMENT_SERVICE copy current grants;
grant ownership on all schemas in database LDE_TEST to role SFK_TPMG_DEPLOYMENT_SERVICE copy current grants;
grant ownership on all tables in database LDE_TEST to role SFK_TPMG_DEPLOYMENT_SERVICE copy current grants;
grant ownership on future  schemas in database LDE_TEST to role SFK_TPMG_DEPLOYMENT_SERVICE;
grant ownership on future tables in database LDE_TEST to role SFK_TPMG_DEPLOYMENT_SERVICE;



--now the schemas rw for all and ro for gold

use database LDE_TEST;
grant usage on schema lde_test.gold to database role SFK_LDE_TEST_DB_RW;
grant usage on schema lde_test.silver to database role SFK_LDE_TEST_DB_RW;
grant usage on schema lde_test.bronze to database role SFK_LDE_TEST_DB_RW;

grant usage on schema lde_test.gold to database role SFK_LDE_TEST_DB_RO;

-- | Portfolio data engineer | Reads and writes their domain. Reads only the gold layer of other domains. |

grant select, update, delete, insert on table lde_test.bronze.bronze_position_file to database role SFK_LDE_TEST_DB_RW;
grant select, update, delete, insert on table lde_test.silver.silver_position_finalised to database role SFK_LDE_TEST_DB_RW;
grant select, update, delete, insert on table lde_test.gold.fund_position to database role SFK_LDE_TEST_DB_RW;

-- | Risk analyst | Reads gold for all funds |
grant select on all tables in schema lde_test.gold to database role SFK_LDE_TEST_DB_RO;
grant select on future tables in schema lde_test.gold to database role SFK_LDE_TEST_DB_RO;

-- now map the roles to database role i.e which rike --> user can do what

grant database role SFK_LDE_TEST_DB_RW to role SFK_TPMG_DATA_ENGINEER ;
grant database role SFK_LDE_TEST_DB_RO to role SFK_TPMG_DATA_ENGINEER ;
grant database role SFK_LDE_TEST_DB_RO to role  SFK_TPMG_RISK_ANALYST;
grant database role SFK_LDE_TEST_DB_RO to role  SFK_TPMG_FM_FIXED_INCOME;
grant database role SFK_LDE_TEST_DB_RO to role SFK_TPMG_FM_EQUITY;
grant database role SFK_LDE_TEST_DB_RO to role  SFK_TPMG_FM_MULTI_ASSET;







create or replace row access policy LDE_TEST.GOLD.FUND_MANAGER as (fund_code varchar) returns BOOLEAN ->
case when current_role() in ('SFK_TPMG_RISK_ANALYST','SFK_TPMG_DATA_ENGINEER','SFK_TPMG_DEPLOYMENT_SERVICE') then true
when exists ( select 1 from LDE_TEST.SILVER.SILVER_FUND_ENTITLEMENT sfe where sfe.fund_code= fund_code
and sfe.investment_team = trim(substr(current_role(),13,100))) -- this bit checks if the invest team is same as role ( last part of the role name is the team name)
then true 
else false 
end
 ;

 alter table lde_test.gold.fund_position add row access policy LDE_TEST.GOLD.FUND_MANAGER on (fund_code);

 grant ownership on row access policy LDE_TEST.GOLD.FUND_MANAGER to role SFK_TPMG_DEPLOYMENT_SERVICE;