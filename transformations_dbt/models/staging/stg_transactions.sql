{# ORIGINAL SQL CODE
select
    transaction_id,
    account_id,
    cast(txn_date as date) as txn_date,
    txn_type,
    amount,
    channel,
    merchant_category
from {{ source('raw', 'transactions') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: transactions

hashed_columns:
  TRANSACTION_HK: TRANSACTION_ID
  ACCOUNT_HK: ACCOUNT_ID
  TRANSACTION_HASHDIFF:
    is_hashdiff: true
    columns:
      - TRANSACTION_ID
      - ACCOUNT_ID
      - TXN_DATE
      - TXN_TYPE
      - AMOUNT
      - CHANNEL
      - MERCHANT_CATEGORY

derived_columns:
  TXN_DATE_DT: "TRY_CAST(TXN_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(TXN_DATE AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.TRANSACTIONS"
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
