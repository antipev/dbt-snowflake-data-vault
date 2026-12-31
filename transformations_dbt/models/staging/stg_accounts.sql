{# ORIGINAL SQL CODE
select
    account_id,
    customer_id,
    branch_id,
    account_type,
    balance,
    cast(open_date as date) as open_date,
    status
from {{ source('raw', 'accounts') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: accounts

hashed_columns:
  ACCOUNT_HK: ACCOUNT_ID
  CUSTOMER_HK: CUSTOMER_ID
  BRANCH_HK: BRANCH_ID
  LINK_ACCOUNT_CUSTOMER_HK:
    - ACCOUNT_ID
    - CUSTOMER_ID
  LINK_ACCOUNT_BRANCH_HK:
    - ACCOUNT_ID
    - BRANCH_ID
  ACCOUNT_HASHDIFF:
    is_hashdiff: true
    columns:
      - ACCOUNT_ID
      - CUSTOMER_ID
      - BRANCH_ID
      - ACCOUNT_TYPE
      - BALANCE
      - OPEN_DATE
      - STATUS

derived_columns:
  OPEN_DATE_DT: "TRY_CAST(OPEN_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(OPEN_DATE AS DATE)"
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
