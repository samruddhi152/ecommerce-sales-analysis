-- analysis.sql
-- Project 2: E-Commerce Sales Analysis
-- All queries run on dbo.sales_clean (made in cleaning.sql)

USE EcommerceSalesDB;
GO

-------------------------------------------------------
-- STEP 2: KPIs
-------------------------------------------------------

SELECT
    SUM(Sales_Amount)                          AS total_sales,
    SUM(Profit)                                AS total_profit,
    COUNT(DISTINCT Order_ID)                   AS total_orders,
    CAST(AVG(Discount) * 100 AS DECIMAL(5,2))  AS avg_discount_pct,
    SUM(Quantity)                              AS total_quantity
FROM dbo.sales_clean;

-- extra numbers I wanted for the dashboard
SELECT
    CAST(SUM(Profit) * 100.0 / SUM(Sales_Amount) AS DECIMAL(5,2)) AS profit_margin_pct,
    CAST(AVG(Sales_Amount) AS DECIMAL(10,2))                      AS avg_order_value,
    COUNT(DISTINCT Customer_ID)                                   AS unique_customers
FROM dbo.sales_clean;


-------------------------------------------------------
-- STEP 3: BUSINESS INSIGHTS
-------------------------------------------------------

-- sales by state
SELECT State,
       SUM(Sales_Amount) AS total_sales,
       SUM(Profit)       AS total_profit,
       COUNT(*)          AS orders,
       CAST(SUM(Sales_Amount) * 100.0 / SUM(SUM(Sales_Amount)) OVER () AS DECIMAL(5,2)) AS sales_pct
FROM dbo.sales_clean
GROUP BY State
ORDER BY total_sales DESC;

-- sales by category
SELECT Product_Category,
       SUM(Sales_Amount) AS total_sales,
       SUM(Quantity)     AS units_sold,
       COUNT(*)          AS orders,
       CAST(SUM(Sales_Amount) * 100.0 / SUM(SUM(Sales_Amount)) OVER () AS DECIMAL(5,2)) AS sales_pct
FROM dbo.sales_clean
GROUP BY Product_Category
ORDER BY total_sales DESC;

-- top 10 products by sales
SELECT TOP 10
       Product_Name,
       Product_Category,
       SUM(Sales_Amount) AS total_sales,
       SUM(Quantity)     AS units_sold
FROM dbo.sales_clean
GROUP BY Product_Name, Product_Category
ORDER BY total_sales DESC;

-- payment mode
SELECT Payment_Mode,
       COUNT(*) AS orders,
       CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS orders_pct,
       SUM(Sales_Amount) AS total_sales
FROM dbo.sales_clean
GROUP BY Payment_Mode
ORDER BY orders DESC;

-- profit by category (also margin, because profit alone can be misleading)
SELECT Product_Category,
       SUM(Profit)       AS total_profit,
       SUM(Sales_Amount) AS total_sales,
       CAST(SUM(Profit) * 100.0 / SUM(Sales_Amount) AS DECIMAL(5,2)) AS margin_pct
FROM dbo.sales_clean
GROUP BY Product_Category
ORDER BY total_profit DESC;

-- monthly sales trend
SELECT Order_Year,
       Order_Month,
       Month_Name,
       SUM(Sales_Amount) AS total_sales,
       COUNT(*)          AS orders
FROM dbo.sales_clean
GROUP BY Order_Year, Order_Month, Month_Name
ORDER BY Order_Year, Order_Month;


-------------------------------------------------------
-- BUSINESS QUESTIONS
-------------------------------------------------------

-- Q1. which state has the highest sales?
SELECT TOP 1 State, SUM(Sales_Amount) AS total_sales
FROM dbo.sales_clean
GROUP BY State
ORDER BY total_sales DESC;

-- Q2. which category is the most profitable?
SELECT TOP 1 Product_Category, SUM(Profit) AS total_profit
FROM dbo.sales_clean
GROUP BY Product_Category
ORDER BY total_profit DESC;

-- Q3. which products bring the highest revenue? (top 5)
SELECT TOP 5 Product_Name, SUM(Sales_Amount) AS revenue
FROM dbo.sales_clean
GROUP BY Product_Name
ORDER BY revenue DESC;

-- Q4. which payment method is used the most?
SELECT TOP 1 Payment_Mode, COUNT(*) AS times_used
FROM dbo.sales_clean
GROUP BY Payment_Mode
ORDER BY times_used DESC;

-- Q5. monthly trend with change from the previous month
WITH monthly AS (
    SELECT DATEFROMPARTS(Order_Year, Order_Month, 1) AS month_start,
           SUM(Sales_Amount) AS total_sales
    FROM dbo.sales_clean
    GROUP BY Order_Year, Order_Month
)
SELECT month_start,
       total_sales,
       LAG(total_sales) OVER (ORDER BY month_start) AS prev_month_sales,
       CAST((total_sales - LAG(total_sales) OVER (ORDER BY month_start)) * 100.0
            / NULLIF(LAG(total_sales) OVER (ORDER BY month_start), 0) AS DECIMAL(6,2)) AS change_pct
FROM monthly
ORDER BY month_start;


-------------------------------------------------------
-- EXTRA CHECKS (for the summary)
-------------------------------------------------------

-- 2023 vs 2024
SELECT Order_Year,
       SUM(Sales_Amount) AS total_sales,
       SUM(Profit)       AS total_profit,
       COUNT(*)          AS orders
FROM dbo.sales_clean
GROUP BY Order_Year
ORDER BY Order_Year;

-- weakest and strongest calendar months over both years
SELECT Order_Month,
       DATENAME(MONTH, DATEFROMPARTS(2000, Order_Month, 1)) AS month_name,
       SUM(Sales_Amount) AS total_sales
FROM dbo.sales_clean
GROUP BY Order_Month
ORDER BY total_sales DESC;

-- does a higher discount reduce profit margin?
SELECT CASE WHEN Discount < 0.10 THEN '0-9%'
            WHEN Discount < 0.20 THEN '10-19%'
            ELSE '20-30%' END AS discount_band,
       COUNT(*) AS orders,
       CAST(SUM(Profit) * 100.0 / SUM(Sales_Amount) AS DECIMAL(5,2)) AS margin_pct
FROM dbo.sales_clean
GROUP BY CASE WHEN Discount < 0.10 THEN '0-9%'
              WHEN Discount < 0.20 THEN '10-19%'
              ELSE '20-30%' END
ORDER BY discount_band;
