{# ORIGINAL SQL CODE
select
    payment_id,
    loan_id,
    cast(payment_date as date) as payment_date,
    amount_paid,
    principal_component,
    interest_component,
    late_payment_flag
from {{ source('raw', 'loan_payments') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: loan_payments

hashed_columns:
  PAYMENT_HK: PAYMENT_ID
  LOAN_HK: LOAN_ID
  PAYMENT_HASHDIFF:
    is_hashdiff: true
    columns:
      - PAYMENT_ID
      - LOAN_ID
      - PAYMENT_DATE
      - AMOUNT_PAID
      - PRINCIPAL_COMPONENT
      - INTEREST_COMPONENT
      - LATE_PAYMENT_FLAG

derived_columns:
  PAYMENT_DATE_DT: "TRY_CAST(PAYMENT_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(PAYMENT_DATE AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.LOAN_PAYMENTS"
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
