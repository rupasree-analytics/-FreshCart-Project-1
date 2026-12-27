-- FreshCart Project 1 schema (SQLite-compatible; adapt DATE/DECIMAL types for MySQL if needed)
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
CREATE TABLE products (product_id TEXT PRIMARY KEY, product_name TEXT NOT NULL, category TEXT NOT NULL, cost_price REAL NOT NULL);
CREATE TABLE orders (
 order_id TEXT PRIMARY KEY, order_date TEXT NOT NULL, customer_id TEXT NOT NULL, customer_name TEXT NOT NULL,
 city TEXT NOT NULL, category TEXT NOT NULL, product_name TEXT NOT NULL, quantity INTEGER NOT NULL,
 unit_price REAL NOT NULL, discount_pct REAL NOT NULL DEFAULT 0, payment_mode TEXT NOT NULL, delivery_status TEXT NOT NULL
);

-- Run after importing products_master.csv and FreshCart_Cleaned_Orders_T_Rupasree.csv
-- 1. Total orders by delivery status
SELECT delivery_status, COUNT(*) AS orders FROM orders GROUP BY delivery_status ORDER BY orders DESC;
-- 2. Monthly delivered revenue and profit
SELECT strftime('%Y-%m', o.order_date) AS month,
 ROUND(SUM(CASE WHEN delivery_status='Delivered' THEN quantity*unit_price*(1-discount_pct/100.0) ELSE 0 END),2) AS revenue,
 ROUND(SUM(CASE WHEN delivery_status='Delivered' THEN quantity*unit_price*(1-discount_pct/100.0)-quantity*p.cost_price ELSE 0 END),2) AS profit
FROM orders o JOIN products p USING(product_name) GROUP BY month ORDER BY month;
-- 3. Revenue and profit by category
SELECT o.category, ROUND(SUM(CASE WHEN delivery_status='Delivered' THEN quantity*unit_price*(1-discount_pct/100.0) ELSE 0 END),2) AS revenue,
 ROUND(SUM(CASE WHEN delivery_status='Delivered' THEN quantity*unit_price*(1-discount_pct/100.0)-quantity*p.cost_price ELSE 0 END),2) AS profit
FROM orders o JOIN products p USING(product_name) GROUP BY o.category ORDER BY revenue DESC;
-- 4. Cancellation rate by city (Cancelled / all orders; Returned excluded from numerator)
SELECT city, COUNT(*) AS total_orders, SUM(CASE WHEN delivery_status='Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
 ROUND(100.0*SUM(CASE WHEN delivery_status='Cancelled' THEN 1 ELSE 0 END)/COUNT(*),2) AS cancellation_rate_pct
FROM orders GROUP BY city ORDER BY cancellation_rate_pct DESC;
-- 5. Top 10 products by delivered revenue
SELECT product_name, ROUND(SUM(CASE WHEN delivery_status='Delivered' THEN quantity*unit_price*(1-discount_pct/100.0) ELSE 0 END),2) AS delivered_revenue
FROM orders GROUP BY product_name ORDER BY delivered_revenue DESC LIMIT 10;
-- 6. Payment-mode distribution
SELECT payment_mode, COUNT(*) AS orders FROM orders GROUP BY payment_mode ORDER BY orders DESC;
