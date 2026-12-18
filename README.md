# MetroEats Final Project Milestone 3

This dbt project builds the MetroEats order-line star schema used in ALY 6600 Milestone 3.

Layers:
- staging: one model per raw source table
- intermediate: order-line numbering and reshaping
- marts: fct_order_line plus customer, restaurant, menu-item, driver, and date dimensions
- snapshot: Type 2 customer history using city/state/ZIP/loyalty tier changes

The fact grain is one row per order line item per order.

Recommended run order:
```bash
dbt debug
dbt run
dbt snapshot
dbt run --select dim_customer fct_order_line
dbt test
dbt docs generate
dbt docs serve
```
