-- cleaning.sql
-- databse_creation_and_check.sql did not show any big problems (no nulls, no duplicates, no spelling issues),
-- but I still want a final table with the correct data types and a few helper columns,
-- so I build it here from dbo.ecommercesales. The raw import table stays untouched.

USE EcommerceSalesDB;
GO

IF OBJECT_ID('dbo.sales_clean', 'U') IS NOT NULL
    DROP TABLE dbo.sales_clean;
GO

-- trim text, set proper data types, keep only one row per Order_ID
WITH typed AS (
    SELECT
        LTRIM(RTRIM(Order_ID))                    AS Order_ID,
        TRY_CAST(Order_Date AS DATE)              AS Order_Date,
        LTRIM(RTRIM(Customer_ID))                 AS Customer_ID,
        LTRIM(RTRIM(Product_Category))            AS Product_Category,
        LTRIM(RTRIM(Product_Name))                AS Product_Name,
        LTRIM(RTRIM(State))                       AS State,
        LTRIM(RTRIM(City))                        AS City,
        LTRIM(RTRIM(Payment_Mode))                AS Payment_Mode,
        TRY_CAST(Quantity     AS INT)             AS Quantity,
        TRY_CAST(Sales_Amount AS DECIMAL(12,2))   AS Sales_Amount,
        TRY_CAST(Discount     AS DECIMAL(5,2))    AS Discount,
        TRY_CAST(Profit       AS DECIMAL(12,2))   AS Profit
    FROM dbo.ecommercesales
),
numbered AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY Order_ID ORDER BY Order_Date) AS rn
    FROM typed
)
SELECT
    Order_ID, Order_Date, Customer_ID, Product_Category, Product_Name,
    State, City, Payment_Mode, Quantity, Sales_Amount, Discount, Profit,
    YEAR(Order_Date)             AS Order_Year,
    MONTH(Order_Date)            AS Order_Month,
    DATENAME(MONTH, Order_Date)  AS Month_Name
INTO dbo.sales_clean
FROM numbered
WHERE rn = 1
  AND Order_ID IS NOT NULL
  AND Order_Date IS NOT NULL
  AND Sales_Amount > 0
  AND Quantity > 0;
GO

ALTER TABLE dbo.sales_clean ALTER COLUMN Order_ID VARCHAR(20) NOT NULL;
ALTER TABLE dbo.sales_clean ADD CONSTRAINT PK_sales_clean PRIMARY KEY (Order_ID);
GO

-- did I lose any rows? both numbers should be 15000
SELECT
    (SELECT COUNT(*) FROM dbo.ecommercesales) AS rows_before,
    (SELECT COUNT(*) FROM dbo.sales_clean)     AS rows_after;

-- quick look at the final table
SELECT TOP 10 * FROM dbo.sales_clean ORDER BY Order_Date;

SELECT MIN(Order_Date) AS first_date, MAX(Order_Date) AS last_date FROM dbo.sales_clean;
