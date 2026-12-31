with accounts_latest as (
    select *
    from {{ ref('sat_accounts') }}
    qualify row_number() over (
        partition by account_hk
        order by load_date desc, effective_from desc
    ) = 1
)

select
    h.account_hk,
    h.account_id,
    l.customer_hk,
    s.account_type,
    s.balance as current_balance,
    s.status,
    try_cast(s.open_date as date) as open_date
from {{ ref('hub_accounts') }} h
left join {{ ref('link_account_customer') }} l
    on h.account_hk = l.account_hk
left join accounts_latest s
    on h.account_hk = s.account_hk
