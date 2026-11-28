with source as (
    select 
        payment_id,
        order_id,
        payment_date,
        payment_method,
        amount,
        payment_status
    from {{ source('raw', 'payments') }}
)

select 
    payment_id,
    order_id,
    payment_date,
    payment_method,
    amount,
    payment_status
from source
