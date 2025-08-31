{{ config(materialized='table') }}

with base as (
  select
    rep_id,
    product_id,
    product_name,
    category,
    (disposition_code like 'CONNECTED_%')::int as is_connected,
    (disposition_code = 'CONNECTED_SOLD')::int  as is_sale,
    order_amount
  from {{ ref('int_call_sales_enriched') }}
)
select
  rep_id,
  product_id,
  any_value(product_name) as product_name,
  any_value(category)     as category,
  count(*)                as calls_total,
  sum(is_connected)       as calls_connected,
  sum(is_sale)            as calls_sold,
  {{ safe_div('sum(is_sale)','nullif(sum(is_connected),0)') }} as conversion_rate,
  sum(order_amount)       as revenue_gross
from base
group by 1,2