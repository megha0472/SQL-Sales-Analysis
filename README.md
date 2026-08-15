# SQL Sales Analysis

## About the Project

This project analyzes sales transaction data using SQL Server. The project includes data importing, data cleaning, duplicate removal, NULL value handling, and sales analysis to find useful business insights.

## Objective

The main objective of this project is to analyze customer, product, sales, payment, and order data using SQL queries.

## Tools Used

- SQL Server
- SQL Server Management Studio (SSMS)

## Dataset

The dataset contains sales transaction information such as:

- Transaction ID
- Customer details
- Product details
- Quantity
- Price
- Payment mode
- Purchase date
- Order status

## Data Cleaning

The following data cleaning tasks were performed:

- Imported CSV data using `BULK INSERT`
- Checked duplicate records
- Removed duplicate rows
- Checked NULL values
- Removed NULL transaction IDs
- Filled missing customer information
- Fixed missing customer IDs
- Standardized gender values
- Standardized payment modes

## Analysis Performed

- Top 5 delivered products
- Top 5 cancelled products
- Sales by time of day
- Top customers by spending
- Product category revenue
- Cancellation percentage by category
- Return percentage by category
- Payment mode analysis
- Customer age group analysis
- Monthly sales analysis
- Product analysis
- Gender analysis
- Status analysis
- Average order value
- Category and status analysis

## Key Results

- Total transactions: 2,000
- Total quantity sold: 6,087
- Total revenue: ₹59,101,621
- Unique customers: 472
- Unique products: 1,774

## SQL Concepts Used

- SELECT
- WHERE
- GROUP BY
- ORDER BY
- CASE
- COUNT
- SUM
- AVG
- DISTINCT
- CTE
- ROW_NUMBER()
- DATEPART()
- FORMAT()
- TRY_CONVERT()
- UPDATE
- DELETE
- BULK INSERT
- Dynamic SQL

## Project Structure

```text
SQL-Sales-Analysis/
├── sales_analysis.sql
└── README.md