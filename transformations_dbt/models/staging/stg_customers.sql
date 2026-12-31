{# ORIGINAL SQL CODE
select
    customer_id,
    name,
    gender,
    cast(date_of_birth as date) as date_of_birth,
    city,
    state,
    phone,
    email,
    occupation,
    annual_income,
    cast(join_date as date) as join_date,
    credit_score
from {{ source('raw', 'customers') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: customers

hashed_columns:
  CUSTOMER_HK: CUSTOMER_ID
  CUSTOMER_HASHDIFF:
    is_hashdiff: true
    columns:
      - CUSTOMER_ID
      - NAME
      - GENDER
      - DATE_OF_BIRTH
      - CITY
      - STATE
      - PHONE
      - EMAIL
      - OCCUPATION
      - ANNUAL_INCOME
      - JOIN_DATE
      - CREDIT_SCORE

derived_columns:
  DATE_OF_BIRTH_DT: "TRY_CAST(DATE_OF_BIRTH AS DATE)"
  JOIN_DATE_DT: "TRY_CAST(JOIN_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(JOIN_DATE AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.CUSTOMERS"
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
