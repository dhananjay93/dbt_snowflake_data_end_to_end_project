with src as (
    select * from {{ source('raw','reps') }}
)
select
    rep_id,
    rep_name,
    nullif(phone, '') as phone,
    cast(hire_date as date) as hire_date,
    team,
    cast(active as int) as active
from src