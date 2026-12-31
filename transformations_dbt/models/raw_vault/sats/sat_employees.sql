{{ config(materialized='incremental') }}

{%- set yaml_metadata -%}
source_model: stg_employees
src_pk: EMPLOYEE_HK
src_hashdiff: EMPLOYEE_HASHDIFF
src_payload:
  - EMPLOYEE_ID
  - NAME
  - BRANCH_ID
  - ROLE
  - HIRE_DATE
  - SALARY
src_eff: EFFECTIVE_FROM
src_ldts: LOAD_DATE
src_source: RECORD_SOURCE
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.sat(src_pk=metadata_dict["src_pk"],
                   src_hashdiff=metadata_dict["src_hashdiff"],
                   src_payload=metadata_dict["src_payload"],
                   src_eff=metadata_dict["src_eff"],
                   src_ldts=metadata_dict["src_ldts"],
                   src_source=metadata_dict["src_source"],
                   source_model=metadata_dict["source_model"]) }}
