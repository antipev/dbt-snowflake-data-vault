select
    customer_hk,
    count(*) as support_tickets_opened_count
from {{ ref('t_link_support_tickets') }}
group by customer_hk
