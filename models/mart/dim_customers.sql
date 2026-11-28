with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select * from {{ ref('fct_orders') }}
),


customer_orders as (
    select 
        customer_id,
        count(order_id) as number_of_orders,
        sum(order_amount) as total_spent,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date
    from orders 
    where status = 'completed'
    group by customer_id
)


select 
    c.customer_id,
    c.full_name,
    c.email,
    c.city,
    c.province,
    coalesce(co.number_of_orders, 0) as number_of_orders,
    coalesce(co.total_spent, 0) as total_spent,
    co.first_order_date,
    co.last_order_date
from customers c
left join customer_orders co on c.customer_id = co.customer_id