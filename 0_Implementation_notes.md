# Implementation notes

## Objective

Create demo repository, showing Data Vault concept implemented with DBT and Snowflake based on free data available.

## Sources used

- https://automate-dv.readthedocs.io/en/latest/worked_example/
- https://github.com/Datavault-UK/automate-dv-demo/tree/master
- http://com.getdbt.hub.s3-website-us-east-1.amazonaws.com/Datavault-UK/automate_dv/latest/
- own research of Data Vault
- data: https://www.kaggle.com/datasets/vivekmali1436/banking-transactions-dataset

## General Assumptions

- Data Modeling demo purpose only
- For industries like banking, retail, healthcare, and telecom, Data Vault 2.0 offers the governance, agility, and scalability needed to future-proof their data platforms. => banking static data was used


## Pre-setup
### 1. Create github folder
Create github folder
Clone it: https://github.com/antipev/dbt-snowflake-data-vault.git
Create current implemetnation_notes md file


### 2. Set up environment / dbt

- Check git (if not to be installed on Windows)

```bash
git --version
```
- Check uv (if not install it)

```bash
uv --version
```

- Initialize Project (uv)

```bash
uv init
```

- Sync / install dependencies

```bash
uv sync
```

- Activate/Verify

```bash
source .venv/Scripts/activate
python --version

clear
```

- Install DBT without profiles setup 

```bash
uv add dbt
dbt --version
uv add dbt-snowflake
uv run dbt --version
dbt init --project-name transformations_dbt --skip-profile-setup
cd transformations_dbt
```
- Create Snowflake account

> Note: folder, dbt project `name` and dbt profile were later renamed: folder `dbt_transformations` -> `transformations_dbt`, project `name` `dbt_transformations` -> `transformations_dbt`, profile `snowflake_transformations` -> `transformations_dbt` (in `~/.dbt/profiles.yml`).

- Create schemas and database in snowflake (see files): 

*dbt-snowflake-data-vault\setup_sripts\1_Create_Warehouse.sql*
*dbt-snowflake-data-vault\setup_sripts\2_Create_Database_Schema.sql*

- Create public key
The key pair proves dbt's identity to Snowflake without storing a password

```
openssl genrsa 2048 | openssl pkcs8 -topk8 -inform PEM -out rsa_key.p8 -nocrypt
```
`dbt-snowflake-data-vault\rsa_key.p8`

- extract key to file
```
openssl rsa -in rsa_key.p8 -pubout -out rsa_key.pub
```
`dbt-snowflake-data-vault\rsa_key.pub`

- print key

```
grep -v '^-----' rsa_key.pub | tr -d '\n' && echo
```

- Create role in snowflake (see files): 

*dbt-snowflake-data-vault\setup_sripts\3_Create_DBT_Role.sql*

- Create private key

```
awk 'NF {sub(/\r/, ""); printf "%s\\n",$0;}' rsa_key.p8
```

- Create .env file and paste key there
```
DBT_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n<YOUR_BASE64_KEY_WITH_\\n>\n-----END PRIVATE KEY-----\n"
```

- Create .gitignore and list files needed


- Update profile.yml file

```yml
transformations_dbt:
  outputs:
    dev:
      type: snowflake
      account: PD39454
      user: dbt
      role: TRANSFORM
      private_key: "{{ env_var('DBT_PRIVATE_KEY') }}"
      database: BANK_DEV
      schema: DEV
      threads: 1
      warehouse: COMPUTE_WH
    prod:
      type: snowflake
      account: PD39454
      user: dbt
      role: TRANSFORM
      private_key: "{{ env_var('DBT_PRIVATE_KEY') }}"
      database: BANK_PROD
      schema: PROD
      threads: 4
      warehouse: COMPUTE_WH
  target: dev

```
- Update `dbt_project.yaml` with new profile

```
profile: transformations_dbt
```


- Load env 

```
set -a && source ../.env && set +a
env | grep -E '^DBT_PRIVATE_KEY=' | cut -c1-40

source ~/.bashrc

```

- Test dbt in new terminal

```bash
cd transformations_dbt
dbt debug
dbt ls 
dbt seed 

```
- Download data (csv) https://www.kaggle.com/datasets/vivekmali1436/banking-transactions-dataset?select=accounts.csv

- Copy data to new folder called `data`

- Delete current Jaffle shop models and update `dbt_project.yaml` to reflect chnages

- Create pythong file to load data one time to Snowflake `load_raw_to_snowflake.py`

*dbt-snowflake-data-vault\setup_sripts\3_Create_DBT_Role.sql*

- Load data to snowflake

```
uv add snowflake-connector-python pandas
uv run python load_raw_to_snowflake.py
```


### 3. Data Exploration

#### 3.1 Create folder `data_exploration`

#### 3.2 Explore data

* **1.1 List tables**
* **1.2 Check Schema**

`data_exploration/1_1_list_tables.sql`
`data_exploration/1_2_schema.sql`

`data_exploration/DataExploration.ipynb`

Ask AI Agent:

```text
Verify that the tables and columns from:
- `data_exploration/1_1_list_tables.sql`
- `data_exploration/1_2_schema.sql`

match the raw CSV files in `data/` and their headers.

Flag any missing tables, extra columns, mismatched data types, or outdated descriptions.

Record findings in 0_Implementation_notes.md file under "3.2.1 Findings"
short and concise
```

#### 3.2.1 Findings

- 10 tables match the 10 CSV files in `data/`; 75 columns total, headers match exactly (no missing tables, no extra columns).
- Columns per table: accounts 7, branches 6, cards 8, card_transactions 6, customers 12, employees 6, loans 9, loan_payments 7, support_tickets 7, transactions 7.
- Types: ids BIGINT, dates DATE, amounts DOUBLE, text VARCHAR. All date columns parse ok.
- Note: DuckDB reads CSV directly so dates are DATE; Snowflake RAW has them as TEXT -> cast in staging.
- Next: check volume and grain.

##### Takeaway A

- all dates/timstamp columns to be converted in staging layer as the stored as text in Snowflake after ingestion

* **1.3 Check Volume and Grain**
* **1.4 Preview raw records**

`data_exploration/1_3_volume_grain.sql`

Ask AI Agent:

```text
Verify the actual grain of the tables using:
- `data_exploration/1_3_volume_grain.sql` (run or inspect its output)
- `data_exploration/DataExploration.ipynb` (1.4 preview)

Check row counts, distinct candidate key counts, and any duplicate keys/anomalies.

Then:
1. Briefly summarize the actual grain vs. expected grain for each table.
2. Suggest concise transformations and modeling steps for the staging (`stg_`) tables (e.g., typing, deduplication, filtering).
3. Record the findings in `0_Implementation_notes.md` under `3.2.2 Findings` (short and concise—bullets or a compact table).

Do not modify any existing SQL models.
```

#### 3.2.2 Findings

| Table | Grain / key | Rows / distinct keys | Verdict |
|-------|-------------|----------------------|---------|
| accounts | account_id | 95,000 / 95,000 | OK, unique |
| branches | branch_id | 150 / 150 | OK, unique |
| cards | card_id | 65,000 / 65,000 | OK, unique |
| card_transactions | card_txn_id | 3,000,000 / 3,000,000 | OK, unique |
| customers | customer_id | 60,000 / 60,000 | OK, unique |
| employees | employee_id | 1,800 / 1,800 | OK, unique |
| loans | loan_id | 22,000 / 22,000 | OK, unique |
| loan_payments | payment_id | 600,000 / 600,000 | OK, unique |
| support_tickets | ticket_id | 25,000 / 25,000 | OK, unique |
| transactions | transaction_id | 2,000,000 / 2,000,000 | OK, unique |

- Every table has one row per id, no duplicate keys, no dedup needed.
- No NULLs, all date columns parse fine (from quick check).
- Preview rows look clean (text casing consistent, no extra spaces seen).
- Staging steps (stg_): cast date columns to DATE (Takeaway A); add not_null + unique tests on the PK; keep raw types as is otherwise.
- Next: relationships / join integrity.

##### Takeaway B
- Agreed on all points

* **2.1 Identify Primary and Foreign Keys, Verify join cardinality** Ensure join keys use the same data type
* **2.2 Test join integrity** Check the match rate percentage between linked tables.

`data_exploration/2_1_relationship.sql`
`data_exploration/2_2_join_integrity.sql`

`data_exploration/DataExploration.ipynb`

Ask AI Agent:

```text
Run and inspect the outputs of these exploration checks:
- `data_exploration/2_1_relationship.sql` (PK/FK candidates, join key types)
- `data_exploration/2_2_join_integrity.sql` (match rate % between linked tables)
- `data_exploration/DataExploration.ipynb` (extra check: cards.customer_id vs account owner)

Check row counts, distinct candidate key counts, match rates, and any anomalies.

Then:
1. Briefly summarize the actual grain/keys and join match rates for each table.
2. List newly discovered problems only.
3. Draw the current data model (Mermaid erDiagram) from existing tables and relationships.
4. Suggest concise staging/modeling adjustments (tests, keys, flags). Minimum necessary.
5. Record findings in `0_Implementation_notes.md` under `3.2.3 Findings` (short and concise).

Do not modify any existing SQL models.
```

#### 3.2.3 Findings

- All 11 FK -> PK joins match 100%, 0 orphans.
- All join keys are BIGINT on both sides, types match.
- All relationships are many-to-one (child -> parent), parent PKs are unique -> no fan-out.
- Links: accounts -> customers, branches; cards -> customers, accounts; card_transactions -> cards; employees -> branches; loans -> customers, branches; loan_payments -> loans; support_tickets -> customers; transactions -> accounts.
- Problem found: cards.customer_id does not match the owner of cards.account_id (64,998 / 65,000 cards differ, only 2 match) -> check in 3.3.

```mermaid
erDiagram
    BRANCHES ||--o{ ACCOUNTS : branch_id
    CUSTOMERS ||--o{ ACCOUNTS : customer_id
    CUSTOMERS ||--o{ CARDS : customer_id
    ACCOUNTS ||--o{ CARDS : account_id
    CARDS ||--o{ CARD_TRANSACTIONS : card_id
    BRANCHES ||--o{ EMPLOYEES : branch_id
    CUSTOMERS ||--o{ LOANS : customer_id
    BRANCHES ||--o{ LOANS : branch_id
    LOANS ||--o{ LOAN_PAYMENTS : loan_id
    CUSTOMERS ||--o{ SUPPORT_TICKETS : customer_id
    ACCOUNTS ||--o{ TRANSACTIONS : account_id
```

Staging steps (stg_):
- add not_null + unique tests on all PKs, relationships tests from FK to parent PK (all should pass).
- cast dates to DATE (Takeaway A).
- add check/flag for cards.customer_id vs accounts.customer_id mismatch (or confirm with business if card owner can differ from account owner).

Follow-up: cards.account_id hypothesis (`data_exploration/3_3_1_ExtraChecks.sql`):
- Checked cards.account_id vs accounts: only 2 / 65,000 cards link to an account owned by the card's customer (0.0031%). Random expectation if ids are independent ~1.08 cards (65,000 / 60,000) -> 2 matches look accidental.
- cards.account_id uses 47,128 of 95,000 accounts (avg 1.38 cards per used account, max 6); cards.customer_id uses 39,627 customers (avg 1.64, max 8). Consistent with random account_id assignment.
- Joins still pass by id range: cards.customer_id -> customers 100%, cards.account_id -> accounts 100%, accounts.customer_id -> customers 100%. But referential match does not mean card belongs to that account.
- Conclusion: cards belong to customers (join cards.customer_id = customers.customer_id) and accounts also belong to customers (join accounts.customer_id = customers.customer_id). Don't use cards.account_id to join accounts - it's just a random id, not the owner's account. Keep it in raw only and flag/ignore it in staging.

Updated ERD (cards.account_id -> accounts removed):

```mermaid
erDiagram
    BRANCHES ||--o{ ACCOUNTS : branch_id
    CUSTOMERS ||--o{ ACCOUNTS : customer_id
    CUSTOMERS ||--o{ CARDS : customer_id
    CARDS ||--o{ CARD_TRANSACTIONS : card_id
    BRANCHES ||--o{ EMPLOYEES : branch_id
    CUSTOMERS ||--o{ LOANS : customer_id
    BRANCHES ||--o{ LOANS : branch_id
    LOANS ||--o{ LOAN_PAYMENTS : loan_id
    CUSTOMERS ||--o{ SUPPORT_TICKETS : customer_id
    ACCOUNTS ||--o{ TRANSACTIONS : account_id
```

##### Takeaway C

- Next step is
`- examine and profile the TPCH dataset to explore how we can map it to the Data Vault architecture.` 
`- create a raw staging layer.`
as per: https://automate-dv.readthedocs.io/en/latest/worked_example/

- use updated ERD diagram as source of truth for Staging layer:
**1. Staging Layer (Landing Zone) All incoming data first lands here, loaded as close to source format as possible. This could include CSV files, API extracts, database dumps, or streaming events. The goal is simple: capture everything without loss, before transformations. In a bank this might mean raw feeds from the core banking platform, credit card processors, or loan systems.**
- dbt packages to be installed:
  - Datavault-UK/automate_dv
  - dbt-agent-skills
- Run dbt deps to install the package.
- as views https://automate-dv.readthedocs.io/en/latest/worked_example/we_staging/
- Desired repository structure:

```
transformations_dbt/
  models/
    staging/
      _sources.yml
      _staging.yml
      stg_accounts.sql
      stg_branches.sql
      stg_cards.sql
      stg_card_transactions.sql
      stg_customers.sql
      stg_employees.sql
      stg_loans.sql
      stg_loan_payments.sql
      stg_support_tickets.sql
      stg_transactions.sql
```




#### 3.2.4 Model data 1 - Staging layer

Ask AI Agent:

```text
Read all findings in `0_Implementation_notes.md` (especially `3.2.3 Findings`, `Takeaway A/B/C`, and the updated ERD). Treat the updated ERD and Takeaways as source of truth. Use dbt/agent skills in `transformations_dbt/.agents` if available, and follow existing project conventions in `transformations_dbt/dbt_project.yml` and `packages.yml`.

Create an implementation plan ONLY for the raw staging layer in dbt. Do NOT create or modify any files or run dbt commands yet — I will review and approve the plan first.

Scope:
0. Package setup (separate steps, after approval):
   - add `Datavault-UK/automate_dv` version `0.12.0` to `transformations_dbt/packages.yml` (keep existing `dbt_utils`), then run `dbt deps` to install the package.
   - separate step: install dbt agent skills package for developing models (`dbt-labs/dbt-agent-skills`, git `subdirectory: skills/dbt`, `revision: main`), opt in via `dbt_project.yml` `flags: ai_provider`, then run `dbt deps`.
1. Source YAML: `models/staging/_sources.yml` pointing to Snowflake `BANK_PROD.RAW`; include all 10 raw tables (accounts, branches, cards, card_transactions, customers, employees, loans, loan_payments, support_tickets, transactions) with table and column descriptions from CSV headers.
2. Staging SQL models: one `stg_<table>.sql` per raw table in `models/staging/` (views). Minimal transformations only:
   - cast all date columns from TEXT to DATE (Takeaway A)
   - keep ids, amounts, text as is; no joins, no dedup (PKs already unique, no nulls)
   - keep `cards.account_id` in raw/source only; flag or exclude it from staging because it is random, not the owner's account link (3.2.3 follow-up)
3. Tests: not_null + unique on PK for each model; relationships from FK to parent PK per updated ERD (all matched 100%). Do NOT test `cards.account_id -> accounts.account_id`.
4. Descriptions: concise model and column descriptions in YAML, based on findings/headers.

Plan format:
- Simple concise table: Step | Artifact | What to do | Tests | Status
- Status tags: `[ ] Not started`, `[~] In progress`, `[x] Done`, `[!] Blocked`
- Small-batch execution after approval: one file/model at a time (sources YAML -> each stg model + YAML -> dbt run -> dbt test), update status after each verified step.

Constraints:
- Plan only now; stop and wait for my explicit approval.
- Staging layer only; do not touch intermediate/marts.
- Record the plan in `0_Implementation_notes.md` under `3.2.4.1 Findings` (short and concise; do not rewrite unrelated sections).
```

#### 3.2.5 Findings

Plan (pending approval). Staging only: `models/staging/` views over `BANK_PROD.RAW`; dates TEXT -> DATE; no joins/dedup; `cards.account_id` excluded from `stg_cards` (still in `_sources.yml` with note).

| Step | Artifact | What to do | Tests | Status |
|---|---|---|---|---|
| 1 | `transformations_dbt/packages.yml` | add `Datavault-UK/automate_dv` version `0.12.0` (keep `dbt_utils`); run `dbt deps` | package installed | [x] Done |
| 2 | `transformations_dbt/packages.yml` + `dbt_project.yml` | install dbt agent skills package (`dbt-labs/dbt-agent-skills`, `subdirectory: skills/dbt`, `revision: main`), set `flags.ai_provider`; run `dbt deps` | skills present | [x] Done |
| 3 | `models/staging/_sources.yml` | source `raw` -> `BANK_PROD.RAW`, 10 tables + column descriptions | `dbt parse` | [x] Done |
| 4 | `stg_branches.sql` + `_staging.yml` | `opened_date` -> DATE | PK `branch_id` unique + not_null | [x] Done |
| 5 | `stg_customers.sql` + `_staging.yml` | `date_of_birth`, `join_date` -> DATE | PK `customer_id` unique + not_null | [x] Done |
| 6 | `stg_accounts.sql` + `_staging.yml` | `open_date` -> DATE | PK `account_id`; FK `customer_id` -> `stg_customers`, `branch_id` -> `stg_branches` | [x] Done |
| 7 | `stg_employees.sql` + `_staging.yml` | `hire_date` -> DATE | PK `employee_id`; FK `branch_id` -> `stg_branches` | [x] Done |
| 8 | `stg_cards.sql` + `_staging.yml` | `issue_date`, `expiry_date` -> DATE; exclude `account_id` | PK `card_id`; FK `customer_id` -> `stg_customers` | [x] Done |
| 9 | `stg_loans.sql` + `_staging.yml` | `start_date` -> DATE | PK `loan_id`; FK `customer_id` -> `stg_customers`, `branch_id` -> `stg_branches` | [x] Done |
| 10 | `stg_transactions.sql` + `_staging.yml` | `txn_date` -> DATE | PK `transaction_id`; FK `account_id` -> `stg_accounts` | [x] Done |
| 11 | `stg_loan_payments.sql` + `_staging.yml` | `payment_date` -> DATE | PK `payment_id`; FK `loan_id` -> `stg_loans` | [x] Done |
| 12 | `stg_card_transactions.sql` + `_staging.yml` | `txn_date` -> DATE | PK `card_txn_id`; FK `card_id` -> `stg_cards` | [x] Done |
| 13 | `stg_support_tickets.sql` + `_staging.yml` | `date_opened`, `date_resolved` -> DATE | PK `ticket_id`; FK `customer_id` -> `stg_customers` | [x] Done |
| 14 | Validation gate | `dbt run --select staging` + `dbt test --select staging` | all pass | [x] Done |

Flow (packages -> source -> staging -> tests):

```mermaid
flowchart LR
    subgraph SETUP[dbt deps]
        pkg_auto[automate_dv 0.12.0]
        pkg_skills[dbt-agent-skills]
    end

    subgraph RAW[BANK_PROD.RAW]
        r_branches[branches]
        r_customers[customers]
        r_accounts[accounts]
        r_employees[employees]
        r_cards[cards]
        r_loans[loans]
        r_transactions[transactions]
        r_loan_payments[loan_payments]
        r_card_transactions[card_transactions]
        r_support_tickets[support_tickets]
    end

    subgraph STG[models/staging stg_* views]
        s_branches[stg_branches]
        s_customers[stg_customers]
        s_accounts[stg_accounts]
        s_employees[stg_employees]
        s_cards[stg_cards]
        s_loans[stg_loans]
        s_transactions[stg_transactions]
        s_loan_payments[stg_loan_payments]
        s_card_transactions[stg_card_transactions]
        s_support_tickets[stg_support_tickets]
    end

    subgraph TESTS[dbt tests]
        pk_tests[not_null + unique PK]
        fk_tests[relationships FK -> PK]
    end

    r_branches --> s_branches
    r_customers --> s_customers
    r_accounts --> s_accounts
    r_employees --> s_employees
    r_cards --> s_cards
    r_loans --> s_loans
    r_transactions --> s_transactions
    r_loan_payments --> s_loan_payments
    r_card_transactions --> s_card_transactions
    r_support_tickets --> s_support_tickets

    SETUP --> STG
    STG --> pk_tests
    STG --> fk_tests
```

Status: steps 1-14 `[x] Done`. Staging views built in `BANK_DEV.DEV_STAGING` (`dbt run --select staging`: 10 models OK); `dbt test --select staging`: 40/40 tests passed. `cards.account_id` excluded from `stg_cards` as planned.



##### Takeaway D

- dbt packages Datavault-UK/automate_dv to be used
- as per documentation: https://automate-dv.readthedocs.io/en/latest/worked_example/we_setup/

  - Staging is missing the technical columns AutomateDV needs: `LOAD_DATE`/`LOAD_TS` (when row loaded), `RECORD_SOURCE` (where row came from), hash keys (`CUSTOMER_HK`, `ACCOUNT_HK`, ...) and satellite `HASHDIFF` (hash of changing columns). AutomateDV hub/link/sat models will not work without them.
  - The `automate_dv.stage(...)` dbt macro to be added to the staging models (`stg_*.sql` files) with the metadata (`derived_columns` + `hashed_columns`), then run `dbt run --select staging` like before. dbt expands the macro into SQL and rebuilds the Snowflake view with the new columns.
  
  Example for `stg_accounts.sql`:

```sql
{%- set yaml_metadata -%}
source_model:
  raw: accounts

hashed_columns:
  ACCOUNT_HK: ACCOUNT_ID  # primary key / main grain of the table - goes first
  # after that add keys that could be foreign keys to other tables
  CUSTOMER_HK: CUSTOMER_ID
  BRANCH_HK: BRANCH_ID
  ACCOUNT_HASHDIFF:
    is_hashdiff: true
    columns:
      - ACCOUNT_TYPE
      - BALANCE
      - STATUS

derived_columns:
  OPEN_DATE_DT: "TRY_CAST(OPEN_DATE AS DATE)"  # transformational columns go first in `derived_columns`; raw OPEN_DATE stays TEXT, parsed date copy added (suffix `_DT`); last two (`RECORD_SOURCE`, `LOAD_DATE`) are technical vault columns and always go last as per vault
  RECORD_SOURCE: "!BANK_RAW.ACCOUNTS"
  LOAD_DATE: "CURRENT_TIMESTAMP()"
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}
{% set source_model = metadata_dict["source_model"] %}
{% set hashed_columns = metadata_dict["hashed_columns"] %}
{% set derived_columns = metadata_dict["derived_columns"] %}

{{ automate_dv.stage(include_source_columns=true,
                     source_model=source_model,
                     derived_columns=derived_columns,
                     null_columns=none,
                     hashed_columns=hashed_columns,
                     ranked_columns=none) }}
```

  
  - `dbt_project.yml`: still need to add `raw_vault` block before vault models (`+materialized: incremental`, `+schema: raw_vault`, tags `hubs`/`links`/`sats`/`t_links`).
  - Create macro `generate_schema_name` (same as MAKSIM notes) so custom schema names are used as-is (`raw_vault`, `staging`, ...) without the `DEV_` prefix.
  - Snowflake warehouse: run this SQL in Snowflake (worksheet) to set 5-min auto-suspend (warehouse is already X-Small):
    ```sql
    ALTER WAREHOUSE COMPUTE_WH SET AUTO_SUSPEND = 300;
    ```
    Why: the warehouse shuts down after 5 min idle instead of staying on and burning credits; docs recommend this for the demo workload.
  - dbt profile file: `C:\Users\Maksim\.dbt\profiles.yml` (NOT `dbt_project.yml`). Update profile `transformations_dbt`:
    - change `outputs.dev.threads: 1` -> `4` to match docs (prod already `threads: 4`)
    - optionally add `client_session_keep_alive: False` under `dev` and `prod` outputs (as in docs sample)
    - don't change account/user/private_key/role/database/schema/warehouse.


#### 3.2.6 Model data 2 - Staging layer

Ask AI Agent:

```text
This is continuous development on the existing project. Staging already exists and passes (`transformations_dbt/models/staging/`: `_sources.yml`, `_staging.yml`, 10 `stg_*.sql` views, 40 tests passed). This task is the next step: update the existing staging models in place to AutomateDV `stage` style and add the pre-setup items from Takeaway D - do not create a duplicate staging layer or rewrite from scratch.

Read only what is needed for this task: `##### Takeaway D` comments and example in `0_Implementation_notes.md`, the updated ERD (`cards.account_id` removed), current `transformations_dbt/models/staging/*` files, `transformations_dbt/dbt_project.yml`, `transformations_dbt/packages.yml`, and the AutomateDV docs for the stage macro. Use dbt/agent skills in `transformations_dbt/.agents` if available.

Create an implementation plan ONLY to address the comments in `##### Takeaway D`. Do NOT create/modify files or run dbt/Snowflake commands yet - I will review and approve the plan first.

Scope:
0. Pre-setup:
   - `transformations_dbt/dbt_project.yml`: add `raw_vault` block (`+materialized: incremental`, `+schema: raw_vault`, tags for `hubs`, `links`, `sats`, `t_links`); keep existing staging config.
   - Create macro `generate_schema_name` (same as MAKSIM notes) so custom schema names are used as-is (`staging`, `raw_vault`, ...) without `DEV_` prefix.
   - dbt profile file `C:\Users\Maksim\.dbt\profiles.yml`, profile `transformations_dbt`: change `outputs.dev.threads: 1` -> `4`; optionally add `client_session_keep_alive: False` under `dev` and `prod`; do not change account/user/private_key/role/database/schema/warehouse.
   - Snowflake SQL: `ALTER WAREHOUSE COMPUTE_WH SET AUTO_SUSPEND = 300;` (warehouse already X-Small) - why: shuts down idle warehouse to save credits.
1. Update all 10 staging models `models/staging/stg_*.sql` to use `automate_dv.stage(...)` metadata style per AutomateDV docs (per-model YAML string + `fromyaml` + `metadata_dict` + `automate_dv.stage(...)`):
   - Preserve the original model SQL as a comment block at the top of every `stg_*.sql` file:
     `{# ORIGINAL SQL CODE ... <original select ...> #}`
   - Do NOT drop or rename original source columns. Keep all original columns in the original SELECT order; only add the minimum Data Vault columns: HKs, hashdiff, `RECORD_SOURCE`, `LOAD_DATE` and parsed date columns.
   - Date columns: keep the original TEXT date column unchanged. Add a separate derived date column with suffix `_DT` using `TRY_CAST`, e.g. `OPENED_DATE_DT: "TRY_CAST(OPENED_DATE AS DATE)"`. Never override the original date column; bad date text becomes NULL in `*_DT` instead of failing.
   - `source_model` maps to `source('raw', '<table>')`.
   - `hashed_columns`: own primary key hash first (`ACCOUNT_HK: ACCOUNT_ID` - main grain), then FK-like hash keys to other tables per updated ERD (e.g. `CUSTOMER_HK`, `BRANCH_HK`), then satellite `*_HASHDIFF` (`is_hashdiff: true` + payload columns). Keep `cards.account_id` excluded.
   - hashdiff `columns:` list: use the exact original SELECT column list in the original order (no drops - include PK and original text date column). Do not include technical/hash columns.
   - `derived_columns` order: all `*_DT` transformed columns first, then technical vault columns last: `RECORD_SOURCE: "!BANK_RAW.<TABLE>"`, `LOAD_DATE: "CURRENT_TIMESTAMP()"`.
   - Keep existing `_staging.yml` descriptions/tests; add tests for hash keys and `not_null` on `*_DT` date columns where useful.
2. Validation gate: `dbt run --select staging` + `dbt test --select staging`; confirm all models/tests pass and old columns are still present.
3. Do not create Raw Vault models yet (raw_vault block/macro pre-setup only).

Plan format:
- Simple concise table: Step | Artifact | What to do | Tests | Status
- Status tags: `[ ] Not started`, `[~] In progress`, `[x] Done`, `[!] Blocked`
- Small-batch execution after approval: one file/model at a time, update status after each verified step.

Constraints:
- Plan only now; stop and wait for my explicit approval.
- Do not delete or edit `##### Takeaway E`.
- Record the plan in `0_Implementation_notes.md` under `3.2.7 Findings` (short and concise; do not rewrite unrelated sections).
```

#### 3.2.7 Findings

Plan (pending approval). Continuous development: update existing `models/staging/stg_*.sql` in place to `automate_dv.stage(...)`; no duplicate stage layer; no Raw Vault models yet.

| Step | Artifact | What to do | Tests | Status |
|---|---|---|---|---|
| 1 | `transformations_dbt/dbt_project.yml` | add `raw_vault` block (`+materialized: incremental`, `+schema: raw_vault`, tags `hubs`/`links`/`sats`/`t_links`) | `dbt parse` | [x] Done |
| 2 | `transformations_dbt/macros/generate_schema_name.sql` | create macro (like MAKSIM notes) so custom schema names are used as-is (`staging`, `raw_vault`, ...) without `DEV_` prefix; cleanup old schema: `DROP SCHEMA IF EXISTS BANK_DEV.DEV_STAGING CASCADE;` (run manually) | `dbt parse` | [x] Done |
| 3 | `C:\Users\Maksim\.dbt\profiles.yml` | profile `transformations_dbt`: `outputs.dev.threads: 1` -> `4`; optionally add `client_session_keep_alive: False` under `dev` + `prod`; keep connection fields | `dbt debug` | [x] Done |
| 4 | Snowflake (SQL) | run `ALTER WAREHOUSE COMPUTE_WH SET AUTO_SUSPEND = 300;` | warehouse auto-suspend = 300 | [x] Done |
| 5 | `models/staging/stg_branches.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `BRANCH_HK: BRANCH_ID`; `BRANCH_HASHDIFF` columns = original SELECT order (`BRANCH_ID, BRANCH_NAME, CITY, STATE, OPENED_DATE, IFSC_CODE`); `OPENED_DATE` stays TEXT + add `OPENED_DATE_DT: TRY_CAST(OPENED_DATE AS DATE)`; `RECORD_SOURCE` + `LOAD_DATE` last | existing tests + HK unique/not_null | [x] Done |
| 6 | `models/staging/stg_customers.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `CUSTOMER_HK: CUSTOMER_ID`; `CUSTOMER_HASHDIFF` = original SELECT order; `DATE_OF_BIRTH`, `JOIN_DATE` stay TEXT + add `*_DT` via `TRY_CAST`; technical cols last | existing tests + HK unique/not_null | [x] Done |
| 7 | `models/staging/stg_accounts.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `ACCOUNT_HK: ACCOUNT_ID`, `CUSTOMER_HK`, `BRANCH_HK`; `ACCOUNT_HASHDIFF` = original SELECT order; `OPEN_DATE` stays TEXT + add `OPEN_DATE_DT` via `TRY_CAST`; technical cols last | existing tests + HK tests | [x] Done |
| 8 | `models/staging/stg_employees.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `EMPLOYEE_HK: EMPLOYEE_ID`, `BRANCH_HK`; `EMPLOYEE_HASHDIFF` = original SELECT order; `HIRE_DATE` stays TEXT + add `HIRE_DATE_DT` via `TRY_CAST`; technical cols last | existing tests + HK tests | [x] Done |
| 9 | `models/staging/stg_cards.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `CARD_HK: CARD_ID`, `CUSTOMER_HK`; excludes `account_id`; `CARD_HASHDIFF` = original SELECT order; `ISSUE_DATE`, `EXPIRY_DATE` stay TEXT + add `*_DT` via `TRY_CAST`; technical cols last | existing tests + HK tests | [x] Done |
| 10 | `models/staging/stg_loans.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `LOAN_HK: LOAN_ID`, `CUSTOMER_HK`, `BRANCH_HK`; `LOAN_HASHDIFF` = original SELECT order; `START_DATE` stays TEXT + add `START_DATE_DT` via `TRY_CAST`; technical cols last | existing tests + HK tests | [x] Done |
| 11 | `models/staging/stg_transactions.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `TRANSACTION_HK: TRANSACTION_ID`, `ACCOUNT_HK`; `TRANSACTION_HASHDIFF` = original SELECT order; `TXN_DATE` stays TEXT + add `TXN_DATE_DT` via `TRY_CAST`; technical cols last | existing tests + HK tests | [x] Done |
| 12 | `models/staging/stg_loan_payments.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `PAYMENT_HK: PAYMENT_ID`, `LOAN_HK`; `PAYMENT_HASHDIFF` = original SELECT order; `PAYMENT_DATE` stays TEXT + add `PAYMENT_DATE_DT` via `TRY_CAST`; technical cols last | existing tests + HK tests | [x] Done |
| 13 | `models/staging/stg_card_transactions.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `CARD_TXN_HK: CARD_TXN_ID`, `CARD_HK`; `CARD_TXN_HASHDIFF` = original SELECT order; `TXN_DATE` stays TEXT + add `TXN_DATE_DT` via `TRY_CAST`; technical cols last | existing tests + HK tests | [x] Done |
| 14 | `models/staging/stg_support_tickets.sql` | `automate_dv.stage`; keep ORIGINAL SQL comment; `TICKET_HK: TICKET_ID`, `CUSTOMER_HK`; `TICKET_HASHDIFF` = original SELECT order; `DATE_OPENED`, `DATE_RESOLVED` stay TEXT + add `*_DT` via `TRY_CAST`; technical cols last | existing tests + HK tests | [x] Done |
| 15 | `models/staging/_staging.yml` | update/add descriptions + `unique`/`not_null` tests for own HKs; add `not_null` on all `*_DT` date columns; keep existing PK/FK tests (do not test `cards.account_id`) | `dbt parse` | [x] Done |
| 16 | Validation gate | `dbt run --select staging` + `dbt test --select staging`; confirm schema `staging` (via macro) and old columns/types still present | all models + tests pass | [x] Done |

Notes: `hashed_columns` order = own HK first, FK-like HKs next, hashdiff last. `derived_columns` order = `*_DT` columns first (TRY_CAST), then `RECORD_SOURCE: "!BANK_RAW.<TABLE>"`, `LOAD_DATE: "CURRENT_TIMESTAMP()"`; original date TEXT columns stay unchanged. Every model keeps the original SQL code comment block. Status: steps 1-16 `[x] Done`. All 10 staging views rebuilt in `BANK_DEV.STAGING` with `automate_dv.stage`, original SQL comments, original columns preserved, `*_DT` parsed dates via TRY_CAST, HK/hashdiff/RECORD_SOURCE/LOAD_DATE added; `cards.account_id` excluded. `dbt run --select staging`: 10/10 success; `dbt test --select staging`: 73/73 tests passed. Ready for Raw Vault (Takeaway E).



##### Takeaway E


- Next step is
`create a Data Vault with Hubs, Links, Satellites and Transactional Links using AutomateDV and pre-written models`
as per: https://automate-dv.readthedocs.io/en/latest/worked_example/

- incremental materialization to be used as per: https://automate-dv.readthedocs.io/en/latest/best_practises/materialisations/

- use previous Data Flow diagram as source of truth for Raw Vault:
**2. Data is loaded into hubs, links, and satellites exactly as received, with technical metadata (load date, source). No business rules are applied at this stage..**

- Create Data Model showing Hubs, Links, Sitelites and explain why. Entities list needed, then proposes HUBs, only after that links, and last one are sitelites



#### 3.2.8 Model data 3 - Raw Vault 

Ask AI Agent:

```text
This is continuous development. Staging is complete in `transformations_dbt/models/staging/` (10 AutomateDV stage views, 73/73 tests pass in `BANK_DEV.STAGING`). `dbt_project.yml` already has `raw_vault` (incremental, schema `raw_vault`, tags `hubs`/`links`/`sats`/`t_links`) and `generate_schema_name` macro exists.

Read only what is needed: `##### Takeaway E` in `0_Implementation_notes.md`, the updated ERD (`cards.account_id` removed), current `transformations_dbt/models/staging/*` files and `_staging.yml`, `dbt_project.yml`, and AutomateDV docs for hub/link/sat/t_link.

Objective: create an implementation plan ONLY for the Raw Vault and record deliverables in `0_Implementation_notes.md` under `#### 3.2.9 Findings

Plan (pending approval). Deliverables 1-6 for Raw Vault from updated ERD + current staging (`BANK_DEV.STAGING`).
```




##### Deliverable 1 - Entities

| Entity | Raw data source | Why | Vault type |
|---|---|---|---|
| branch | `raw.branches` (`data/branches.csv`) | "Have the same meaning and grain throughout the business" | Hub |
| customer | `raw.customers` (`data/customers.csv`) | "Have the same meaning and grain throughout the business" | Hub |
| account | `raw.accounts` (`data/accounts.csv`) | "Have the same meaning and grain throughout the business" | Hub |
| employee | `raw.employees` (`data/employees.csv`) | "Have the same meaning and grain throughout the business" | Hub |
| card | `raw.cards` (`data/cards.csv`) | Are immutable or changes are rare | Hub |
| loan | `raw.loans` (`data/loans.csv`) | "Have the same meaning and grain throughout the business"  | Hub |
| support_ticket | `raw.support_tickets` (`data/support_tickets.csv`) | "Transactional links do not store change history; Transactional links contain references to hubs like a regular link but can also contain descriptive and measurable attributes; they are comparable to fact tables and are commonly used as the basis for a fact." | Transactional Link |
| transaction | `raw.transactions` (`data/transactions.csv`) | "Transactional links do not store change history; Transactional links contain references to hubs like a regular link but can also contain descriptive and measurable attributes; they are comparable to fact tables and are commonly used as the basis for a fact." | Transactional Link |
| card_transaction | `raw.card_transactions` (`data/card_transactions.csv`) | "Transactional links do not store change history; Transactional links contain references to hubs like a regular link but can also contain descriptive and measurable attributes; they are comparable to fact tables and are commonly used as the basis for a fact." | Transactional Link |
| loan_payment | `raw.loan_payments` (`data/loan_payments.csv`) | "Transactional links do not store change history; Transactional links contain references to hubs like a regular link but can also contain descriptive and measurable attributes; they are comparable to fact tables and are commonly used as the basis for a fact." | Transactional Link |

**Definition - Hub (`hub`)** (source: https://automate-dv.readthedocs.io/en/latest/tutorial/tut_hubs/):
"Hubs are one of the core building blocks of a Data Vault. Hubs record a unique list of all business keys for a single entity. For example, a Hub may contain a list of all Customer IDs in the business."

**Definition - Transactional Link (`t_link`)** (source: https://automate-dv.readthedocs.io/en/latest/tutorial/tut_nh_links/):
"Also known as non-historized or no-history Links, Transactional Links record the transaction or 'event' components of their referenced Hub tables. They allow us to model the more granular relationships between entities. Some prime examples are purchases, flights or emails; there is a record in the table for every event or transaction between the entities instead of just one record per relation."


**Definition - Hub (`hub`)** (source: https://docs.agiledataengine.com/docs/hub):
"Data Vault hubs are unique lists of business keys which:
- Have the same meaning and grain throughout the business
- Bind data to business processes
- Are immutable or changes are rare
- Should be understandable to humans"

**Definition - Transactional link** (source: https://docs.agiledataengine.com/docs/transactional-link):
"Transactional links are used for storing non-historized transaction or event data.
- Transactional links do not store change history. Transactions or events stored to a transactional link should not receive changes.
- The primary key (dv_id) is hashed from a unique business identifier for the transaction or event.
- Transactional links contain references to hubs like a regular link but can also contain descriptive and measurable attributes; they are comparable to fact tables and are commonly used as the basis for a fact.
- A transactional link has performance benefits over a hub + satellite + link combination especially when the data volume is high as fewer joins are required when loading data from the Data Vault to the publish zone."

##### Deliverable 2 - Hubs

Folder: `models/raw_vault/hubs/`

Files: `hub_branches.sql`, `hub_customers.sql`, `hub_accounts.sql`, `hub_employees.sql`, `hub_cards.sql`, `hub_loans.sql`

Why: one hub per business entity from Deliverable 1 (`branch`, `customer`, `account`, `employee`, `card`, `loan`) to store unique business keys + hash key + first load metadata (`BRANCH_HK/BRANCH_ID`, `CUSTOMER_HK/CUSTOMER_ID`, `ACCOUNT_HK/ACCOUNT_ID`, `EMPLOYEE_HK/EMPLOYEE_ID`, `CARD_HK/CARD_ID`, `LOAN_HK/LOAN_ID`). Source model = matching `stg_*`. `support_ticket` is not a hub - it is a Transactional Link per Deliverable 1.

##### Deliverable 3 - Links and Transactional Links

Folder `models/raw_vault/links/`:
- `link_account_customer.sql` (`stg_accounts`): `LINK_ACCOUNT_CUSTOMER_HK`, FK `ACCOUNT_HK` + `CUSTOMER_HK`
- `link_account_branch.sql` (`stg_accounts`): `LINK_ACCOUNT_BRANCH_HK`, FK `ACCOUNT_HK` + `BRANCH_HK`
- `link_card_customer.sql` (`stg_cards`): `LINK_CARD_CUSTOMER_HK`, FK `CARD_HK` + `CUSTOMER_HK`
- `link_employee_branch.sql` (`stg_employees`): `LINK_EMPLOYEE_BRANCH_HK`, FK `EMPLOYEE_HK` + `BRANCH_HK`
- `link_loan_branch.sql` (`stg_loans`): `LINK_LOAN_BRANCH_HK`, FK `LOAN_HK` + `BRANCH_HK`
- `link_loan_customer.sql` (`stg_loans`): `LINK_LOAN_CUSTOMER_HK`, FK `LOAN_HK` + `CUSTOMER_HK`

Why: record relationships between the 6 hubs exactly as in updated ERD. No link for `cards.account_id`, customer-branch or loan-account. `support_ticket` is not a hub -> no `link_support_ticket_customer`.

Folder `models/raw_vault/t_links/`:
- `t_link_transactions.sql` (`stg_transactions`): PK `TRANSACTION_HK`, FK `ACCOUNT_HK`, payload = original columns per `TRANSACTION_HASHDIFF`
- `t_link_card_transactions.sql` (`stg_card_transactions`): PK `CARD_TXN_HK`, FK `CARD_HK`, payload = original columns per `CARD_TXN_HASHDIFF`
- `t_link_loan_payments.sql` (`stg_loan_payments`): PK `PAYMENT_HK`, FK `LOAN_HK`, payload = original columns per `PAYMENT_HASHDIFF`
- `t_link_support_tickets.sql` (`stg_support_tickets`): PK `TICKET_HK`, FK `CUSTOMER_HK`, payload = original columns per `TICKET_HASHDIFF`

Why: these 4 are insert-only transaction events (no update history needed), so transactional link stores FK + event payload directly; no hub/sat for them.

##### Deliverable 4 - Satellites

Folder: `models/raw_vault/sats/`

Files: `sat_branches.sql`, `sat_customers.sql`, `sat_accounts.sql`, `sat_employees.sql`, `sat_cards.sql`, `sat_loans.sql`

Why: track changing descriptive attributes of the 6 hubs from Deliverable 2 (PK = hub `*_HK`, `src_hashdiff` = stage `*_HASHDIFF`, payload = same original columns as hashdiff). No satellites for `transactions`, `card_transactions`, `loan_payments`, `support_tickets` - they are Transactional Links and their attributes live on their t_links (confirm if history needed later, then add satellites).

##### Deliverable 5 - Data flow diagram

```mermaid
flowchart LR
    subgraph RAW[BANK_PROD.RAW]
        r_branches[branches]
        r_customers[customers]
        r_accounts[accounts]
        r_employees[employees]
        r_cards[cards]
        r_loans[loans]
        r_support_tickets[support_tickets]
        r_transactions[transactions]
        r_card_transactions[card_transactions]
        r_loan_payments[loan_payments]
    end

    subgraph STG[BANK_DEV.STAGING]
        stg_branches[stg_branches]
        stg_customers[stg_customers]
        stg_accounts[stg_accounts]
        stg_employees[stg_employees]
        stg_cards[stg_cards]
        stg_loans[stg_loans]
        stg_support_tickets[stg_support_tickets]
        stg_transactions[stg_transactions]
        stg_card_transactions[stg_card_transactions]
        stg_loan_payments[stg_loan_payments]
    end

    subgraph HUBS[raw_vault/hubs]
        hub_branches[hub_branches<br/>BRANCH_HK]
        hub_customers[hub_customers<br/>CUSTOMER_HK]
        hub_accounts[hub_accounts<br/>ACCOUNT_HK]
        hub_employees[hub_employees<br/>EMPLOYEE_HK]
        hub_cards[hub_cards<br/>CARD_HK]
        hub_loans[hub_loans<br/>LOAN_HK]
    end

    subgraph LINKS[raw_vault/links]
        link_account_customer[link_account_customer]
        link_account_branch[link_account_branch]
        link_card_customer[link_card_customer]
        link_employee_branch[link_employee_branch]
        link_loan_branch[link_loan_branch]
        link_loan_customer[link_loan_customer]
    end

    subgraph TLINKS[raw_vault/t_links]
        t_link_transactions[t_link_transactions<br/>TRANSACTION_HK]
        t_link_card_transactions[t_link_card_transactions<br/>CARD_TXN_HK]
        t_link_loan_payments[t_link_loan_payments<br/>PAYMENT_HK]
        t_link_support_tickets[t_link_support_tickets<br/>TICKET_HK]
    end

    subgraph SATS[raw_vault/sats]
        sat_branches[sat_branches]
        sat_customers[sat_customers]
        sat_accounts[sat_accounts]
        sat_employees[sat_employees]
        sat_cards[sat_cards]
        sat_loans[sat_loans]
    end

    r_branches --> stg_branches --> hub_branches
    r_customers --> stg_customers --> hub_customers
    r_accounts --> stg_accounts --> hub_accounts
    r_employees --> stg_employees --> hub_employees
    r_cards --> stg_cards --> hub_cards
    r_loans --> stg_loans --> hub_loans
    r_support_tickets --> stg_support_tickets --> t_link_support_tickets
    r_transactions --> stg_transactions --> t_link_transactions
    r_card_transactions --> stg_card_transactions --> t_link_card_transactions
    r_loan_payments --> stg_loan_payments --> t_link_loan_payments

    hub_branches -.-> sat_branches
    hub_customers -.-> sat_customers
    hub_accounts -.-> sat_accounts
    hub_employees -.-> sat_employees
    hub_cards -.-> sat_cards
    hub_loans -.-> sat_loans

    stg_accounts --> link_account_customer
    stg_accounts --> link_account_branch
    stg_cards --> link_card_customer
    stg_employees --> link_employee_branch
    stg_loans --> link_loan_branch
    stg_loans --> link_loan_customer

    t_link_transactions -.->|ACCOUNT_HK| hub_accounts
    t_link_card_transactions -.->|CARD_HK| hub_cards
    t_link_loan_payments -.->|LOAN_HK| hub_loans
    t_link_support_tickets -.->|CUSTOMER_HK| hub_customers
```

ERD - Full Raw Vault (Hubs, Links, Transactional Links and Satellites in one view):

```mermaid
flowchart LR
    LINK_ACCOUNT_BRANCH[LINK_ACCOUNT_BRANCH]
    LINK_EMPLOYEE_BRANCH[LINK_EMPLOYEE_BRANCH]
    LINK_LOAN_BRANCH[LINK_LOAN_BRANCH]
    LINK_ACCOUNT_CUSTOMER[LINK_ACCOUNT_CUSTOMER]
    LINK_CARD_CUSTOMER[LINK_CARD_CUSTOMER]
    LINK_LOAN_CUSTOMER[LINK_LOAN_CUSTOMER]

    subgraph TLINKS[raw_vault/t_links]
        T_LINK_TRANSACTIONS[T_LINK_TRANSACTIONS]
        T_LINK_CARD_TRANSACTIONS[T_LINK_CARD_TRANSACTIONS]
        T_LINK_LOAN_PAYMENTS[T_LINK_LOAN_PAYMENTS]
        T_LINK_SUPPORT_TICKETS[T_LINK_SUPPORT_TICKETS]
    end

    subgraph SATS[raw_vault/sats]
        SAT_BRANCHES[SAT_BRANCHES]
        SAT_CUSTOMERS[SAT_CUSTOMERS]
        SAT_ACCOUNTS[SAT_ACCOUNTS]
        SAT_EMPLOYEES[SAT_EMPLOYEES]
        SAT_CARDS[SAT_CARDS]
        SAT_LOANS[SAT_LOANS]
    end

    HUB_BRANCHES[HUB_BRANCHES]
    HUB_EMPLOYEES[HUB_EMPLOYEES]
    HUB_LOANS[HUB_LOANS]
    HUB_CUSTOMERS[HUB_CUSTOMERS]
    HUB_ACCOUNTS[HUB_ACCOUNTS]
    HUB_CARDS[HUB_CARDS]

    LINK_ACCOUNT_BRANCH -->|ACCOUNT_HK| HUB_ACCOUNTS
    LINK_ACCOUNT_BRANCH -->|BRANCH_HK| HUB_BRANCHES
    LINK_EMPLOYEE_BRANCH -->|EMPLOYEE_HK| HUB_EMPLOYEES
    LINK_EMPLOYEE_BRANCH -->|BRANCH_HK| HUB_BRANCHES
    LINK_LOAN_BRANCH -->|LOAN_HK| HUB_LOANS
    LINK_LOAN_BRANCH -->|BRANCH_HK| HUB_BRANCHES
    LINK_ACCOUNT_CUSTOMER -->|ACCOUNT_HK| HUB_ACCOUNTS
    LINK_ACCOUNT_CUSTOMER -->|CUSTOMER_HK| HUB_CUSTOMERS
    LINK_CARD_CUSTOMER -->|CARD_HK| HUB_CARDS
    LINK_CARD_CUSTOMER -->|CUSTOMER_HK| HUB_CUSTOMERS
    LINK_LOAN_CUSTOMER -->|LOAN_HK| HUB_LOANS
    LINK_LOAN_CUSTOMER -->|CUSTOMER_HK| HUB_CUSTOMERS

    T_LINK_TRANSACTIONS -->|ACCOUNT_HK| HUB_ACCOUNTS
    T_LINK_CARD_TRANSACTIONS -->|CARD_HK| HUB_CARDS
    T_LINK_LOAN_PAYMENTS -->|LOAN_HK| HUB_LOANS
    T_LINK_SUPPORT_TICKETS -->|CUSTOMER_HK| HUB_CUSTOMERS

    HUB_BRANCHES -->|BRANCH_HK| SAT_BRANCHES
    HUB_CUSTOMERS -->|CUSTOMER_HK| SAT_CUSTOMERS
    HUB_ACCOUNTS -->|ACCOUNT_HK| SAT_ACCOUNTS
    HUB_EMPLOYEES -->|EMPLOYEE_HK| SAT_EMPLOYEES
    HUB_CARDS -->|CARD_HK| SAT_CARDS
    HUB_LOANS -->|LOAN_HK| SAT_LOANS

    classDef tlink fill:#d9fdd3,stroke:#4caf50;
    class T_LINK_TRANSACTIONS,T_LINK_CARD_TRANSACTIONS,T_LINK_LOAN_PAYMENTS,T_LINK_SUPPORT_TICKETS tlink;
    classDef hub fill:#fff9c4,stroke:#fbc02d;
    class HUB_BRANCHES,HUB_CUSTOMERS,HUB_ACCOUNTS,HUB_EMPLOYEES,HUB_CARDS,HUB_LOANS hub;
```

Key columns: hubs = `*_HK` PK, `*_ID` business key, `LOAD_DATE`; links = `LINK_*_HK` PK + two FK `*_HK`; t_links = `*_HK` PK + one FK `*_HK` + `EFFECTIVE_FROM`/`LOAD_DATE`; satellites = `*_HK` + `LOAD_DATE` PK + `*_HASHDIFF` + `EFFECTIVE_FROM`.

##### Deliverable 6 - Implementation plan

Staging prep first: before building the vault we add the missing columns AutomateDV needs.

- Add `EFFECTIVE_FROM` to all 10 staging models from the parsed business date (`branches OPENED_DATE_DT`, `customers JOIN_DATE_DT`, `accounts OPEN_DATE_DT`, `employees HIRE_DATE_DT`, `cards ISSUE_DATE_DT`, `loans START_DATE_DT`, `transactions TXN_DATE_DT`, `loan_payments PAYMENT_DATE_DT`, `card_transactions TXN_DATE_DT`, `support_tickets DATE_OPENED_DT`).
- Why we need `EFFECTIVE_FROM` (AutomateDV tut_nh_links): it is the **business effective date** of the record/event - "the business effective date of a transaction record" (for a transaction, usually the date the transaction happened). It is different from `LOAD_DATE`: `LOAD_DATE` = when the record was loaded, `EFFECTIVE_FROM` = when it actually happened in the real world; having both lets us ask "what did we know when" vs "what happened when". AutomateDV `sat`/`t_link` macros need `src_eff` (source effective date), so the column must exist in staging.
- Add the link hash keys (`LINK_*_HK`) to the 4 models that need them (`accounts`, `cards`, `employees`, `loans`) because the link models use them as `src_pk`.

| Phase | Step | Artifact | What to do | Tests | Status |
|---|---|---|---|---|---|
| Phase 1 - Staging prep | 1 | `stg_accounts.sql` + `_staging.yml` | add `EFFECTIVE_FROM` + `LINK_ACCOUNT_CUSTOMER_HK`, `LINK_ACCOUNT_BRANCH_HK` | existing + unique/not_null new link HKs | [x] Done |
| Phase 1 - Staging prep | 2 | `stg_cards.sql` + `_staging.yml` | add `EFFECTIVE_FROM` + `LINK_CARD_CUSTOMER_HK` | existing + link HK tests | [x] Done |
| Phase 1 - Staging prep | 3 | `stg_employees.sql` + `_staging.yml` | add `EFFECTIVE_FROM` + `LINK_EMPLOYEE_BRANCH_HK` | existing + link HK tests | [x] Done |
| Phase 1 - Staging prep | 4 | `stg_loans.sql` + `_staging.yml` | add `EFFECTIVE_FROM` + `LINK_LOAN_BRANCH_HK`, `LINK_LOAN_CUSTOMER_HK` | existing + link HK tests | [x] Done |
| Phase 1 - Staging prep | 5 | `stg_support_tickets.sql` + `_staging.yml` | add `EFFECTIVE_FROM` | existing tests | [x] Done |
| Phase 1 - Staging prep | 6 | `stg_branches.sql` + `_staging.yml` | add `EFFECTIVE_FROM` | existing tests | [x] Done |
| Phase 1 - Staging prep | 7 | `stg_customers.sql` + `_staging.yml` | add `EFFECTIVE_FROM` | existing tests | [x] Done |
| Phase 1 - Staging prep | 8 | `stg_transactions.sql` + `_staging.yml` | add `EFFECTIVE_FROM` | existing tests | [x] Done |
| Phase 1 - Staging prep | 9 | `stg_loan_payments.sql` + `_staging.yml` | add `EFFECTIVE_FROM` | existing tests | [x] Done |
| Phase 1 - Staging prep | 10 | `stg_card_transactions.sql` + `_staging.yml` | add `EFFECTIVE_FROM` | existing tests | [x] Done |
| Phase 1 - Staging prep | 11 | Validation gate - staging | `dbt run --select staging` + `dbt test --select staging` | all pass | [x] Done |
| Phase 2 - Hubs | 12 | `hubs/hub_branches.sql` + `_raw_vault.yml` | `automate_dv.hub` from `stg_branches` | HK unique/not_null, BK not_null | [x] Done |
| Phase 2 - Hubs | 13 | `hubs/hub_customers.sql` + `_raw_vault.yml` | `automate_dv.hub` from `stg_customers` | HK unique/not_null, BK not_null | [x] Done |
| Phase 2 - Hubs | 14 | `hubs/hub_accounts.sql` + `_raw_vault.yml` | `automate_dv.hub` from `stg_accounts` | HK unique/not_null, BK not_null | [x] Done |
| Phase 2 - Hubs | 15 | `hubs/hub_employees.sql` + `_raw_vault.yml` | `automate_dv.hub` from `stg_employees` | HK unique/not_null, BK not_null | [x] Done |
| Phase 2 - Hubs | 16 | `hubs/hub_cards.sql` + `_raw_vault.yml` | `automate_dv.hub` from `stg_cards` | HK unique/not_null, BK not_null | [x] Done |
| Phase 2 - Hubs | 17 | `hubs/hub_loans.sql` + `_raw_vault.yml` | `automate_dv.hub` from `stg_loans` | HK unique/not_null, BK not_null | [x] Done |
| Phase 3 - Links | 18 | `links/link_account_customer.sql` + `_raw_vault.yml` | `automate_dv.link` from `stg_accounts` | PK unique/not_null | [x] Done |
| Phase 3 - Links | 19 | `links/link_account_branch.sql` + `_raw_vault.yml` | `automate_dv.link` from `stg_accounts` | PK unique/not_null | [x] Done |
| Phase 3 - Links | 20 | `links/link_card_customer.sql` + `_raw_vault.yml` | `automate_dv.link` from `stg_cards` | PK unique/not_null | [x] Done |
| Phase 3 - Links | 21 | `links/link_employee_branch.sql` + `_raw_vault.yml` | `automate_dv.link` from `stg_employees` | PK unique/not_null | [x] Done |
| Phase 3 - Links | 22 | `links/link_loan_branch.sql` + `_raw_vault.yml` | `automate_dv.link` from `stg_loans` | PK unique/not_null | [x] Done |
| Phase 3 - Links | 23 | `links/link_loan_customer.sql` + `_raw_vault.yml` | `automate_dv.link` from `stg_loans` | PK unique/not_null | [x] Done |
| Phase 4 - Transactional Links | 24 | `t_links/t_link_transactions.sql` + `_raw_vault.yml` | `automate_dv.nh_link` from `stg_transactions` | PK unique/not_null | [x] Done |
| Phase 4 - Transactional Links | 25 | `t_links/t_link_card_transactions.sql` + `_raw_vault.yml` | `automate_dv.nh_link` from `stg_card_transactions` | PK unique/not_null | [x] Done |
| Phase 4 - Transactional Links | 26 | `t_links/t_link_loan_payments.sql` + `_raw_vault.yml` | `automate_dv.nh_link` from `stg_loan_payments` | PK unique/not_null | [x] Done |
| Phase 4 - Transactional Links | 27 | `t_links/t_link_support_tickets.sql` + `_raw_vault.yml` | `automate_dv.nh_link` from `stg_support_tickets` | PK unique/not_null | [x] Done |
| Phase 5 - Satellites | 28 | `sats/sat_branches.sql` + `_raw_vault.yml` | `automate_dv.sat` from `stg_branches` | HK not_null, relationship -> hub_branches | [x] Done |
| Phase 5 - Satellites | 29 | `sats/sat_customers.sql` + `_raw_vault.yml` | `automate_dv.sat` from `stg_customers` | HK not_null, relationship -> hub_customers | [x] Done |
| Phase 5 - Satellites | 30 | `sats/sat_accounts.sql` + `_raw_vault.yml` | `automate_dv.sat` from `stg_accounts` | HK not_null, relationship -> hub_accounts | [x] Done |
| Phase 5 - Satellites | 31 | `sats/sat_employees.sql` + `_raw_vault.yml` | `automate_dv.sat` from `stg_employees` | HK not_null, relationship -> hub_employees | [x] Done |
| Phase 5 - Satellites | 32 | `sats/sat_cards.sql` + `_raw_vault.yml` | `automate_dv.sat` from `stg_cards` | HK not_null, relationship -> hub_cards | [x] Done |
| Phase 5 - Satellites | 33 | `sats/sat_loans.sql` + `_raw_vault.yml` | `automate_dv.sat` from `stg_loans` | HK not_null, relationship -> hub_loans | [x] Done |
| Phase 6 - Raw Vault validation | 34 | Validation gate - raw_vault | `dbt run --select raw_vault` + `dbt test --select raw_vault` | all pass | [ ] Not started |

Notes: all vault models incremental (config already set); metadata keys = `LOAD_DATE` src_ldts, `RECORD_SOURCE` src_source, `*_HK` src_pk/src_fk, `*_HASHDIFF` src_hashdiff, `EFFECTIVE_FROM` src_eff; sat payload = original columns per stage hashdiff. Status: Phase 1 steps 1-11 `[x] Done` (staging views rebuilt: 10/10 success; `dbt test --select staging`: 85/85 pass; `EFFECTIVE_FROM` added to all 10, link HKs + tests added to 4); Phase 2-6 steps 12-34 `[ ] Not started`. Waiting for approval for Phase 2.


##### Takeaway F

- skip creation of Business Vault and proceedw with creation simpl mart model usinf Dimensional Modeling technique
- intermediate folder will be used for necessary join logic implementation+testing and mart fodler for final exposure for consumption
- primary objective will be building "Customer 360 Mart" showing list of accounts, current balance for each account, monthly card transactions and spending, number of loans and theire average duration, number of supporting tickets opened for each customer

- it should be table design created
- it should be logical model created
- proposal needed for creating sql models


#### 3.2.10 Model data 4 - marts

Ask AI Agent:

```text
This is continuous development. Raw Vault is built and tested in `transformations_dbt/models/raw_vault/` (6 hubs, 6 links, 4 t_links, 6 satellites; 50/50 raw_vault tests pass in `BANK_DEV.raw_vault`). Staging is in `transformations_dbt/models/staging/`. `dbt_project.yml` already has `intermediate` (view, schema `intermediate`) and `marts` (table, schema `marts`). Skip Business Vault.

Read only what is needed: `##### Takeaway F` in `0_Implementation_notes.md`, current `transformations_dbt/models/raw_vault/**` SQL/models (actual columns, keys, payload, effective dates), staging models where helpful, `_raw_vault.yml`, and `dbt_project.yml`.

Objective: produce deliverables ONLY (plan/proposal) for the Customer 360 mart layer using Dimensional Modeling, recorded in `0_Implementation_notes.md` under `#### 3.2.11 Findings`. Do NOT create/modify files or run dbt/Snowflake commands yet - wait for my approval.

Customer 360 mart primary objective: per customer show
- list of accounts and current balance for each account
- monthly card transactions and spending
- number of loans and their average duration
- number of support tickets opened for each customer

Required deliverables (in this order):
1. Table design: grain, table(s), column names + data types, metric definitions/formulas, and source raw vault models/keys for each metric (accounts/current balance, monthly card transactions/spending, loans count + avg duration, support tickets count). Use latest satellite record per hub key where history exists (avoid fan-out), and use raw vault date fields (e.g. `EFFECTIVE_FROM`) for monthly grouping where payload dates are TEXT. Decide and state how "monthly card transactions and spending" is represented (per customer per month vs summary) and how customer without cards/loans/tickets are handled.
2. Logical model: easy-to-read Mermaid dimensional model showing fact(s)/dimension(s) or final mart table, keys, relationships, and source raw vault lineage.
3. SQL model proposal: split `models/intermediate/` vs `models/marts/`:
   - `models/intermediate/` = views: all join logic, metric calculations/transforms and data quality tests live here; must pass all tests before marts expose the data.
   - `models/marts/` = tables: thin pass-through tables (simple `SELECT * FROM {{ ref('int_...') }}` only - no joins, no transformations/business logic) exposing the final intermediate outputs for consumption after all intermediate checks pass. Confirm this follows Data Vault/dbt layering (staging views -> raw vault incremental tables -> intermediate views with tests -> presentation marts tables).
   - list model files, materialization, source `ref()`s, grain, join logic, metric calculations, and YAML descriptions/tests. Minimal necessary models; no Business Vault.
4. Implementation plan: concise table `Phase | Step | Artifact | What to do | Tests | Status` (status tags `[ ] Not started`, `[~] In progress`, `[x] Done`, `[!] Blocked`), small-batch execution one model/file at a time after approval, phases for intermediate, marts, validation gate (`dbt run` + `dbt test`).

Constraints:
- Plan/deliverables only now - do not modify files or run dbt.
- Use raw vault as source (no direct raw/staging joins in marts; join logic in intermediate).
- Layering: all joins, business logic and data quality tests in `models/intermediate/` (views); `models/marts/` must be pass-through tables (materialization table, simple select from intermediate only) created/exposed only after intermediate-level data quality checks are complete.
- Keep `3.2.11 Findings` short and concise; do not edit Takeaway F or unrelated sections.
```

#### 3.2.11 Findings

Plan/proposal only (pending approval). Customer 360 mart using Dimensional Modeling; no Business Vault. Raw Vault source: `BANK_DEV.raw_vault` (6 hubs, 6 links, 4 t_links, 6 sats).

##### Deliverable 1 - Table design

Type map: hash keys = `BINARY`, ids/counts = `NUMBER`, amounts/balance/rates = `FLOAT`, dates = `DATE`, timestamps = `TIMESTAMP_LTZ`, text = `VARCHAR`.

**`dim_customers`** - grain: 1 row per customer (`CUSTOMER_HK` PK, `CUSTOMER_ID` BK)

| Column | Type | Key | Description |
|---|---|---|---|
| CUSTOMER_HK | BINARY | PK | Customer hash key |
| CUSTOMER_ID | NUMBER | BK | Customer business key |
| NAME | VARCHAR | | Customer name |
| GENDER | VARCHAR | | Customer gender |
| DATE_OF_BIRTH | DATE | | Date of birth (TRY_CAST from sat_customers text) |
| CITY | VARCHAR | | Customer city |
| STATE | VARCHAR | | Customer state |
| PHONE | VARCHAR | | Customer phone |
| EMAIL | VARCHAR | | Customer email |
| OCCUPATION | VARCHAR | | Customer occupation |
| ANNUAL_INCOME | NUMBER | | Customer annual income |
| JOIN_DATE | DATE | | Customer join date (TRY_CAST from sat_customers text) |
| CREDIT_SCORE | NUMBER | | Customer credit score |

Source: `hub_customers` + latest `sat_customers`.

Dimension type: **Type 1 (current values)** - latest satellite row per customer; full Type 2 change history stays in raw vault `sat_customers`.

**`dim_accounts`** - grain: 1 row per account (`ACCOUNT_HK` PK)

| Column | Type | Key | Description |
|---|---|---|---|
| ACCOUNT_HK | BINARY | PK | Account hash key |
| ACCOUNT_ID | NUMBER | BK | Account business key |
| CUSTOMER_HK | BINARY | FK | Customer hash key -> `dim_customers.CUSTOMER_HK` |
| ACCOUNT_TYPE | VARCHAR | | Account type |
| CURRENT_BALANCE | FLOAT | | Latest `BALANCE` from `sat_accounts` per `ACCOUNT_HK` |
| STATUS | VARCHAR | | Account status |
| OPEN_DATE | DATE | | Account open date |

Source: `hub_accounts` + latest `sat_accounts` + `link_account_customer`; shows account list + current balance per account.

Dimension type: **Type 1 (current values)** - latest balance/status per account; full Type 2 history stays in raw vault `sat_accounts`.

**`fct_customer_card_monthly`** - grain: 1 row per customer per month (`CUSTOMER_HK`, `MONTH_START` composite PK)

| Column | Type | Key | Description |
|---|---|---|---|
| CUSTOMER_HK | BINARY | PK, FK | Customer hash key -> `dim_customers.CUSTOMER_HK` |
| MONTH_START | DATE | PK | `DATE_TRUNC('month', EFFECTIVE_FROM)` from `t_link_card_transactions` |
| CARD_TRANSACTION_COUNT | NUMBER | | `COUNT(*)` card transactions in month |
| CARD_SPENDING_AMOUNT | FLOAT | | `SUM(AMOUNT)` card spending in month |

Source: `t_link_card_transactions` joined `link_card_customer` on `CARD_HK` -> `CUSTOMER_HK`; uses `EFFECTIVE_FROM` (DATE), not payload TEXT `TXN_DATE`.

Dimension type: **N/A - fact table** (monthly aggregated card transactions/spending per customer).

**`fct_customer_loan_summary`** - grain: 1 row per customer (`CUSTOMER_HK` PK)

| Column | Type | Key | Description |
|---|---|---|---|
| CUSTOMER_HK | BINARY | PK, FK | Customer hash key -> `dim_customers.CUSTOMER_HK` |
| LOANS_COUNT | NUMBER | | Number of loans per customer |
| AVG_LOAN_DURATION_MONTHS | FLOAT | | `AVG(TERM_MONTHS)` from latest `sat_loans` |

Source: `hub_loans` + latest `sat_loans` + `link_loan_customer`.

Dimension type: **N/A - fact/summary table** (loan count and average duration per customer).

**`fct_customer_support_summary`** - grain: 1 row per customer (`CUSTOMER_HK` PK)

| Column | Type | Key | Description |
|---|---|---|---|
| CUSTOMER_HK | BINARY | PK, FK | Customer hash key -> `dim_customers.CUSTOMER_HK` |
| SUPPORT_TICKETS_OPENED_COUNT | NUMBER | | `COUNT(*)` support tickets opened per customer |

Source: `t_link_support_tickets` grouped by `CUSTOMER_HK`.

Dimension type: **N/A - fact/summary table** (support tickets opened count per customer).

**`mart_customer_360`** - grain: 1 row per customer (`CUSTOMER_HK` PK, `CUSTOMER_ID` BK)

| Column | Type | Key | Description |
|---|---|---|---|
| CUSTOMER_HK | BINARY | PK | Customer hash key |
| CUSTOMER_ID | NUMBER | BK | Customer business key |
| NAME | VARCHAR | | Customer name |
| GENDER | VARCHAR | | Customer gender |
| DATE_OF_BIRTH | DATE | | Date of birth |
| CITY | VARCHAR | | Customer city |
| STATE | VARCHAR | | Customer state |
| PHONE | VARCHAR | | Customer phone |
| EMAIL | VARCHAR | | Customer email |
| OCCUPATION | VARCHAR | | Customer occupation |
| ANNUAL_INCOME | NUMBER | | Customer annual income |
| JOIN_DATE | DATE | | Customer join date |
| CREDIT_SCORE | NUMBER | | Customer credit score |
| ACCOUNT_COUNT | NUMBER | | Count of accounts for the customer |
| TOTAL_CURRENT_BALANCE | FLOAT | | Sum of `CURRENT_BALANCE` across customer accounts |
| ACCOUNTS_LIST | VARCHAR | | List of accounts with balance, e.g. `ACCOUNT_ID:BALANCE, ...` |
| LOANS_COUNT | NUMBER | | Number of loans per customer |
| AVG_LOAN_DURATION_MONTHS | FLOAT | | Average loan duration in months |
| SUPPORT_TICKETS_OPENED_COUNT | NUMBER | | Count of support tickets opened per customer |

Source: `int_customers` + accounts aggregation from `int_accounts` + `int_customer_loan_summary` + `int_customer_support_summary`.

Dimension type: **N/A - Customer 360 wide mart table** (current snapshot per customer, Type 1 style current values).

Rules:
- Latest satellite row per hub key: `QUALIFY ROW_NUMBER() OVER (PARTITION BY <HK> ORDER BY LOAD_DATE DESC, EFFECTIVE_FROM DESC) = 1` to avoid fan-out.
- Left join from customers to all summaries; `COALESCE` counts/total balance to 0; `AVG_LOAN_DURATION_MONTHS` NULL if no loans; empty accounts list = NULL.
- Customers with no cards/loans/tickets still appear with zeros.

##### Deliverable 2 - Logical model

```mermaid
erDiagram
    DIM_CUSTOMERS ||--o{ DIM_ACCOUNTS : "customer_hk"
    DIM_CUSTOMERS ||--o{ FCT_CUSTOMER_CARD_MONTHLY : "customer_hk"
    DIM_CUSTOMERS ||--o| FCT_CUSTOMER_LOAN_SUMMARY : "customer_hk"
    DIM_CUSTOMERS ||--o| FCT_CUSTOMER_SUPPORT_SUMMARY : "customer_hk"
    DIM_CUSTOMERS ||--|| MART_CUSTOMER_360 : "customer_hk"

    DIM_CUSTOMERS {
        binary CUSTOMER_HK PK
        number CUSTOMER_ID
    }
    DIM_ACCOUNTS {
        binary ACCOUNT_HK PK
        binary CUSTOMER_HK FK
        float CURRENT_BALANCE
    }
    FCT_CUSTOMER_CARD_MONTHLY {
        binary CUSTOMER_HK FK
        date MONTH_START PK
        number CARD_TRANSACTION_COUNT
        float CARD_SPENDING_AMOUNT
    }
    FCT_CUSTOMER_LOAN_SUMMARY {
        binary CUSTOMER_HK PK
        number LOANS_COUNT
        float AVG_LOAN_DURATION_MONTHS
    }
    FCT_CUSTOMER_SUPPORT_SUMMARY {
        binary CUSTOMER_HK PK
        number SUPPORT_TICKETS_OPENED_COUNT
    }
    MART_CUSTOMER_360 {
        binary CUSTOMER_HK PK
        number ACCOUNT_COUNT
        float TOTAL_CURRENT_BALANCE
        varchar ACCOUNTS_LIST
        number LOANS_COUNT
        float AVG_LOAN_DURATION_MONTHS
        number SUPPORT_TICKETS_OPENED_COUNT
    }
```

Lineage (raw vault -> intermediate -> marts):
- `hub_customers` + latest `sat_customers` -> `int_customers` -> `dim_customers`
- `hub_accounts` + latest `sat_accounts` + `link_account_customer` -> `int_accounts` -> `dim_accounts`
- `t_link_card_transactions` + `link_card_customer` -> `int_customer_card_monthly` -> `fct_customer_card_monthly`
- `hub_loans` + latest `sat_loans` + `link_loan_customer` -> `int_customer_loan_summary` -> `fct_customer_loan_summary`
- `t_link_support_tickets` -> `int_customer_support_summary` -> `fct_customer_support_summary`
- `int_customers` + `int_accounts` + `int_customer_loan_summary` + `int_customer_support_summary` -> `int_customer_360` -> `mart_customer_360`

##### Deliverable 3 - SQL model proposal

**Intermediate (`models/intermediate/`, materialized = view) - all joins, casts, metric logic and tests here:**

| Model | Grain | Source tables (ref) | Logic / output | Tests |
|---|---|---|---|---|
| `int_customers` | 1 row per customer (`customer_hk`) | `hub_customers`, `sat_customers` (latest) | customer attributes; cast `DATE_OF_BIRTH`, `JOIN_DATE` via `TRY_CAST` | `customer_hk` unique+not_null; `customer_id` not_null |
| `int_accounts` | 1 row per account (`account_hk`) | `hub_accounts`, `sat_accounts` (latest), `link_account_customer` | account attributes + `CURRENT_BALANCE` | `account_hk` unique+not_null; `customer_hk` not_null + relationship -> `int_customers.customer_hk` |
| `int_customer_card_monthly` | 1 row per customer per month (`customer_hk`, `month_start`) | `t_link_card_transactions`, `link_card_customer` | join on `CARD_HK`; `MONTH_START = DATE_TRUNC('month', EFFECTIVE_FROM)`; `COUNT(*)` + `SUM(AMOUNT)` grouped by customer/month | (`customer_hk`, `month_start`) unique; `customer_hk` not_null + relationship; `month_start` not_null |
| `int_customer_loan_summary` | 1 row per customer (`customer_hk`) | `hub_loans`, `sat_loans` (latest), `link_loan_customer` | `LOANS_COUNT` = count; `AVG_LOAN_DURATION_MONTHS` = `AVG(TERM_MONTHS)` | `customer_hk` unique+not_null + relationship; `loans_count` not_null |
| `int_customer_support_summary` | 1 row per customer (`customer_hk`) | `t_link_support_tickets` | `SUPPORT_TICKETS_OPENED_COUNT = COUNT(*)` grouped by `CUSTOMER_HK` | `customer_hk` unique+not_null + relationship; `support_tickets_opened_count` not_null |
| `int_customer_360` | 1 row per customer (`customer_hk`) | `int_customers`, `int_accounts`, `int_customer_loan_summary`, `int_customer_support_summary` | join all; account summary `COUNT(*)`, `SUM(CURRENT_BALANCE)`, `LISTAGG(ACCOUNT_ID \|\| ':' \|\| CURRENT_BALANCE, ', ')`; COALESCE zeros | `customer_hk` unique+not_null; `account_count`, `loans_count`, `support_tickets_opened_count` not_null |
| `_intermediate.yml` | - | all models above | descriptions | - |

**Marts (`models/marts/`, materialized = table) - thin pass-through SELECT only, no joins/logic, built after intermediate checks pass:**

| Model | Grain | Source (ref) | Logic / output | Tests |
|---|---|---|---|---|
| `dim_customers` | 1 row per customer (`customer_hk` PK) | `int_customers` | `select * from {{ ref('int_customers') }}` | N/A - pass-through (tested in intermediate) |
| `dim_accounts` | 1 row per account (`account_hk` PK) | `int_accounts` | `select * from {{ ref('int_accounts') }}` | N/A - pass-through (tested in intermediate) |
| `fct_customer_card_monthly` | 1 row per customer per month (`customer_hk`, `month_start`) | `int_customer_card_monthly` | `select * from {{ ref('int_customer_card_monthly') }}` | N/A - pass-through (tested in intermediate) |
| `fct_customer_loan_summary` | 1 row per customer (`customer_hk` PK) | `int_customer_loan_summary` | `select * from {{ ref('int_customer_loan_summary') }}` | N/A - pass-through (tested in intermediate) |
| `fct_customer_support_summary` | 1 row per customer (`customer_hk` PK) | `int_customer_support_summary` | `select * from {{ ref('int_customer_support_summary') }}` | N/A - pass-through (tested in intermediate) |
| `mart_customer_360` | 1 row per customer (`customer_hk` PK) | `int_customer_360` | `select * from {{ ref('int_customer_360') }}` | N/A - pass-through (tested in intermediate) |
| `_marts.yml` | - | all models above | short descriptions | - |

##### Deliverable 4 - Implementation plan

| Phase | Step | Artifact | What to do | Tests | Status |
|---|---|---|---|---|---|
| Phase 1 - Intermediate | 1 | `intermediate/int_customers.sql` + `_intermediate.yml` | customers + latest sat_customers, cast dates | customer_hk unique/not_null, customer_id not_null | [x] Done |
| Phase 1 - Intermediate | 2 | `intermediate/int_accounts.sql` + `_intermediate.yml` | accounts + latest sat + link_account_customer | account_hk unique/not_null, customer_hk not_null + relationships | [x] Done |
| Phase 1 - Intermediate | 3 | `intermediate/int_customer_card_monthly.sql` + `_intermediate.yml` | card txns -> link_card_customer, month + count + spend | combo(customer_hk, month_start) unique; customer_hk/month_start not_null + relationships | [x] Done |
| Phase 1 - Intermediate | 4 | `intermediate/int_customer_loan_summary.sql` + `_intermediate.yml` | loans + latest sat_loans + link_loan_customer, count + avg term | customer_hk unique/not_null + relationships; loans_count not_null | [x] Done |
| Phase 1 - Intermediate | 5 | `intermediate/int_customer_support_summary.sql` + `_intermediate.yml` | support tickets count per customer | customer_hk unique/not_null + relationships; count not_null | [x] Done |
| Phase 1 - Intermediate | 6 | `intermediate/int_customer_360.sql` + `_intermediate.yml` | join customer + accounts agg/list + loan/support summaries, coalesce zeros | customer_hk unique/not_null; counts not_null | [x] Done |
| Phase 1 - Intermediate | 7 | Validation gate - intermediate | `dbt run --select intermediate` + `dbt test --select intermediate` | all pass | [x] Done |
| Phase 2 - Marts | 8 | `marts/dim_customers.sql` + `_marts.yml` | pass-through `select *` from `int_customers` | N/A - pass-through (tested in intermediate) | [x] Done |
| Phase 2 - Marts | 9 | `marts/dim_accounts.sql` + `_marts.yml` | pass-through from `int_accounts` | N/A - pass-through (tested in intermediate) | [x] Done |
| Phase 2 - Marts | 10 | `marts/fct_customer_card_monthly.sql` + `_marts.yml` | pass-through from `int_customer_card_monthly` | N/A - pass-through (tested in intermediate) | [x] Done |
| Phase 2 - Marts | 11 | `marts/fct_customer_loan_summary.sql` + `_marts.yml` | pass-through from `int_customer_loan_summary` | N/A - pass-through (tested in intermediate) | [x] Done |
| Phase 2 - Marts | 12 | `marts/fct_customer_support_summary.sql` + `_marts.yml` | pass-through from `int_customer_support_summary` | N/A - pass-through (tested in intermediate) | [x] Done |
| Phase 2 - Marts | 13 | `marts/mart_customer_360.sql` + `_marts.yml` | pass-through from `int_customer_360` | N/A - pass-through (tested in intermediate) | [x] Done |
| Phase 3 - Marts validation | 14 | Validation gate - marts | `dbt run --select marts` (intermediate gate already passed) | pass-through build ok; no mart tests (tested in intermediate) | [x] Done |

Status: Marts Phase 1 `[x] Done` (6 intermediate views, 24/24 tests); Phase 2 `[x] Done` (6 marts pass-through tables built: 6/6 success); Phase 3 step 14 `[x] Done` (dbt run --select marts pass-through build ok; no mart tests - tested in intermediate). Marts layer complete.


### 4. Documentation

Simple dbt commands (run from `transformations_dbt/`):

```bash
cd transformations_dbt
dbt run
dbt docs generate
dbt docs serve
```

After `dbt docs generate`, dbt 2.0 writes the static docs site into `transformations_dbt/target/` (`index.html`, `assets/`, `info_schema/`). Copy only these to the repo `docs/` folder for GitHub Pages (don't publish the rest of `target/` - it has compiled SQL/tests):

```bash
mkdir -p docs
cp transformations_dbt/target/index.html docs/
cp -r transformations_dbt/target/assets docs/
cp -r transformations_dbt/target/info_schema docs/
```

GitHub Pages: repo Settings -> Pages -> Deploy from a branch -> `main` / `/docs`.

Docs assets are now in `docs/` (`index.html`, `assets/`, `info_schema/`).

