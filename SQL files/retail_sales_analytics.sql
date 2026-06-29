CREATE DATABASE retail_sales_analytics;

USE retail_sales_analytics;

SELECT * FROM superstore_sales
LIMIT 5;

#Create Customers Table
CREATE TABLE customers AS 
SELECT DISTINCT 
 `Customer ID` AS customer_id,
    `Customer Name` AS customer_name,
    Segment,
    Country,
    City,
    State,
    `Postal Code` AS postal_code,
    Region
FROM superstore_sales;

# Verify table
SELECT *
FROM customers
LIMIT 5;

# Create Products Table
CREATE TABLE products AS
SELECT DISTINCT
    `Product ID` AS product_id,
    Category,
    `Sub-Category` AS sub_category,
    `Product Name` AS product_name
FROM superstore_sales;

#Create Orders Table
CREATE TABLE orders AS
SELECT DISTINCT
    `Order ID` AS order_id,
    `Order Date` AS order_date,
    `Ship Date` AS ship_date,
    `Ship Mode` AS ship_mode,
    `Customer ID` AS customer_id
FROM superstore_sales;

#Create Sales Fact Table
CREATE TABLE sales_fact AS
SELECT
    `Row ID` AS row_id,
    `Order ID` AS order_id,
    `Product ID` AS product_id,
    Sales,
    Quantity,
    Discount,
    Profit,
    Profit_Margin,
    Delivery_Days
FROM superstore_sales;

DESCRIBE customers;

# change Datatype text into varchar
Alter table customers modify customer_id varchar(50);

# Add Primary Keys
ALTER TABLE customers ADD PRIMARY KEY(customer_id);

# customer_id is not unique in your customers table, it generates duplicate error message.alter

# Drop Existing Customers Table
DROP TABLE customers;

#Recreate Customers Table Correctly
CREATE TABLE customers AS
SELECT
    `Customer ID` AS customer_id,
    MAX(`Customer Name`) AS customer_name,
    MAX(Segment) AS segment,
    MAX(Country) AS country,
    MAX(City) AS city,
    MAX(State) AS state,
    MAX(`Postal Code`) AS postal_code,
    MAX(Region) AS region
FROM superstore_sales
GROUP BY `Customer ID`;

#Product Table Primary Key
#Check duplicates in products (important)
SELECT product_id, COUNT(*)
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

#Duplicates appears so, drop the table and recreate

DROP TABLE products;

#Recreate products properly (clean dimension table)

CREATE TABLE products AS
SELECT
    `Product ID` AS product_id,
    MAX(`Category`) AS category,
    MAX(`Sub-Category`) AS sub_category,
    MAX(`Product Name`) AS product_name
FROM superstore_sales
GROUP BY `Product ID`;

#Add Primary Key for Products table
ALTER TABLE products
MODIFY product_id VARCHAR(50);

ALTER TABLE products
ADD PRIMARY KEY (product_id);

# (check Duplicates in orders table)
SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;


#Fix datatype in ORDERS table
ALTER TABLE orders
MODIFY customer_id VARCHAR(50);

#Add INDEX (IMPORTANT for foreign keys)
CREATE INDEX idx_orders_customer
ON orders(customer_id);

#FOREIGN KEYS 
#(RELATIONSHIPS  orders.customer_id → customers.customer_id)
ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

# Link Sales_Fact → Orders

ALTER TABLE sales_fact
MODIFY order_id VARCHAR(50);

CREATE INDEX idx_sales_order
ON sales_fact(order_id);

ALTER TABLE orders
MODIFY order_id VARCHAR(50) NOT NULL;

# Add primary Key
ALTER TABLE orders
ADD PRIMARY KEY (order_id);

ALTER TABLE sales_fact
ADD CONSTRAINT fk_sales_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

# sales_fact → products
ALTER TABLE sales_fact
MODIFY product_id VARCHAR(50);

CREATE INDEX idx_sales_product
ON sales_fact(product_id);

ALTER TABLE sales_fact
ADD CONSTRAINT fk_sales_products
FOREIGN KEY (product_id)
REFERENCES products(product_id);