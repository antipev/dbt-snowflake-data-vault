with card_customer as (
    select
        card_hk,
        customer_hk
    from {{ ref('link_card_customer') }}
    qualify row_number() over (
        partition by card_hk
        order by load_date desc
    ) = 1
),

card_transactions as (
    select
        cc.customer_hk,
        cast(date_trunc('month', t.effective_from) as date) as month_start,
        t.amount
    from {{ ref('t_link_card_transactions') }} t
    inner join card_customer cc
        on t.card_hk = cc.card_hk
)

select
    customer_hk,
    month_start,
    count(*) as card_transaction_count,
    sum(amount) as card_spending_amount
from card_transactions
group by customer_hk, month_start
