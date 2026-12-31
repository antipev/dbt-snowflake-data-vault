{{ config(materialized='incremental') }}

{%- set yaml_metadata -%}
source_model: stg_card_transactions
src_pk: CARD_TXN_HK
src_fk:
  - CARD_HK
src_payload:
  - CARD_TXN_ID
  - CARD_ID
  - TXN_DATE
  - MERCHANT_CATEGORY
  - AMOUNT
  - IS_FRAUD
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
