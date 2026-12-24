# Day 40 SQL Challenge: Packaging Domain Analysis

## Overview
A packaging company supplies boxes, bottles and wrappers to clients. This project uses SQL to analyse its **production efficiency, defect rates and revenue**.

## Files
- `Day-40-Data-analytics-challenge-python.sql`: table creation, sample data and solutions to 8 tasks

## Requirements
- MySQL 8.0 or later (Task 6 uses a window function)
- A database named `trainingdb`

## How to run
1. Create the database if needed: `CREATE DATABASE IF NOT EXISTS trainingdb;`
2. Run the script once from top to bottom. Running it again fails because the tables already exist.

## Tables
| Table | Rows | Columns |
|---|---|---|
| `products` | 7 | product_id (PK), product_name, category, cost_per_unit |
| `production` | 14 | production_id (PK), product_id (FK), production_date, quantity_produced, defective_quantity |
| `sales` | 14 | sale_id (PK), product_id (FK), sale_date, quantity_sold, selling_price_per_unit |

## Tasks and expected results
| # | Task | SQL used | Expected result |
|---|---|---|---|
| 1 | Defect rate per product | JOIN, SUM, GROUP BY | Highest: Food Wrapper (5.37%) |
| 2 | Top product by revenue | ORDER BY, LIMIT | Medium Box, 34,100 |
| 3 | Monthly production trend | MONTH, GROUP BY | Jan 7,800; Feb 8,400 |
| 4 | Category-wise profit | JOIN, aggregation | Box 31,350; Bottle 16,500; Wrapper 23,000 |
| 5 | Defect rate above 5% | WHERE | Large Box and Plastic Bottle (3 Feb), Food Wrapper (5 Feb) |
| 6 | Running total revenue | Window SUM | Final total 184,400 |
| 7 | Best category by margin | JOIN, ORDER BY | Wrapper, 58.52% |
| 8 | Unsold inventory | Subquery, HAVING | All 7 products |

## Known issues and fixes

### Task 7: formula and sort order
The script leaves quantity out of the profit and sorts from lowest to highest. It returns Wrapper only by coincidence. Use:

```sql
SELECT p.category,
       SUM(s.quantity_sold * (s.selling_price_per_unit - p.cost_per_unit))
       / SUM(s.quantity_sold * s.selling_price_per_unit) AS profit_margin
FROM products p
JOIN sales s ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY profit_margin DESC
LIMIT 1;
```

### Task 8: repeated rows
Joining `production` to `sales` directly repeats rows and also drops products with no sales. Total each table separately:

```sql
SELECT p.product_name
FROM products p
WHERE (SELECT SUM(quantity_produced) FROM production
       WHERE product_id = p.product_id)
    > (SELECT COALESCE(SUM(quantity_sold), 0) FROM sales
       WHERE product_id = p.product_id);
```

### Smaller improvements
- Task 1: use `ROUND(..., 4)`. Two decimals hides the difference between rates.
- Task 3: group by `DATE_FORMAT(production_date, '%Y-%m')` so different years are not combined.
- Task 5: rename the column alias `data` to `date`.
- Task 6: remove the first query; the second already shows daily and running revenue.
