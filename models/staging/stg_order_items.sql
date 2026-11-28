with source as (
    select 
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price
    from {{ source('raw', 'order_items') }}
)


select 
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price
from source