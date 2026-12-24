use trainingdb;

CREATE TABLE products (
product_id INT PRIMARY KEY,
product_name VARCHAR(50),
category VARCHAR(20),
cost_per_unit DECIMAL(10,2)
);

INSERT INTO products VALUES
(1, 'Small Box', 'Box', 10.00),
(2, 'Medium Box', 'Box', 15.00),
(3, 'Large Box', 'Box', 20.00),
(4, 'Plastic Bottle', 'Bottle', 8.00),
(5, 'Glass Bottle', 'Bottle', 12.00),
(6, 'Food Wrapper', 'Wrapper', 2.00),
(7, 'Gift Wrapper', 'Wrapper', 3.00);

CREATE TABLE production (
production_id INT PRIMARY KEY,
product_id INT,
production_date DATE,
quantity_produced INT,
defective_quantity INT,
FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO production VALUES
(1, 1, '2026-01-01', 1000, 50),
(2, 2, '2026-01-01', 800, 20),
(3, 3, '2026-01-02', 600, 30),
(4, 4, '2026-01-02', 1200, 60),
(5, 5, '2026-01-03', 700, 10),
(6, 6, '2026-01-03', 2000, 100),
(7, 7, '2026-01-04', 1500, 75),
(8, 1, '2026-02-01', 1100, 40),
(9, 2, '2026-02-02', 900, 25),
(10, 3, '2026-02-03', 650, 35),
(11, 4, '2026-02-03', 1300, 70),
(12, 5, '2026-02-04', 750, 20),
(13, 6, '2026-02-05', 2100, 120),
(14, 7, '2026-02-06', 1600, 80);

CREATE TABLE sales (
sale_id INT PRIMARY KEY,
product_id INT,
sale_date DATE,
quantity_sold INT,
selling_price_per_unit DECIMAL(10,2),
FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO sales VALUES
(1, 1, '2026-01-05', 900, 15.00),
(2, 2, '2026-01-06', 700, 22.00),
(3, 3, '2026-01-07', 500, 30.00),
(4, 4, '2026-01-08', 1000, 12.00),
(5, 5, '2026-01-09', 650, 18.00),
(6, 6, '2026-01-10', 1800, 5.00),
(7, 7, '2026-01-11', 1400, 7.00),
(8, 1, '2026-02-05', 1000, 15.00),
(9, 2, '2026-02-06', 850, 22.00),
(10, 3, '2026-02-07', 600, 30.00),
(11, 4, '2026-02-08', 1100, 12.00),
(12, 5, '2026-02-09', 700, 18.00),
(13, 6, '2026-02-10', 2000, 5.00),
(14, 7, '2026-02-11', 1500, 7.00);


-- Task 1: Defect Rate per Product
-- Write a query to calculate:
-- defect_rate = defective_quantity / quantity_produced
-- Return:
-- • product_name
-- • total_produced
-- • total_defective
-- • defect_rate

select p1.product_name product_name , sum(p2.quantity_produced) total_produced, 
sum(p2.defective_quantity) total_defective, round(sum(p2.defective_quantity)/sum(p2.quantity_produced), 2) defect_rate
from products p1 join production p2 
on p1.product_id = p2.product_id
group by p1.product_id,p1.product_name;


-- Task 2: Top Performing Product (Revenue)
-- Find the top product by total revenue.
-- revenue = quantity_sold * selling_price_per_unit


select p.product_name as product_name ,sum(s.quantity_sold * s.selling_price_per_unit) as revenue
from products p join sales s
on p.product_id = s.product_id
group by p.product_id,p.product_name
order by revenue desc limit 1;


-- Task 3: Monthly Production Trend
-- Show:
-- • month
-- • total production
-- Sort by month.


select month(production_date) as "month", sum(quantity_produced) as "total production"
from production
group by month(production_date)
order by month(production_date) asc;


-- Task 4: Category-wise Profit
-- profit = selling_price - cost_price
-- Return:
-- • category
-- • total revenue
-- • total cost
-- • total profit

select p.category category,
sum(s.quantity_sold * s.selling_price_per_unit) as "total revenue",
sum(s.quantity_sold * p.cost_per_unit) "total cost",
sum(s.quantity_sold * (s.selling_price_per_unit - p.cost_per_unit)) as "total profit"
from products p join sales s
on p.product_id = s.product_id
group by p.category;


-- Task 5: Identify High Defect Days
-- Find days where:
-- defect_rate > 5%
-- Return:
-- • date
-- • product_name
-- • defect_rate

select p2.production_date as "data",
p1.product_name product_name,
p2.defective_quantity/p2.quantity_produced as defect_rate
from products p1 join production p2
on p1.product_id = p2.product_id
where p2.defective_quantity/p2.quantity_produced > 0.05;


-- Task 6: Running Total Revenue
-- Calculate cumulative revenue over time.

select sale_date , sum(quantity_sold * selling_price_per_unit) as Revenue
from sales
group by sale_date;

SELECT sale_date,
       SUM(quantity_sold * selling_price_per_unit) AS daily_revenue,
       SUM(SUM(quantity_sold * selling_price_per_unit)) OVER (ORDER BY sale_date) AS running_total
FROM sales
GROUP BY sale_date
ORDER BY sale_date;

-- Task 7: Best Category by Profit Margin
-- profit_margin = profit / revenue
-- Return top category.

select p.category category,
sum(s.selling_price_per_unit - p.cost_per_unit)/sum(s.quantity_sold * s.selling_price_per_unit) as profit_margin
from products p join sales s
on p.product_id = s.product_id
group by p.category
order by profit_margin limit 1;


-- Task 8: Unsold Inventory
-- Find products where:
-- produced > sold

select product_name 
from products 
where product_id in (
select p.product_id as product_id
from production p join sales s
on p.product_id = s.product_id
group by p.product_id
having sum(p.quantity_produced) > sum(s.quantity_sold));

