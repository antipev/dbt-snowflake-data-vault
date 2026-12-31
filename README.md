# 🏦 Banking Data Vault 🚀

_powered by dbt and Snowflake_

Welcome! This repository demonstrates a Data Vault 2.0 warehouse built with dbt, AutomateDV and Snowflake using a synthetic banking dataset. It includes data exploration, raw loading, staging, raw vault, intermediate models and a Customer 360 dimensional mart.

To get started:
1. Set up the Snowflake connection in `~/.dbt/profiles.yml` and configure `DBT_PRIVATE_KEY` in `.env`.
2. Load the CSV files from `data/` into `BANK_PROD.RAW` using `setup_scripts/load_raw_to_snowflake.py`.
3. In `transformations_dbt`, run `dbt build`. That's it!

> [!NOTE]
> The final presentation layer is in `transformations_dbt/models/marts/` and exposes the Customer 360 dimensional model.

## Final ERD

```mermaid
%%{init: {
  "theme": "base",
  "themeVariables": {
    "fontFamily": "Segoe UI, sans-serif",
    "fontSize": "16px",
    "primaryColor": "#eaf2ff",
    "primaryTextColor": "#0f172a",
    "primaryBorderColor": "#2563eb",
    "lineColor": "#64748b",
    "tertiaryColor": "#f8fafc"
  },
  "er": {
    "layoutDirection": "TB",
    "minEntityWidth": 220,
    "minEntityHeight": 110,
    "entityPadding": 22
  }
}}%%
erDiagram
    DIM_CUSTOMERS ||--o{ DIM_ACCOUNTS : "owns"
    DIM_CUSTOMERS ||--o{ FCT_CUSTOMER_CARD_MONTHLY : "monthly card activity"
    DIM_CUSTOMERS ||--o| FCT_CUSTOMER_LOAN_SUMMARY : "loan summary"
    DIM_CUSTOMERS ||--o| FCT_CUSTOMER_SUPPORT_SUMMARY : "support summary"
    DIM_CUSTOMERS ||--|| MART_CUSTOMER_360 : "customer 360"

    DIM_CUSTOMERS {
        binary customer_hk PK
        number customer_id
        varchar name
        varchar gender
        date join_date
        number credit_score
    }
    DIM_ACCOUNTS {
        binary account_hk PK
        binary customer_hk FK
        number account_id
        varchar account_type
        float current_balance
        varchar status
    }
    FCT_CUSTOMER_CARD_MONTHLY {
        binary customer_hk PK,FK
        date month_start PK
        number card_transaction_count
        float card_spending_amount
    }
    FCT_CUSTOMER_LOAN_SUMMARY {
        binary customer_hk PK,FK
        number loans_count
        float avg_loan_duration_months
    }
    FCT_CUSTOMER_SUPPORT_SUMMARY {
        binary customer_hk PK,FK
        number support_tickets_opened_count
    }
    MART_CUSTOMER_360 {
        binary customer_hk PK
        number customer_id
        number account_count
        float total_current_balance
        varchar accounts_list
        number loans_count
        float avg_loan_duration_months
        number support_tickets_opened_count
    }
```

## Final Data Flow

```mermaid
%%{init: {
  "theme": "base",
  "themeVariables": {
    "fontFamily": "Segoe UI, sans-serif",
    "fontSize": "16px",
    "primaryColor": "#eaf2ff",
    "primaryTextColor": "#0f172a",
    "primaryBorderColor": "#2563eb",
    "lineColor": "#64748b",
    "clusterBkg": "#f8fafc",
    "clusterBorder": "#cbd5e1"
  },
  "flowchart": {
    "htmlLabels": true,
    "curve": "basis",
    "nodeSpacing": 55,
    "rankSpacing": 70,
    "padding": 18
  }
}}%%
flowchart TB
    subgraph S1["📥 Source Tables"]
        CSV["🗂️ <b>data/*.csv</b><br/>accounts<br/>branches<br/>cards<br/>card_transactions<br/>customers<br/>employees<br/>loans<br/>loan_payments<br/>support_tickets<br/>transactions"]
    end

    subgraph S2["🐍 Load"]
        LOAD["<b>Raw Loader</b><br/>load_raw_to_snowflake.py"]
        RAW["❄️ <b>Snowflake RAW</b><br/>BANK_PROD.RAW"]
    end

    subgraph S3["🏗️ dbt Transformations"]
        STG["🧱 <b>Staging</b><br/>stg_* views"]
        VAULT["🔐 <b>Raw Vault</b><br/>hubs · links · t_links · satellites"]
        INT["⚙️ <b>Intermediate</b><br/>int_* views"]
        MART["📊 <b>Marts</b><br/>dim_* · fct_* · mart_customer_360"]
    end

    CSV --> LOAD
    LOAD --> RAW
    RAW --> STG
    STG --> VAULT
    VAULT --> INT
    INT --> MART

    classDef source fill:#fff7ed,stroke:#ea580c,stroke-width:2px,color:#7c2d12
    classDef load fill:#ecfeff,stroke:#0891b2,stroke-width:2px,color:#164e63
    classDef dbt fill:#eef2ff,stroke:#4f46e5,stroke-width:2px,color:#1e1b4b
    classDef marts fill:#dcfce7,stroke:#16a34a,stroke-width:2px,color:#14532d

    class CSV source
    class LOAD,RAW load
    class STG,VAULT,INT dbt
    class MART marts
```
