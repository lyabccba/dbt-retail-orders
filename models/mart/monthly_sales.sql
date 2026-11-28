with orders as (
    select * from {{ ref('fct_orders') }}
)

select 
    date_trunc('month', order_date) as sales_month,
    count(*) as total_orders,
    sum(case when status = 'completed' then 1 else 0 end) as completed_orders,
    round(sum(case when status = 'completed' then order_amount else 0 end),2) as total_revenue,
    round(
        sum(case when status = 'completed' then order_amount else 0 end) 
        / nullif(sum(case when status = 'completed' then 1 else 0 end), 0), 
        2
    ) as average_order_value
from orders

group by 1
order by 1 desc