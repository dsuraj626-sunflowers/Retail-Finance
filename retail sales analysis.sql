-- Project: Retail Sales & Financial Performance Analysis
-- Author: Suraj Deshmukh
-- Tool: MySQL
-- Objective: Analyze revenue, profitability and budget performance.


-- the total number of orders.
SELECT 
    COUNT(*) AS total_orders
FROM
    sales;

-- total number of unique customers
SELECT 
    COUNT(DISTINCT customer_id) AS total_customers
FROM
    sales;

-- the number of orders by order status.
SELECT 
    order_status, COUNT(order_status) AS total_orders
FROM
    sales
GROUP BY order_status;

-- Calculate total quantity sold from completed orders.
select * from sales;
SELECT 
    SUM(quantity) AS sold_quantity
FROM
    sales
WHERE
    order_status = 'Completed';
    
   -- Calculate region-wise completed orders.
    select * from sales;
    SELECT 
    region, COUNT(*) AS total_orders
FROM
    sales
WHERE
    order_status = 'Completed'
GROUP BY region
ORDER BY total_orders DESC;

-- find the top 5 cities by completed orders.
select * from sales;
SELECT 
    city, COUNT(*) AS total_orders
FROM
    sales
WHERE
    order_status = 'Completed'
GROUP BY city
ORDER BY total_orders DESC
LIMIT 5;

-- Calculate total gross sales.
SELECT 
    SUM(quantity * unit_price) AS gross_sales
FROM
    sales
WHERE
    order_status = 'Completed';
    
 --   Calculate total discount amount.
 SELECT 
    SUM(quantity * unit_price * discount_pct / 100)
FROM
    sales
WHERE
    order_status = 'Completed';
    
   -- Calculate total net revenue.
SELECT 
    SUM(quantity * unit_price * (1 - discount_pct / 100)) AS total_net_revenue
FROM
    sales
WHERE
    order_status = 'Completed';
    
 --   Calculate total COGS.
SELECT 
    SUM(p.unit_cost * s.quantity) AS Total_COGS
FROM
    sales s
        JOIN
    products p ON s.product_id = p.product_id
WHERE
    s.order_status = 'Completed';
    
 --  Calculate total gross profit.
 select * from sales;
 select * from products;
 SELECT 
    SUM(s.quantity * s.unit_price * (1 - s.discount_pct / 100) - s.quantity * p.unit_cost) AS total_gross_profit
FROM
    sales s
        JOIN
    products p ON s.product_id = p.product_id
WHERE
    order_status = 'Completed';
    
-- Calculate overall gross profit margin percentage.
SELECT ROUND(
    (SUM(s.quantity * s.unit_price *
    (1 - s.discount_pct / 100))
    - SUM(s.quantity * p.unit_cost))
    / NULLIF(SUM(s.quantity * s.unit_price *
    (1 - s.discount_pct / 100)), 0) * 100, 2
) AS profit_margin_pct
FROM sales s
JOIN products p
ON s.product_id = p.product_id
WHERE s.order_status = 'Completed';

-- Calculate average order value
SELECT ROUND(
    SUM(quantity * unit_price *
    (1 - discount_pct / 100))
    / COUNT(DISTINCT order_id), 2
) AS avg_order_value
FROM sales
WHERE order_status = 'Completed';

-- financial analysis view
CREATE OR REPLACE VIEW financial_sales AS
SELECT
	  p.product_name,
       p.category,
       p.unit_cost,
       CAST(DATE_FORMAT(s.order_date, '%Y-%m-01')
       AS DATE) AS month_start,
       s.quantity * s.unit_price AS gross_sales,
       s.quantity * s.unit_price *
       s.discount_pct / 100 AS discount_amount,
       s.quantity * s.unit_price *
       (1 - s.discount_pct / 100) AS net_revenue,
       s.quantity * p.unit_cost AS cogs,
       s.quantity * s.unit_price *
       (1 - s.discount_pct / 100)
       - s.quantity * p.unit_cost AS gross_profit
FROM sales s
JOIN products p
ON s.product_id = p.product_id
WHERE s.order_status = 'Completed';

-- Calculate category-wise revenue, COGS, profit and profit margin.   
select category, round(sum(net_revenue),2) as revenue,
round(sum(cogs),2)as cogs,
round(sum(gross_profit),2)as profit,
round(sum(gross_profit)/nullif(sum(net_revenue),0)*100,2) as Profit_margin
from financial_sales
group by category;


-- Find the top 5 products by net revenue.
select product_name,round(sum(net_revenue),2)as revenue
from financial_sales
group by product_name
order by revenue desc
limit 5;

-- Find the bottom 5 products by gross profit.
select product_name,round(sum(gross_profit),2)as gross_profit
from financial_sales
group by product_name
order by gross_profit asc
limit 5;

-- Calculate monthly revenue and gross profit.
SELECT product_name,
       round(SUM(net_revenue),2) AS revenue,
       ROUND(SUM(gross_profit), 2) AS profit,
       ROUND(SUM(gross_profit) /
       NULLIF(SUM(net_revenue), 0) * 100, 2)
       AS margin_pct
FROM financial_sales
GROUP BY product_name;


-- Rank products by revenue within each category
WITH product_revenue AS (
    SELECT category, product_name,
           SUM(net_revenue) AS revenue
    FROM financial_sales
    GROUP BY category, product_name
)
SELECT *,
       DENSE_RANK() OVER (
           PARTITION BY category
           ORDER BY revenue DESC
       ) AS product_rank
FROM product_revenue;


-- Calculate Budget vs Actual Revenue, Revenue Variance and Achievement Percentage.
CREATE OR REPLACE VIEW budget_comparison AS
SELECT b.month_start,
       b.region,
       b.category,
       b.revenue_target,
       b.gross_profit_target,
       COALESCE(a.actual_revenue, 0)
       AS actual_revenue,
       COALESCE(a.actual_profit, 0)
       AS actual_profit
FROM budget b
LEFT JOIN (
    SELECT month_start, region, category,
           SUM(net_revenue) AS actual_revenue,
           SUM(gross_profit) AS actual_profit
    FROM financial_sales
    GROUP BY month_start, region, category
) a
ON b.month_start = a.month_start
AND b.region = a.region
AND b.category = a.category;
