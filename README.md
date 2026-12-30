# Data Pipeline README

Technical test submission. I put my bullet points into AI to generate a well-formatted README and review my work. The design decisions and code are mine; I can talk through them. Core build/tests took about 2 hours. RBAC was done after that, as I wanted to finish it and would not like to leave a piece of work unfinished.

## Run order

Seed first (creates `LDE_TEST.LANDING`), then bronze, silver, gold, sample query/tests, RBAC, and role tests as ACCOUNTADMIN. Production would load incrementally.
TPMG01-->TPMG02-->TPMG03-->TPMG04-->TPMG05-->TPMG06

## Design

Common bronze/silver schemas, separate published gold. Portfolio publishes `GOLD.FUND_POSITION`; Instrument Data publishes `GOLD.INSTRUMENT`; Market Data owns FX; Fund Reference/Entitlements owns fund/team access. Bronze/silver are private — silver is unfinished, not for other teams to build on. Gold is the finished product; consumers join gold to gold on instrument/as-of date.

## Build

Bronze loads raw data as received, plus an upload timestamp. Nothing is cleaned or dropped.

Silver cleans and prepares: trimming/upper-casing codes, blank attributes to NULL, flattening holdings JSON, grouping duplicate lines. Every version is kept, using `is_current_row = 1` for use and `is_current_row = 0` to save for audit and preserve history. File version beats loaded timestamp: for example, a restated file wins even if an older version is redelivered later. Instrument attributes stay as they were on each snapshot date, not overwritten by the latest values — for example, different credit ratings on different days are preserved.

Gold `INSTRUMENT` (instrument/as-of date) uses a full outer join so, for example, a position with no instrument record still gets a flagged placeholder, unknown attributes NULL, not borrowed from the position. Consumers can inner join every position; production should raise a break for Instrument Data to chase.

Gold `FUND_POSITION` (fund/as-of date/instrument, no instrument attributes) converts values to base currency, totals the fund and calculates weights. Problems are flagged — e.g. missing FX, negative value, incomplete fund total. No position is dropped; it is flagged.

## Assumptions

- A restated file replaces the original in full.
- Dirty data is cleaned in silver only — e.g. stray spaces/mixed case, numbers as text safely cast to NULL/flagged rather than failing the load.
- Latest FX correction wins; earlier rate kept with `is_current_row = 0` for audit.
- Missing FX is never invented or rolled forward: keep/flag the position, converted value NULL, chase the supplier.
- Negative cash is kept/flagged; it can be economically meaningful.
- Fund-of-fund holding kept as held; lookthrough shown, not expanded.
- Duplicate lines summed if same currency.

## Checks and RBAC

Checks confirm the expected shape at a high level: correct gold grain, no duplicates, placeholders flagged, `is_current_row = 0` rows excluded from gold, and the consumer query joining country/rating as of the position date.

Account roles are personas; database roles are privilege bundles (Portfolio read/write, gold read-only). Deployment owns/deploys all. Portfolio engineer writes their domain, reads other gold. Risk reads all funds; fund managers only their team's, via an entitlement-driven row policy.

## With more time

- Talk to stakeholders first and remove their manual work.
- Add dbt, incremental loads and more tests.
- Add alerts for missing data.
- Add lookthrough only if needed.
- Use window functions if simpler. CTEs here are easier to explain and keep history.
