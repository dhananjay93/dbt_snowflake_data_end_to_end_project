-- models/marts/cat_daily_metrics.sql
{{ config(materialized='table') }}

with base as (
  select
    category,
    date_trunc('day', called_at) as metric_date,
    case when disposition_code like 'CONNECTED_%' then 1 else 0 end as is_connected,
    case when disposition_code = 'CONNECTED_SOLD' then 1 else 0 end as is_sale,
    order_amount
  from {{ ref('int_call_sales_enriched') }}
),

agg as (
  select
    category,
    metric_date,
    count(*) as calls_total,
    sum(is_connected) as calls_connected,
    sum(is_sale)      as calls_sold,
    sum(case when is_sale = 1 then order_amount else 0 end) as revenue_gross,
    sum(case when is_sale = 1 then greatest(2, 0.05 * coalesce(order_amount, 0)) else 0 end) as commission_rupees
  from base
  group by category, metric_date
)

select
  category,
  metric_date,
  calls_total,
  calls_connected,
  calls_sold,
  case when calls_connected = 0 then 0
       else calls_sold::float / calls_connected end as conversion_rate,
  revenue_gross,
  case when calls_sold = 0 then 0
       else revenue_gross::float / calls_sold end as aov_gross,
  commission_rupees
from agg