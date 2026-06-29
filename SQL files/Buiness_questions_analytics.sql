USE retail_sales_analytics;

# 1. Overall Business KPIs
#Find Total Sales, Profit, Orders
SELECT 
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders
FROM
    sales_fact;

# Profit Margin
SELECT 
    ROUND(SUM(Profit) / SUM(Sales) * 100,2) AS profit_margin
FROM sales_fact;

#2.Top Performers
# Find Top 10 customers by sales
SELECT 
    o.customer_id,
    ROUND(SUM(sf.Sales),2) AS total_sales
FROM sales_fact sf
JOIN orders o ON sf.order_id = o.order_id
GROUP BY o.customer_id
ORDER BY total_sales DESC
LIMIT 10;

# Find Top Products by Profit
SELECT 
    p.product_name,
    ROUND(SUM(sf.Profit),2) AS total_profit
FROM sales_fact sf
JOIN products p ON sf.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_profit DESC
LIMIT 10;

#3. Loss Analysis (VERY IMPORTANT)
# Find Loss-Making Products

SELECT 
    p.product_name,
    ROUND(SUM(sf.Profit),2) AS total_profit
FROM sales_fact sf
JOIN products p ON sf.product_id = p.product_id
GROUP BY p.product_name
HAVING total_profit < 0
ORDER BY total_profit ASC;

# Loss by Category
SELECT 
    p.category,
    ROUND(SUM(sf.Profit),2) AS total_profit
FROM sales_fact sf
JOIN products p ON sf.product_id = p.product_id
GROUP BY p.category
ORDER BY total_profit;

#4. Discount Impact
#Profit vs Discount
SELECT 
    Discount,
    ROUND(AVG(Profit),2) AS avg_profit
FROM sales_fact
GROUP BY Discount
ORDER BY Discount;

#5. Regional Performance
SELECT 
    c.region,
    ROUND(SUM(sf.Sales),2) AS total_sales,
    ROUND(SUM(sf.Profit),2) AS total_profit
FROM sales_fact sf
JOIN orders o 
    ON sf.order_id = o.order_id
JOIN customers c 
    ON o.customer_id = c.customer_id
GROUP BY c.region
ORDER BY total_sales DESC;

#6. Monthly Trend Analysis
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS month,
    ROUND(SUM(sf.Sales),2)AS sales,
    ROUND(SUM(sf.Profit),2) AS profit
FROM sales_fact sf
JOIN orders o ON sf.order_id = o.order_id
GROUP BY month
ORDER BY month;

