with src as (
    select * from {{ source('raw','orders') }}
)
select
    order_id,
    customer_id,
    rep_id,
    product_id,
    cast(order_amount as number(12,2)) as order_amount,
    cast(ordered_at as timestamp) as ordered_at,
    payment_status
from src