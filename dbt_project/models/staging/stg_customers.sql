with src as (
    select * from {{ source('raw','customers') }}
)
select
    customer_id,
    customer_name,
    nullif(phone, '') as phone,
    email,
    city,
    state,
    cast(created_at as timestamp) as created_at,
    cast(is_vip as int) as is_vip
from src