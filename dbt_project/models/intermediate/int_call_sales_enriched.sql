-- models/intermediate/int_call_sales_enriched.sql
{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='call_id',
    on_schema_change='sync_all_columns'
) }}

with c as (
  select * from {{ ref('stg_calls') }}
  {% if is_incremental() %}
    where called_at >= dateadd('day', -7,
      (select coalesce(max(called_at),'1900-01-01') from {{ this }})
    )
  {% endif %}
),
o as (select * from {{ ref('stg_orders') }}),
p as (select product_id, product_name, category, list_price from {{ ref('stg_products') }}),
r as (select rep_id, rep_name, team, hire_date, active from {{ ref('stg_reps') }}),
cu as (select customer_id, customer_name, city, state, is_vip from {{ ref('stg_customers') }})

select
  c.call_id,
  c.called_at,
  c.rep_id, r.rep_name, r.team,
  c.customer_id, cu.customer_name, cu.city, cu.state, cu.is_vip,
  c.disposition_code,
  (c.disposition_code like 'CONNECTED_%')::int as is_connected,
  (c.disposition_code = 'CONNECTED_SOLD')::int  as is_sale,
  c.product_id, p.product_name, p.category, p.list_price,
  c.order_id,
  o.order_amount, o.ordered_at,
  c.duration_seconds
from c
left join o using(order_id)
left join p on c.product_id = p.product_id
left join r using(rep_id)
left join cu using(customer_id)