use role accountadmin;

grant role SFK_TPMG_FM_EQUITY to user TIRTH4MANDG;
use role SFK_TPMG_FM_EQUITY;
select * from lde_test.gold.fund_position;

use role accountadmin;
grant role SFK_TPMG_FM_FIXED_INCOME to user TIRTH4MANDG;
use role SFK_TPMG_FM_FIXED_INCOME;
select * from lde_test.gold.fund_position;

use role accountadmin;
grant role SFK_TPMG_FM_MULTI_ASSET to user TIRTH4MANDG;
use role SFK_TPMG_FM_MULTI_ASSET;
select * from lde_test.gold.fund_position;


use role accountadmin;
grant role SFK_TPMG_FM_MULTI_ASSET to user TIRTH4MANDG;
use role SFK_TPMG_FM_MULTI_ASSET;
select * from lde_test.gold.fund_position;
select * from lde_test.gold.instrument;

use role accountadmin;
grant role  SFK_TPMG_DEPLOYMENT_SERVICE to user TIRTH4MANDG;

use role accountadmin;
grant role SFK_TPMG_DATA_ENGINEER to user TIRTH4MANDG;
use role SFK_TPMG_DATA_ENGINEER;
select * from lde_test.gold.fund_position;
select * from lde_test.gold.instrument;

use role accountadmin;
grant role SFK_TPMG_RISK_ANALYST to user TIRTH4MANDG;
use role sfk_tpmg_risk_analyst;
select * from lde_test.gold.fund_position;
select * from lde_test.gold.instrument;
