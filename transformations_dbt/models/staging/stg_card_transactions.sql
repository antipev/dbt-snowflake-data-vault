{# ORIGINAL SQL CODE
select
    card_txn_id,
    card_id,
    cast(txn_date as date) as txn_date,
    merchant_category,
    amount,
    is_fraud
from {{ source('raw', 'card_transactions') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: card_transactions

hashed_columns:
  CARD_TXN_HK: CARD_TXN_ID
  CARD_HK: CARD_ID
  CARD_TXN_HASHDIFF:
    is_hashdiff: true
    columns:
      - CARD_TXN_ID
      - CARD_ID
      - TXN_DATE
      - MERCHANT_CATEGORY
      - AMOUNT
      - IS_FRAUD

derived_columns:
  TXN_DATE_DT: "TRY_CAST(TXN_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(TXN_DATE AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.CARD_TRANSACTIONS"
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
