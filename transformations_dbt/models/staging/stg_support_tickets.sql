{# ORIGINAL SQL CODE
select
    ticket_id,
    customer_id,
    issue_type,
    cast(date_opened as date) as date_opened,
    cast(date_resolved as date) as date_resolved,
    status,
    satisfaction_score
from {{ source('raw', 'support_tickets') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: support_tickets

hashed_columns:
  TICKET_HK: TICKET_ID
  CUSTOMER_HK: CUSTOMER_ID
  TICKET_HASHDIFF:
    is_hashdiff: true
    columns:
      - TICKET_ID
      - CUSTOMER_ID
      - ISSUE_TYPE
      - DATE_OPENED
      - DATE_RESOLVED
      - STATUS
      - SATISFACTION_SCORE

derived_columns:
  DATE_OPENED_DT: "TRY_CAST(DATE_OPENED AS DATE)"
  DATE_RESOLVED_DT: "TRY_CAST(DATE_RESOLVED AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(DATE_OPENED AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.SUPPORT_TICKETS"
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
