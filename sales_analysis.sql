-- =====================================================================
-- Product Analysis – Identify Top-Selling Products
-- Database: MySQL 8.x
-- =====================================================================

-- STEP 1: Create database
CREATE DATABASE IF NOT EXISTS Sales_Analysis;
USE Sales_Analysis;

-- STEP 2: Create table
DROP TABLE IF EXISTS sales;
CREATE TABLE sales (
    Order_ID     INT PRIMARY KEY,
    Order_Date   DATE,
    Product_ID   INT,
    Product_Name VARCHAR(100),
    Category     VARCHAR(50),
    Quantity     INT,
    Sales        DECIMAL(12,2),
    Profit       DECIMAL(12,2)
);

-- STEP 3: Load data (2,500 rows)
-- Option A (recommended): MySQL Workbench -> right-click table `sales`
--   -> Table Data Import Wizard -> choose data/sales_data.csv
-- Option B: command line (edit the path; may need --local-infile=1):
-- LOAD DATA LOCAL INFILE 'C:/path/to/data/sales_data.csv'
-- INTO TABLE sales
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;

-- Sanity check: should return 2500
SELECT COUNT(*) AS total_rows FROM sales;

-- STEP 4: Total sales product-wise
SELECT Product_Name, SUM(Sales) AS Total_Sales
FROM sales
GROUP BY Product_Name
ORDER BY Total_Sales DESC;

-- STEP 5: Top 10 best-selling products (by units sold)
SELECT Product_Name, SUM(Quantity) AS Total_Quantity, SUM(Sales) AS Total_Sales
FROM sales
GROUP BY Product_Name
ORDER BY Total_Quantity DESC
LIMIT 10;

-- STEP 5b: Top 10 products by revenue
SELECT Product_Name, SUM(Sales) AS Total_Sales
FROM sales
GROUP BY Product_Name
ORDER BY Total_Sales DESC
LIMIT 10;

-- STEP 6: Most profitable products
SELECT Product_Name, SUM(Profit) AS Total_Profit
FROM sales
GROUP BY Product_Name
ORDER BY Total_Profit DESC
LIMIT 10;

-- STEP 7: Lowest-selling products (by units)
SELECT Product_Name, SUM(Quantity) AS Total_Quantity
FROM sales
GROUP BY Product_Name
ORDER BY Total_Quantity ASC
LIMIT 10;

-- STEP 7b: Lowest revenue products
SELECT Product_Name, SUM(Sales) AS Total_Sales
FROM sales
GROUP BY Product_Name
ORDER BY Total_Sales ASC
LIMIT 10;

-- STEP 8: Category-wise sales and profit
SELECT Category, SUM(Sales) AS Total_Sales, SUM(Profit) AS Total_Profit
FROM sales
GROUP BY Category
ORDER BY Total_Sales DESC;

-- =====================================================================
-- BONUS QUERIES (interview-worthy)
-- =====================================================================

-- B1: Product performance table with profit margin
SELECT Product_Name, Category,
       SUM(Quantity) AS Total_Quantity,
       SUM(Sales)    AS Total_Sales,
       SUM(Profit)   AS Total_Profit,
       ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin_Pct
FROM sales
GROUP BY Product_Name, Category
ORDER BY Total_Sales DESC;

-- B2: Each product's % contribution to total revenue
SELECT Product_Name,
       SUM(Sales) AS Total_Sales,
       ROUND(SUM(Sales) / (SELECT SUM(Sales) FROM sales) * 100, 2) AS Revenue_Share_Pct
FROM sales
GROUP BY Product_Name
ORDER BY Total_Sales DESC;

-- B3: Cumulative revenue share (Pareto / 80-20 analysis)
WITH p AS (
    SELECT Product_Name, SUM(Sales) AS s FROM sales GROUP BY Product_Name
)
SELECT Product_Name, s AS Total_Sales,
       ROUND(SUM(s) OVER (ORDER BY s DESC) / SUM(s) OVER () * 100, 2) AS Cumulative_Pct
FROM p
ORDER BY s DESC;

-- B4: Top 3 products within each category (window function)
SELECT * FROM (
    SELECT Category, Product_Name, SUM(Sales) AS Total_Sales,
           RANK() OVER (PARTITION BY Category ORDER BY SUM(Sales) DESC) AS Rnk
    FROM sales
    GROUP BY Category, Product_Name
) t
WHERE Rnk <= 3;

-- B5: Monthly sales trend
SELECT DATE_FORMAT(Order_Date, '%Y-%m') AS Month,
       SUM(Sales) AS Total_Sales, SUM(Profit) AS Total_Profit
FROM sales
GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
ORDER BY Month;

-- B6: Loss-making products (negative total profit) – should return none or few
SELECT Product_Name, SUM(Profit) AS Total_Profit
FROM sales
GROUP BY Product_Name
HAVING SUM(Profit) < 0;

-- B7: Orders that lost money (heavy discounts)
SELECT Order_ID, Product_Name, Sales, Profit
FROM sales
WHERE Profit < 0
ORDER BY Profit ASC
LIMIT 20;
