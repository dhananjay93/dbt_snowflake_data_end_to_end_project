-- models/marts/prod_daily_metrics.sql
{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key=['product_id','metric_date'],
    on_schema_change='sync_all_columns'
) }}

with base as (
  select
    product_id,
    product_name,
    category,
    list_price,
    date_trunc('day', called_at) as d,
    case when disposition_code like 'CONNECTED_%' then 1 else 0 end as is_connected,
    case when disposition_code = 'CONNECTED_SOLD' then 1 else 0 end as is_sale,
    order_amount
  from {{ ref('int_call_sales_enriched') }}
  {% if is_incremental() %}
    where called_at >= dateadd(
      'day',
      -7,
      (select coalesce(max(metric_date), '1900-01-01') from {{ this }})
    )
  {% endif %}
),
agg as (
  select
    product_id,
    any_value(product_name) as product_name,
    any_value(category)     as category,
    any_value(list_price)   as list_price,
    d as metric_date,
    count(*) as calls_total,
    sum(is_connected) as calls_connected,
    sum(is_sale)      as calls_sold,
    sum(case when is_sale = 1 then order_amount else 0 end) as revenue_gross,
    sum(case when is_sale = 1 then greatest(2, 0.05 * coalesce(order_amount,0)) else 0 end) as commission_rupees
  from base
  group by product_id, d
)
select
  product_id,
  product_name,
  category,
  list_price,
  metric_date,
  calls_total,
  calls_connected,
  calls_sold,
  case when calls_connected = 0 then 0
       else calls_sold::float / calls_connected end as conversion_rate,
  revenue_gross,
  case when calls_sold = 0 then 0
       else revenue_gross::float / calls_sold end as aov_gross,
  commission_rupees,
  case when calls_sold = 0 or list_price is null then 0
       else revenue_gross::float / (list_price * calls_sold) end as price_realization_ratio
from agg