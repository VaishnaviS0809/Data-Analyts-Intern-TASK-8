
-- Task 8: SQL Window Functions — Ranking & Running Totals

-- Total sales per customer
SELECT customer_id, SUM(sales) AS total_sales
FROM superstore
GROUP BY customer_id;

-- Rank customers by sales per region
SELECT region, customer_id, SUM(sales) AS total_sales,
ROW_NUMBER() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS row_num_rank
FROM superstore
GROUP BY region, customer_id;

-- RANK vs DENSE_RANK
SELECT region, customer_id, SUM(sales) AS total_sales,
RANK() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS rank_val,
DENSE_RANK() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS dense_rank_val
FROM superstore
GROUP BY region, customer_id;

-- Running total
SELECT order_date, sales,
SUM(sales) OVER (ORDER BY order_date) AS running_total_sales
FROM superstore;

-- MoM Growth
WITH monthly_sales AS (
 SELECT DATE_TRUNC('month', order_date) AS month,
 SUM(sales) AS total_sales
 FROM superstore
 GROUP BY 1
)
SELECT month, total_sales,
LAG(total_sales) OVER (ORDER BY month) AS prev_month_sales,
total_sales - LAG(total_sales) OVER (ORDER BY month) AS mom_growth
FROM monthly_sales;

-- Top 3 products per category
WITH product_sales AS (
 SELECT category, product_name, SUM(sales) AS total_sales
 FROM superstore
 GROUP BY category, product_name
),
ranked_products AS (
 SELECT *,
 DENSE_RANK() OVER (PARTITION BY category ORDER BY total_sales DESC) AS rank_no
 FROM product_sales
)
SELECT *
FROM ranked_products
WHERE rank_no <= 3;
