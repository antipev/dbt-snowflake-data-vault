{# ORIGINAL SQL CODE
select
    employee_id,
    name,
    branch_id,
    role,
    cast(hire_date as date) as hire_date,
    salary
from {{ source('raw', 'employees') }}
#}

{%- set yaml_metadata -%}
source_model:
  raw: employees

hashed_columns:
  EMPLOYEE_HK: EMPLOYEE_ID
  BRANCH_HK: BRANCH_ID
  LINK_EMPLOYEE_BRANCH_HK:
    - EMPLOYEE_ID
    - BRANCH_ID
  EMPLOYEE_HASHDIFF:
    is_hashdiff: true
    columns:
      - EMPLOYEE_ID
      - NAME
      - BRANCH_ID
      - ROLE
      - HIRE_DATE
      - SALARY

derived_columns:
  HIRE_DATE_DT: "TRY_CAST(HIRE_DATE AS DATE)"
  EFFECTIVE_FROM: "TRY_CAST(HIRE_DATE AS DATE)"
  RECORD_SOURCE: "!BANK_RAW.EMPLOYEES"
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
