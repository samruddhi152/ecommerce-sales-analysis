--create the databse
create database EcommerceSalesDB
GO

-- database_creation_and_check.sql
-- Project 2: E-Commerce Sales Analysis
-- I imported ecommerce_cleaned.csv with the Import Flat File wizard into dbo.ecommercesales.
-- This file only checks the data, it does not change anything.

USE EcommerceSalesDB;
GO

-- 1. did all the rows come in?
SELECT COUNT(*) AS total_rows FROM dbo.ecommercesales;      -- should be 15000

SELECT TOP 10 * FROM dbo.ecommercesales;

-- 2. what data types did the wizard pick?
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'ecommercesales';

-- 3. duplicates
SELECT Order_ID, COUNT(*) AS times
FROM dbo.ecommercesales
GROUP BY Order_ID
HAVING COUNT(*) > 1;

-- 4. nulls in every column
SELECT
    SUM(CASE WHEN Order_ID         IS NULL THEN 1 ELSE 0 END) AS order_id_null,
    SUM(CASE WHEN Order_Date       IS NULL THEN 1 ELSE 0 END) AS order_date_null,
    SUM(CASE WHEN Customer_ID      IS NULL THEN 1 ELSE 0 END) AS customer_id_null,
    SUM(CASE WHEN Product_Category IS NULL THEN 1 ELSE 0 END) AS category_null,
    SUM(CASE WHEN Product_Name     IS NULL THEN 1 ELSE 0 END) AS product_null,
    SUM(CASE WHEN State            IS NULL THEN 1 ELSE 0 END) AS state_null,
    SUM(CASE WHEN City             IS NULL THEN 1 ELSE 0 END) AS city_null,
    SUM(CASE WHEN Payment_Mode     IS NULL THEN 1 ELSE 0 END) AS payment_null,
    SUM(CASE WHEN Quantity         IS NULL THEN 1 ELSE 0 END) AS quantity_null,
    SUM(CASE WHEN Sales_Amount     IS NULL THEN 1 ELSE 0 END) AS sales_null,
    SUM(CASE WHEN Discount         IS NULL THEN 1 ELSE 0 END) AS discount_null,
    SUM(CASE WHEN Profit           IS NULL THEN 1 ELSE 0 END) AS profit_null
FROM dbo.ecommercesales;

-- 5. empty strings or extra spaces in the text columns
SELECT COUNT(*) AS rows_with_space_problem
FROM dbo.ecommercesales
WHERE DATALENGTH(Order_ID)         <> DATALENGTH(LTRIM(RTRIM(Order_ID)))
   OR DATALENGTH(Customer_ID)      <> DATALENGTH(LTRIM(RTRIM(Customer_ID)))
   OR DATALENGTH(Product_Category) <> DATALENGTH(LTRIM(RTRIM(Product_Category)))
   OR DATALENGTH(Product_Name)     <> DATALENGTH(LTRIM(RTRIM(Product_Name)))
   OR DATALENGTH(State)            <> DATALENGTH(LTRIM(RTRIM(State)))
   OR DATALENGTH(City)             <> DATALENGTH(LTRIM(RTRIM(City)))
   OR DATALENGTH(Payment_Mode)     <> DATALENGTH(LTRIM(RTRIM(Payment_Mode)))
   OR Product_Category = '' OR State = '' OR Payment_Mode = '';
-- (used DATALENGTH because SQL Server ignores trailing spaces when comparing with <>)

-- 6. date range
SELECT MIN(Order_Date) AS first_date, MAX(Order_Date) AS last_date
FROM dbo.ecommercesales;

-- 7. weird numbers
SELECT MIN(Quantity)     AS min_qty,   MAX(Quantity)     AS max_qty,
       MIN(Sales_Amount) AS min_sales, MAX(Sales_Amount) AS max_sales,
       MIN(Discount)     AS min_disc,  MAX(Discount)     AS max_disc,
       MIN(Profit)       AS min_profit, MAX(Profit)      AS max_profit
FROM dbo.ecommercesales;

SELECT COUNT(*) AS bad_numbers
FROM dbo.ecommercesales
WHERE Quantity <= 0 OR Sales_Amount <= 0 OR Discount < 0 OR Discount > 1 OR Profit < 0;

-- profit should not be more than sales
SELECT COUNT(*) AS profit_more_than_sales
FROM dbo.ecommercesales
WHERE Profit > Sales_Amount;

-- 8. unique values in the category columns (looking for spelling mistakes)
SELECT Product_Category, COUNT(*) AS rows_count FROM dbo.ecommercesales GROUP BY Product_Category;
SELECT State,            COUNT(*) AS rows_count FROM dbo.ecommercesales GROUP BY State;
SELECT City,             COUNT(*) AS rows_count FROM dbo.ecommercesales GROUP BY City;
SELECT Payment_Mode,     COUNT(*) AS rows_count FROM dbo.ecommercesales GROUP BY Payment_Mode;

-- does one product name appear under more than one category?
SELECT Product_Name, COUNT(DISTINCT Product_Category) AS categories
FROM dbo.ecommercesales
GROUP BY Product_Name
HAVING COUNT(DISTINCT Product_Category) > 1;

-- 9. state and city mismatch (just to see how bad it is)
SELECT State, City, COUNT(*) AS orders
FROM dbo.ecommercesales
GROUP BY State, City
ORDER BY State, City;

/*
Result of my checks:
- 15000 rows, no duplicates, no nulls, no extra spaces
- dates from 2023-01-01 to 2024-12-31
- no negative or zero values
- no spelling problems in category, state or payment mode
- State and City do not match in many rows, so I am only using State for location
Data types still need to be set properly, so I do that in cleaning.sql
*/
