{{ config(materialized='incremental') }}

{%- set yaml_metadata -%}
source_model: stg_loan_payments
src_pk: PAYMENT_HK
src_fk:
  - LOAN_HK
src_payload:
  - PAYMENT_ID
  - LOAN_ID
  - PAYMENT_DATE
  - AMOUNT_PAID
  - PRINCIPAL_COMPONENT
  - INTEREST_COMPONENT
  - LATE_PAYMENT_FLAG
src_eff: EFFECTIVE_FROM
src_ldts: LOAD_DATE
src_source: RECORD_SOURCE
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.nh_link(src_pk=metadata_dict["src_pk"],
                      src_fk=metadata_dict["src_fk"],
                      src_payload=metadata_dict["src_payload"],
                      src_eff=metadata_dict["src_eff"],
                      src_ldts=metadata_dict["src_ldts"],
                      src_source=metadata_dict["src_source"],
                      source_model=metadata_dict["source_model"]) }}
