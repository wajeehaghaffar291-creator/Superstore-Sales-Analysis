-- Superstore Sales Analysis in MySQL (MySQL 8.0 or later)
-- Data: superstore_mysql.csv, created by the Python notebook (Superstore_Analysis_Final.ipynb)
-- Results below were checked against the Python analysis.

-- 1. Create the database and table ------------------------------------------------
CREATE DATABASE IF NOT EXISTS superstore;
USE superstore;

DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    Row_ID        INT,
    Order_ID      VARCHAR(20),
    Order_Date    DATE,
    Ship_Date     DATE,
    Ship_Mode     VARCHAR(20),
    Customer_ID   VARCHAR(15),
    Customer_Name VARCHAR(60),
    Segment       VARCHAR(20),
    Country       VARCHAR(30),
    City          VARCHAR(40),
    State         VARCHAR(40),
    Postal_Code   INT,
    Region        VARCHAR(15),
    Product_ID    VARCHAR(20),
    Category      VARCHAR(20),
    Sub_Category  VARCHAR(20),
    Product_Name  VARCHAR(255),
    Sales         DECIMAL(12,4),
    Quantity      INT,
    Discount      DECIMAL(4,2),
    Profit        DECIMAL(12,4),
    `Year`        INT,
    `Month`       INT,
    Shipping_Days INT
);

-- 2. Import the CSV (change the path) ---------------------------------------------
-- LOAD DATA LOCAL INFILE 'C:/path/to/superstore_mysql.csv'
-- INTO TABLE orders
-- FIELDS TERMINATED BY ',' ENCLOSED BY '"'
-- LINES TERMINATED BY '\r\n'
-- IGNORE 1 LINES;

-- 3. Check the import: 9994 rows, sales 2297200.86, profit 286397.02 ---------------
SELECT COUNT(*) AS total_rows,
       ROUND(SUM(Sales), 2)  AS total_sales,
       ROUND(SUM(Profit), 2) AS total_profit
FROM orders;

-- Query 1: Regional performance ---------------------------------------------------
-- Result: West has the highest margin (14.94%), Central the lowest (7.92%)
SELECT Region,
       ROUND(SUM(Sales), 0)  AS sales,
       ROUND(SUM(Profit), 0) AS profit,
       ROUND(100 * SUM(Profit) / SUM(Sales), 2) AS margin_pct
FROM orders
GROUP BY Region
ORDER BY profit DESC;

-- Query 2: Loss-making sub-categories ---------------------------------------------
-- Result: Tables and Bookcases lose money
SELECT Category, Sub_Category,
       ROUND(SUM(Profit), 0) AS profit
FROM orders
GROUP BY Category, Sub_Category
HAVING SUM(Profit) < 0
ORDER BY profit;

-- Query 3: Profit by discount band ------------------------------------------------
-- Result: lines discounted above 20% lose about 135k
SELECT CASE WHEN Discount = 0    THEN '0%'
            WHEN Discount <= 0.2 THEN '1-20%'
            ELSE 'Above 20%' END AS discount_band,
       COUNT(*)              AS order_lines,
       ROUND(SUM(Profit), 0) AS profit
FROM orders
GROUP BY discount_band
ORDER BY profit DESC;

-- Query 4: Top 10 customers by sales (window function) ----------------------------
SELECT Customer_Name,
       ROUND(SUM(Sales), 0) AS sales,
       RANK() OVER (ORDER BY SUM(Sales) DESC) AS sales_rank
FROM orders
GROUP BY Customer_ID, Customer_Name
ORDER BY sales_rank
LIMIT 10;

-- Query 5: Yearly sales growth (LAG) ----------------------------------------------
-- Result: 2015 -2.83%, 2016 29.47%, 2017 20.36%
WITH yearly AS (
    SELECT YEAR(Order_Date) AS yr,
           SUM(Sales)       AS total_sales
    FROM orders
    GROUP BY YEAR(Order_Date)
)
SELECT yr,
       ROUND(total_sales, 0) AS sales,
       ROUND(100 * (total_sales - LAG(total_sales) OVER (ORDER BY yr))
             / LAG(total_sales) OVER (ORDER BY yr), 2) AS growth_pct
FROM yearly;
