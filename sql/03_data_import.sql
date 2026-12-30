-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 3: SQL Database Development
-- Section 3: CSV Data Import

-- Select the project database

USE retail_customer_behaviour;

-- Confirm the active database

SELECT DATABASE() AS ActiveDatabase;
-- Check MySQL bulk data import settings

SHOW GLOBAL VARIABLES LIKE 'local_infile';

SHOW GLOBAL VARIABLES LIKE 'secure_file_priv';
-- Section 3.4: Bulk Data Import
-- Import cleaned retail sales transactions

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/retail_sales_cleaned.csv'
INTO TABLE retail_sales
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    @CustomerID,
    Country,
    TransactionType,
    TotalPrice,
    Year,
    Month,
    MonthName,
    Day,
    DayName,
    Quarter,
    Hour,
    YearMonth,
    DayType,
    CustomerStatus
)
SET CustomerID = NULLIF(@CustomerID, '');
-- Validate imported retail sales records

SELECT
    COUNT(*) AS TotalRecords,
    COUNT(CustomerID) AS IdentifiedRecords,
    SUM(CustomerID IS NULL) AS UnidentifiedRecords
FROM retail_sales;
-- Section 3.5: Import retail customer records

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/retail_customers_cleaned.csv'
INTO TABLE retail_customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    @CustomerID,
    Country,
    TransactionType,
    TotalPrice,
    Year,
    Month,
    MonthName,
    Day,
    DayName,
    Quarter,
    Hour,
    YearMonth,
    DayType,
    CustomerStatus
)
SET CustomerID = NULLIF(@CustomerID, '');
-- Section 3.6: Final Data Integrity Validation

-- Validate imported retail customer records

SELECT
    COUNT(*) AS TotalRecords,
    COUNT(CustomerID) AS IdentifiedRecords,
    SUM(CustomerID IS NULL) AS UnidentifiedRecords,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers
FROM retail_customers;
-- Validate revenue calculation consistency

SELECT
    COUNT(*) AS TotalRecords,
    ROUND(SUM(TotalPrice), 2) AS StoredRevenue,
    ROUND(SUM(Quantity * UnitPrice), 2) AS CalculatedRevenue,
    ROUND(
        SUM(TotalPrice) - SUM(Quantity * UnitPrice), 2
    ) AS RevenueDifference,
    SUM(
        ABS(TotalPrice - Quantity * UnitPrice) > 0.01
    ) AS MismatchedRecords
FROM retail_sales;
-- Validate imported sales business rules

SELECT
    COUNT(*) AS TotalRecords,
    SUM(Quantity <= 0) AS InvalidQuantity,
    SUM(UnitPrice <= 0) AS InvalidUnitPrice,
    SUM(TotalPrice <= 0) AS InvalidRevenue,
    SUM(InvoiceNo LIKE 'C%') AS CancellationRecords
FROM retail_sales;

-- Validate date and time consistency

SELECT
    MIN(InvoiceDate) AS EarliestDate,
    MAX(InvoiceDate) AS LatestDate,
    COUNT(DISTINCT YearMonth) AS TotalMonths,
    SUM(Year <> YEAR(InvoiceDate)) AS InvalidYear,
    SUM(Month <> MONTH(InvoiceDate)) AS InvalidMonth,
    SUM(Day <> DAY(InvoiceDate)) AS InvalidDay,
    SUM(Quarter <> QUARTER(InvoiceDate)) AS InvalidQuarter,
    SUM(Hour <> HOUR(InvoiceDate)) AS InvalidHour
FROM retail_sales;

-- Validate cross-table consistency

SELECT
    'retail_sales' AS TableName,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue
FROM retail_sales
WHERE CustomerID IS NOT NULL

UNION ALL

SELECT
    'retail_customers' AS TableName,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue
FROM retail_customers;

-- Section 3: CSV Data Import Completed
-- Total sales records: 524878
-- Identified customer records: 392692
-- Unidentified customer records: 132186
-- Unique identified customers: 4338
-- Total sales revenue: 10642110.80
-- Identified customer revenue: 8887208.89
-- All executed validation checks passed.
-- WARNING: Do not rerun imports on populated tables.