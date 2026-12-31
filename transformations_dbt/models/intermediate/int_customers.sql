with customers_latest as (
    select *
    from {{ ref('sat_customers') }}
    qualify row_number() over (
        partition by customer_hk
        order by load_date desc, effective_from desc
    ) = 1
)

select
    h.customer_hk,
    h.customer_id,
    s.name,
    s.gender,
    try_cast(s.date_of_birth as date) as date_of_birth,
    s.city,
    s.state,
    cast(s.phone as varchar) as phone,
    s.email,
    s.occupation,
    s.annual_income,
    try_cast(s.join_date as date) as join_date,
    s.credit_score
from {{ ref('hub_customers') }} h
left join customers_latest s
    on h.customer_hk = s.customer_hk
