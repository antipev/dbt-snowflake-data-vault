with account_summary as (
    select
        customer_hk,
        count(*) as account_count,
        coalesce(sum(current_balance), 0) as total_current_balance,
        listagg(
            cast(account_id as varchar) || ':' || cast(current_balance as varchar),
            ', '
        ) within group (order by account_id) as accounts_list
    from {{ ref('int_accounts') }}
    group by customer_hk
)

select
    c.customer_hk,
    c.customer_id,
    c.name,
    c.gender,
    c.date_of_birth,
    c.city,
    c.state,
    c.phone,
    c.email,
    c.occupation,
    c.annual_income,
    c.join_date,
    c.credit_score,
    coalesce(a.account_count, 0) as account_count,
    coalesce(a.total_current_balance, 0) as total_current_balance,
    a.accounts_list,
    coalesce(l.loans_count, 0) as loans_count,
    l.avg_loan_duration_months,
    coalesce(s.support_tickets_opened_count, 0) as support_tickets_opened_count
from {{ ref('int_customers') }} c
left join account_summary a
    on c.customer_hk = a.customer_hk
left join {{ ref('int_customer_loan_summary') }} l
    on c.customer_hk = l.customer_hk
left join {{ ref('int_customer_support_summary') }} s
    on c.customer_hk = s.customer_hk
