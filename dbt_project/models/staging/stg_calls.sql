with src as (
    select * from {{ source('raw','calls') }}
)
select
    call_id,
    cast(called_at as timestamp) as called_at,
    rep_id,
    customer_id,
    disposition_code,
    nullif(product_id,'') as product_id,
    nullif(order_id,'') as order_id,
    cast(duration_seconds as int) as duration_seconds,
    nullif(notes,'') as notes
from src