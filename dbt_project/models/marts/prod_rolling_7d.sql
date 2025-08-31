-- models/marts/prod_rolling_7d.sql
{{ config(materialized='table') }}

with daily as (
  select * from {{ ref('prod_daily_metrics') }}
),
roll as (
  select
    product_id,
    product_name,
    category,
    metric_date,
    sum(calls_connected) over (
      partition by product_id order by metric_date rows between 6 preceding and current row
    ) as calls_connected_7d,
    sum(calls_sold) over (
      partition by product_id order by metric_date rows between 6 preceding and current row
    ) as calls_sold_7d,
    sum(revenue_gross) over (
      partition by product_id order by metric_date rows between 6 preceding and current row
    ) as revenue_7d,
    sum(commission_rupees) over (
      partition by product_id order by metric_date rows between 6 preceding and current row
    ) as commission_rupees_7d
  from daily
)
select
  *,
  case when calls_connected_7d = 0 then 0
       else calls_sold_7d::float / calls_connected_7d end as conversion_rate_7d,
  case when calls_sold_7d = 0 then 0
       else revenue_7d::float / calls_sold_7d end as aov_7d
from roll