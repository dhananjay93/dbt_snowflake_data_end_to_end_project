with src as (
    select * from {{ source('raw','call_events') }}
)
select
    event_id,
    call_id,
    event_type,
    cast(event_at as timestamp) as event_at
from src