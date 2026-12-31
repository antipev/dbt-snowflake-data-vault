{# ORIGINAL SQL CODE
select
    branch_id,
    branch_name,
    city,
    state,
    cast(opened_date as date) as opened_date,
    ifsc_code
from {{ source('raw', 'branches') }}
#}


{%- set yaml_metadata -%}
source_model:
  raw: branches

hashed_columns:
  BRANCH_HK: BRANCH_ID
  BRANCH_HASHDIFF:
    is_hashdiff: true
    columns:
      - BRANCH_ID
      - BRANCH_NAME
      - CITY
      - STATE
      - OPENED_DATE
      - IFSC_CODE

derived_columns:
  OPENED_DATE_DT: "TRY_CAST(OPENED_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(OPENED_DATE AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.BRANCHES"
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
