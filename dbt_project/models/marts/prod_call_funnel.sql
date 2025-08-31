{{ config(materialized='table') }}

with base as (
  select
    product_id,
    product_name,
    category,
    disposition_code
  from {{ ref('int_call_sales_enriched') }}
),
agg as (
  select
    product_id,
    any_value(product_name) as product_name,
    any_value(category)     as category,
    disposition_code,
    count(*) as calls
  from base
  group by 1,4
),
tot as (
  select product_id, sum(calls) as calls_total
  from agg
  group by 1
)
select
  a.product_id,
  a.product_name,
  a.category,
  a.disposition_code,
  a.calls,
  {{ safe_div('a.calls','t.calls_total') }} as share_of_calls
from agg a
join tot t using(product_id)