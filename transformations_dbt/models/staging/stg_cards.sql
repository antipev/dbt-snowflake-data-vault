{# ORIGINAL SQL CODE
select
    card_id,
    customer_id,
    card_type,
    cast(issue_date as date) as issue_date,
    cast(expiry_date as date) as expiry_date,
    credit_limit,
    status
from {{ source('raw', 'cards') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: cards

hashed_columns:
  CARD_HK: CARD_ID
  CUSTOMER_HK: CUSTOMER_ID
  LINK_CARD_CUSTOMER_HK:
    - CARD_ID
    - CUSTOMER_ID
  CARD_HASHDIFF:
    is_hashdiff: true
    columns:
      - CARD_ID
      - CUSTOMER_ID
      - CARD_TYPE
      - ISSUE_DATE
      - EXPIRY_DATE
      - CREDIT_LIMIT
      - STATUS

derived_columns:
  ISSUE_DATE_DT: "TRY_CAST(ISSUE_DATE AS DATE)"
  EXPIRY_DATE_DT: "TRY_CAST(EXPIRY_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(ISSUE_DATE AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.CARDS"
  LOAD_DATE: "CURRENT_TIMESTAMP()"
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}
{% set source_model = metadata_dict["source_model"] %}
{% set hashed_columns = metadata_dict["hashed_columns"] %}
{% set derived_columns = metadata_dict["derived_columns"] %}

WITH staged AS (
    {{ automate_dv.stage(include_source_columns=true,
                         source_model=source_model,
                         derived_columns=derived_columns,
                         null_columns=none,
                         hashed_columns=hashed_columns,
                         ranked_columns=none) }}
)
SELECT * EXCLUDE (ACCOUNT_ID)
FROM staged
