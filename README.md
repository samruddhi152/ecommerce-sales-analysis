[README.md](https://github.com/user-attachments/files/36864144/README.md)
# E-Commerce Sales Analysis (Data Analyst Project 2)

Mentor: Tarun Kumar
Tools: Excel, SQL Server (SSMS), Power BI

## About the project

This project is about analysing the sales data of an e-commerce company. The dataset has 15,000 orders from January 2023 to December 2024. I cleaned the data in Excel, loaded it into SQL Server, checked it again with SQL, did the analysis with queries, and then made a dashboard to show the results.

The goal was to answer these questions:

1. Which state generates the highest sales?
2. Which product category is the most profitable?
3. Which products generate the highest revenue?
4. Which payment method is used the most?
5. What is the monthly sales trend?

## Dataset

15,000 rows and 12 columns.

| Column | What it is |
|---|---|
| Order_ID | Unique id of the order |
| Order_Date | Date of the order |
| Customer_ID | Customer id |
| Product_Category | 5 categories |
| Product_Name | 25 products |
| State | 7 states |
| City | 7 cities |
| Payment_Mode | 5 payment modes |
| Quantity | Units in the order (1 to 5) |
| Sales_Amount | Sales value of the order |
| Discount | Discount given (0 to 0.30) |
| Profit | Profit on the order |

## Folder structure

```
Ecommerce_analysis_project/
├── raw_data/
│   └── Ecommerce_sales_dataset_15000_rows.xlsx
├── cleaned_data/
│   ├── clean_ecommerce_data.xlsx
│   └── clean_ecommerce_sales_data.csv
├── sql/
│   ├── database_creation_and_check.sql
│   ├── cleaning.sql
│   └── analysis.sql
├── dashboard/
│   └── EcommerceSales_Dashboard.pbix
├── Insights_Summary.md
└── README.md
```

## How I did it

**1. Cleaning in Excel**
I made a copy of the raw file, converted the data to a table, and checked for duplicates, blanks, date format, number format, extra spaces and spelling differences. The file was already quite clean, I found no duplicates and no missing values. The steps are written in `Step1_Excel_Cleaning_Steps.md`. I saved the result as `clean_ecommerce_sales_data.csv`.

**2. Import into SQL Server**
I imported the clean CSV into a database called `EcommerceSalesDB` using the SQL Server Import and Export Wizard. The table is `dbo.ecommercesales`.

**3. database_creation_and_check.sql**
Here I only create a databse and checked the data again in SQL: row count, data types, duplicates, nulls, extra spaces, date range, negative values, and the unique values of each text column. Everything matched my Excel checks.

**4. cleaning.sql**
Even though no real problems were found, I made a final table `dbo.sales_clean` from the imported one. In this step I trimmed the text, set the right data types, kept one row per `Order_ID`, added year and month columns, and added a primary key. Row count before and after is the same (15,000).

**5. analysis.sql**
All KPIs, insights and the 5 business questions are answered here, plus a few extra checks (year comparison, discount bands).

**6. Dashboard**
Made in Power BI  with KPI cards for Total Sales and Total Profit, and charts for sales by category, sales by state, top 10 products, monthly sales trend and payment mode.

## Dashboard

I built the dashboard in Power BI, connected to the `sales_clean` table in
SQL Server (`EcommerceSalesDB`). It uses a green and wine colour theme and has
KPI cards (Total Sales, Total Profit, Total Orders, Average Discount), a monthly
sales trend, sales by state, top 10 products, sales and profit by category, and
an orders-by-payment-mode chart. Slicers for year, category and payment mode
let the user filter the whole page.

Files: `dashboard/Ecommerce_Dashboard.pbix`, `dashboard/Dashboard.pdf`.

## Main KPIs

| KPI | Value |
|---|---|
| Total Sales | 49,384,840 |
| Total Profit | 7,377,771 |
| Total Orders | 15,000 |
| Average Discount | 15.01% |
| Total Quantity Sold | 45,191 |

The insights are explained in a separate file: `Insights_Summary.md`.

## How to run it

1. Open SSMS and create a database: `CREATE DATABASE EcommerceSalesDB;`
2. Import `cleaned_data/clean_ecommerce_sales_data.csv` as the table `ecommercesales` (close the CSV in Excel first).
3. Run `check.sql`.
4. Run `cleaning.sql`.
5. Run `analysis.sql`.

## Problems I faced / limitations

- Date format: when saving to CSV, Excel can change the date format, so I set it to `yyyy-mm-dd` before saving.
- Discount column: I formatted Discount as a percentage in Excel, so the CSV had values like `11%`. SQL could not read that as a decimal and every value became NULL. I fixed it by drop the table and perform the wizard again this time i saved discount as decimal in both excel and sql
- Import errors: the wizard failed once because the CSV was still open in Excel, and once because the table already existed. I closed Excel and dropped the empty table before importing again.
- State and City do not match in many rows (for example Uttar Pradesh with Chennai). I could not tell which of the two is correct, so I only used State for the location analysis.
- The numbers are very evenly spread across states, categories and payment modes, so the differences between them are small. I mention this in the summary instead of forcing a big conclusion.
- Only 2 years of data and no customer details other than the id, so I could not do deeper customer analysis.

## What I learned

- How to clean data in Excel and double check it in SQL.
- Using `TRY_CAST`, `ROW_NUMBER`, window functions (`SUM() OVER`, `LAG`) and `GROUP BY` for business questions.
- Why profit margin should be looked at along with total profit.
- Building a dashboard that answers specific business questions.
