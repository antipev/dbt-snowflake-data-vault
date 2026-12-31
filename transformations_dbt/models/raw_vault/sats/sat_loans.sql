{{ config(materialized='incremental') }}

{%- set yaml_metadata -%}
source_model: stg_loans
src_pk: LOAN_HK
src_hashdiff: LOAN_HASHDIFF
src_payload:
  - LOAN_ID
  - CUSTOMER_ID
  - BRANCH_ID
  - LOAN_TYPE
  - LOAN_AMOUNT
  - INTEREST_RATE
  - TERM_MONTHS
  - START_DATE
  - STATUS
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
