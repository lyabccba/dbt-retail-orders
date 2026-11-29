{{ config(
    materialized='incremental',
    unique_key='order_id'
) }}

with orders as (
    select * from {{ ref('stg_orders') }}
),

items as (
    select * from {{ ref('stg_order_items') }}
),

order_totals as (
    select 
        order_id,
        sum(quantity * unit_price) as order_amount,
        sum(quantity) as total_items
    from items 
    group by order_id
)

select 
    o.order_id,
    o.customer_id,
    o.order_date,
    o.status,
    coalesce(ot.order_amount, 0) as order_amount,
    coalesce(ot.total_items, 0) as total_items

from orders o
left join order_totals ot on o.order_id = ot.order_id

{% if is_incremental() %}
    where o.order_date > (select max(order_date) - interval '3 days' from {{ this }})
{% endif %}