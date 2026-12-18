# Final Project Dataset — "MetroEats" Food-Delivery Marketplace

*The course dataset for all four Final Project milestones (M1–M4).*

## Business context
MetroEats is a food-delivery marketplace connecting customers with local
restaurants via delivery drivers. Operations exported the tables below from
their transactional system for analysis. **The export is raw and imperfect —
part of your job in Milestone 1 is to profile it and find what's wrong.**

## Tables
| File | Grain | Notes |
|---|---|---|
| `orders.csv` | one row per **order line item** | The denormalized workhorse. Customer, restaurant, and item attributes are repeated on every line — this is your normalization/anomaly playground and the "denormalized" side of the M2 schema comparison. |
| `customers.csv` | one row per customer | Includes `loyalty_tier` and address. |
| `restaurants.csv` | one row per restaurant | Includes `commission_rate` and `is_active`. |
| `menu_items.csv` | one row per menu item | `item_id → item_name, item_category, base_price`. |
| `drivers.csv` | one row per driver | Delivery fleet. |

## What this dataset is designed to support
- **M1:** profiling (nulls, distincts, ranges, quality issues); normalizing the
  `orders` extract to 3NF; identifying functional and transitive dependencies.
- **M2:** analytical SQL; comparing queries against your normalized tables vs.
  the flat `orders` table.
- **M3:** a star schema (fact = order line; dims = customer, restaurant, item,
  driver, date) + a dbt pipeline + SCD Type 2 on a chosen dimension.
- **M4:** a dashboard over the star schema.

Suggested star-schema grain for M3: **one row per order line item.**
