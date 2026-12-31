with loans_latest as (
    select *
    from {{ ref('sat_loans') }}
    qualify row_number() over (
        partition by loan_hk
        order by load_date desc, effective_from desc
    ) = 1
)

select
    lc.customer_hk,
    count(distinct h.loan_hk) as loans_count,
    avg(cast(sl.term_months as float)) as avg_loan_duration_months
from {{ ref('link_loan_customer') }} lc
inner join {{ ref('hub_loans') }} h
    on lc.loan_hk = h.loan_hk
left join loans_latest sl
    on h.loan_hk = sl.loan_hk
group by lc.customer_hk
