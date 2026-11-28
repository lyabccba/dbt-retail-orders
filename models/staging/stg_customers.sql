with source as (
    select 
        customer_id,
        first_name,
        last_name,
        email,
        city,
        province,
        country,
        signup_date
    from {{ source('raw', 'customers') }}
)

select 
    customer_id,
    first_name,
    last_name,
    first_name || ' ' || last_name as full_name,
    email,
    city,
    province,
    country,
    signup_date

from source
