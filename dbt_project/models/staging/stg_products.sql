with src as (
    select * from {{ source('raw','products') }}
)
select
    product_id,
    product_name,
    category,
    cast(list_price as number(10,2)) as list_price,
    cast(nullif(effective_from,'') as date) as effective_from,
    cast(nullif(effective_to,'') as date) as effective_to
from src