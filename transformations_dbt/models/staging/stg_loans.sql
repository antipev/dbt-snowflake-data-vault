{# ORIGINAL SQL CODE
select
    loan_id,
    customer_id,
    branch_id,
    loan_type,
    loan_amount,
    interest_rate,
    term_months,
    cast(start_date as date) as start_date,
    status
from {{ source('raw', 'loans') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: loans

hashed_columns:
  LOAN_HK: LOAN_ID
  CUSTOMER_HK: CUSTOMER_ID
  BRANCH_HK: BRANCH_ID
  LINK_LOAN_BRANCH_HK:
    - LOAN_ID
    - BRANCH_ID
  LINK_LOAN_CUSTOMER_HK:
    - LOAN_ID
    - CUSTOMER_ID
  LOAN_HASHDIFF:
    is_hashdiff: true
    columns:
      - LOAN_ID
      - CUSTOMER_ID
      - BRANCH_ID
      - LOAN_TYPE
      - LOAN_AMOUNT
      - INTEREST_RATE
      - TERM_MONTHS
      - START_DATE
      - STATUS

derived_columns:
  START_DATE_DT: "TRY_CAST(START_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(START_DATE AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.LOANS"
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
