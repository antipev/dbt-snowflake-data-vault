# dbt-snowflake-data-vault

Demo repository implementing a **Data Vault 2.0** warehouse with **dbt** and **Snowflake**, using a synthetic banking dataset (10 CSV tables).

The project takes raw banking CSV files through data profiling (DuckDB), loads them into `BANK_PROD.RAW` in Snowflake, builds a raw vault with **AutomateDV** (hubs, links, transactional links, satellites), and exposes a Customer 360 dimensional mart.

## Repository Layout

| Path | Purpose |
|---|---|
| `data/` | Raw CSV source files (accounts, branches, cards, transactions, customers, employees, loans, loan payments, support tickets). |
| `data_exploration/` | DuckDB SQL checks and notebook for schema, grain, keys, join integrity, nulls and data-quality issues. |
| `setup_scripts/` | Snowflake warehouse/database/role setup and Python loader for `BANK_PROD.RAW`. |
| `transformations_dbt/` | dbt project with `staging`, `raw_vault`, `intermediate` and `marts` layers. |
| `transformations_dbt/models/staging/` | `stg_*` views over raw tables with AutomateDV hash keys, hashdiffs and technical columns. |
| `transformations_dbt/models/raw_vault/` | Incremental hubs (`6`), links (`6`), transactional links (`4`) and satellites (`6`). |
| `transformations_dbt/models/intermediate/` | Business logic, joins and tests as views (`int_*`). |
| `transformations_dbt/models/marts/` | Consumption tables: `dim_customers`, `dim_accounts`, monthly/loan/support facts and `mart_customer_360`. |

## Source Data ERD

```mermaid
erDiagram
    BRANCHES ||--o{ ACCOUNTS : "branch_id"
    BRANCHES ||--o{ EMPLOYEES : "branch_id"
    BRANCHES ||--o{ LOANS : "branch_id"
    CUSTOMERS ||--o{ ACCOUNTS : "customer_id"
    CUSTOMERS ||--o{ CARDS : "customer_id"
    CUSTOMERS ||--o{ LOANS : "customer_id"
    CUSTOMERS ||--o{ SUPPORT_TICKETS : "customer_id"
    ACCOUNTS ||--o{ TRANSACTIONS : "account_id"
    CARDS ||--o{ CARD_TRANSACTIONS : "card_id"
    LOANS ||--o{ LOAN_PAYMENTS : "loan_id"

    BRANCHES {
        bigint branch_id PK
        string branch_name
        string city
        string state
        date opened_date
        string ifsc_code
    }
    CUSTOMERS {
        bigint customer_id PK
        string name
        string gender
        date date_of_birth
        string city
        string state
        bigint phone
        string email
        string occupation
        double annual_income
        date join_date
        int credit_score
    }
    ACCOUNTS {
        bigint account_id PK
        bigint customer_id FK
        bigint branch_id FK
        string account_type
        double balance
        date open_date
        string status
    }
    EMPLOYEES {
        bigint employee_id PK
        bigint branch_id FK
        string name
        string role
        date hire_date
        double salary
    }
    CARDS {
        bigint card_id PK
        bigint customer_id FK
        string card_type
        date issue_date
        date expiry_date
        double credit_limit
        string status
    }
    LOANS {
        bigint loan_id PK
        bigint customer_id FK
        bigint branch_id FK
        string loan_type
        double loan_amount
        double interest_rate
        int term_months
        date start_date
        string status
    }
    TRANSACTIONS {
        bigint transaction_id PK
        bigint account_id FK
        date txn_date
        string txn_type
        double amount
        string channel
        string merchant_category
    }
    CARD_TRANSACTIONS {
        bigint card_txn_id PK
        bigint card_id FK
        date txn_date
        string merchant_category
        double amount
        int is_fraud
    }
    LOAN_PAYMENTS {
        bigint payment_id PK
        bigint loan_id FK
        date payment_date
        double amount_paid
        double principal_component
        double interest_component
        int late_payment_flag
    }
    SUPPORT_TICKETS {
        bigint ticket_id PK
        bigint customer_id FK
        string issue_type
        date date_opened
        date date_resolved
        string status
        int satisfaction_score
    }
```

> Note: `cards.account_id` exists in the synthetic raw data but is randomly assigned and does not match the cardholder’s account owner, so it is excluded from staging and not treated as a relationship.

## Data Flow

```mermaid
flowchart TB
    subgraph SRC["1. Source CSVs (data/)"]
        CSV["10 banking CSV tables<br/>accounts, branches, cards, card_transactions,<br/>customers, employees, loans, loan_payments,<br/>support_tickets, transactions"]
    end

    subgraph EXP["2. Data Exploration (DuckDB)"]
        EXPL["data_exploration/*.sql<br/>schema, grain, keys, joins,<br/>nulls, outliers, formatting"]
    end

    subgraph LOAD["3. Snowflake Raw Load"]
        LOADER["setup_scripts/load_raw_to_snowflake.py"]
        RAW["BANK_PROD.RAW<br/>raw TEXT landing tables"]
    end

    subgraph DBT["4. dbt Transformations (transformations_dbt)"]
        STG["Staging views<br/>stg_*<br/>casts, hash keys, hashdiffs,<br/>load date, record source"]

        subgraph VAULT["Raw Vault (incremental tables)"]
            HUBS["Hubs<br/>customers, accounts, branches,<br/>employees, cards, loans"]
            LINKS["Links<br/>account-customer, account-branch,<br/>card-customer, employee-branch,<br/>loan-customer, loan-branch"]
            TLINKS["Transactional Links<br/>transactions, card_transactions,<br/>loan_payments, support_tickets"]
            SATS["Satellites<br/>descriptive history per hub"]
        end

        INT["Intermediate views<br/>int_customers, int_accounts,<br/>int_customer_card_monthly,<br/>int_customer_loan_summary,<br/>int_customer_support_summary,<br/>int_customer_360"]
        MART["Marts tables<br/>dim_customers, dim_accounts,<br/>fct_customer_card_monthly,<br/>fct_customer_loan_summary,<br/>fct_customer_support_summary,<br/>mart_customer_360"]
    end

    CSV --> EXPL
    CSV --> LOADER
    EXPL -.-> LOADER
    LOADER --> RAW
    RAW --> STG
    STG --> HUBS
    STG --> LINKS
    STG --> TLINKS
    STG --> SATS
    HUBS --> INT
    LINKS --> INT
    TLINKS --> INT
    SATS --> INT
    INT --> MART
```

### Layer Summary

1. **Raw CSVs** — source data for the demo banking domain.
2. **Data exploration** — DuckDB-based profiling and data-quality checks before modelling.
3. **Raw load** — Python loader writes the CSVs into Snowflake `BANK_PROD.RAW`.
4. **Staging** — AutomateDV `stage()` views add dates casts, hash keys, hashdiffs, `LOAD_DATE`, `RECORD_SOURCE` and `EFFECTIVE_FROM`.
5. **Raw Vault** — hubs, links, transactional links and satellites built incrementally with AutomateDV.
6. **Intermediate** — dbt views contain joins, aggregations, business logic and data tests.
7. **Marts** — thin table models expose the Customer 360 dimensional outputs for consumption.
