# 📞 Call Center Analytics with dbt + Snowflake

## Overview
This project demonstrates how to build a modern analytics pipeline for a **call center sales use case** using **dbt** on **Snowflake**.
It models data from **customer care representatives and their calls to customers**, capturing:
- Calls made by representatives
- Customer responses (disposition codes)
- Orders placed from successful calls
- Representative incentives (₹2 per connected call or 5% commission on product sales, whichever is higher)

The project showcases best practices with **sources, staging, intermediate models, marts, seeds, snapshots, macros, and tests**.

---

## Business Context
Customer care representatives call customers to promote products.
- Each **connected call** = base payout of ₹2
- Each **successful sale** = commission of 5% of order value (with ₹2 minimum)
- This project enables analysis of:
  - Representative performance (calls, sales, conversion, payouts)
  - Product performance (sales, AOV, price realization)
  - Category and funnel insights
  - Revenue vs payout optimization

---

## Project Structure
```
dbt_project/
│
├── models/
│   ├── staging/         # Cleaned source tables (views)
│   ├── intermediate/    # Enriched, incremental tables joining calls + orders + products
│   ├── marts/           # Fact & dimension tables, product & category metrics
│
├── seeds/               # Static lookup tables (e.g., call dispositions)
├── snapshots/           # Historical tracking (if needed for slowly changing data)
├── macros/              # Payout & utility macros
└── tests/               # Generic & custom tests
```

---

## Key Tables

### **Staging** (clean versions of raw data)
- `stg_calls`, `stg_orders`, `stg_products`, `stg_reps`, `stg_customers`, `stg_call_events`

### **Intermediate**
- `int_call_sales_enriched` → joins calls with orders/products/customers
- `int_call_level_payouts` → computes payouts per call

### **Marts**
- `prod_daily_metrics` → daily KPIs per product (calls, sales, conversion, revenue, commission)
- `cat_daily_metrics` → daily KPIs per category
- `prod_call_funnel` → disposition breakdown by product
- `prod_rep_matrix` → rep × product performance
- `prod_rolling_7d` → rolling 7-day product KPIs

---

## Analytics & Dashboards
These marts feed into BI tools (e.g., Looker/Looker Studio) to create:
- 📈 Rep performance dashboards (calls, sales, conversion, payouts)
- 📊 Product funnels & AOV tracking
- 🛒 Category revenue insights
- 🔄 Rolling 7-day trend analysis
- 💰 Revenue vs incentive cost dashboards

---

## How to Run

1. **Install dependencies**
   ```bash
   dbt deps
   ```

2. **Run models**
   ```bash
   dbt run
   ```

3. **Run tests**
   ```bash
   dbt test
   ```

4. **Check source freshness**
   ```bash
   dbt source freshness
   ```

5. **Generate docs**
   ```bash
   dbt docs generate
   dbt docs serve
   ```

---

## Tech Stack
- **Snowflake** (warehouse)
- **dbt** (transformations, lineage, tests, docs)
- **Looker/Looker Studio** (visualization)

---

⚡ This project is a template for showcasing **analytics engineering skills** with a realistic call center sales scenario — complete with business rules, payouts, and actionable insights.