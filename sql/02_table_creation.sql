-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 3: SQL Database Development
-- Section 2: Database Table Creation

-- Select the project database
USE retail_customer_behaviour;

-- Confirm the active database
SELECT DATABASE() AS ActiveDatabase;
-- Create the retail sales table

CREATE TABLE IF NOT EXISTS retail_sales (
    TransactionID BIGINT AUTO_INCREMENT PRIMARY KEY,
    InvoiceNo VARCHAR(20) NOT NULL,
    StockCode VARCHAR(30) NOT NULL,
    Description TEXT NOT NULL,
    Quantity INT NOT NULL,
    InvoiceDate DATETIME NOT NULL,
    UnitPrice DECIMAL(15,4) NOT NULL,
    CustomerID INT NULL,
    Country VARCHAR(100) NOT NULL,
    TransactionType VARCHAR(30) NOT NULL,
    TotalPrice DECIMAL(18,4) NOT NULL,
    Year SMALLINT NOT NULL,
    Month TINYINT NOT NULL,
    MonthName VARCHAR(15) NOT NULL,
    Day TINYINT NOT NULL,
    DayName VARCHAR(15) NOT NULL,
    Quarter TINYINT NOT NULL,
    Hour TINYINT NOT NULL,
    YearMonth CHAR(7) NOT NULL,
    DayType VARCHAR(20) NOT NULL,
    CustomerStatus VARCHAR(30) NOT NULL
);
-- Verify that the table was created

SHOW TABLES;

-- Inspect the table structure

DESCRIBE retail_sales;
-- Create the retail customers table
-- Copy the structure of the retail sales table

CREATE TABLE IF NOT EXISTS retail_customers
LIKE retail_sales;
-- Enforce customer identification

ALTER TABLE retail_customers
MODIFY COLUMN CustomerID INT NOT NULL;
-- Verify both analytical tables

SHOW TABLES;

-- Inspect the customer table structure

DESCRIBE retail_customers;
-- Section 2.7: Database Indexing

-- Create indexes for retail sales analysis

CREATE INDEX idx_sales_invoice
ON retail_sales (InvoiceNo);

CREATE INDEX idx_sales_date
ON retail_sales (InvoiceDate);

CREATE INDEX idx_sales_product
ON retail_sales (StockCode);

CREATE INDEX idx_sales_country
ON retail_sales (Country);

CREATE INDEX idx_sales_customer
ON retail_sales (CustomerID);
-- Verify retail sales indexes

SHOW INDEX FROM retail_sales;
-- Create indexes for customer behaviour analysis

CREATE INDEX idx_customers_customer
ON retail_customers (CustomerID);

CREATE INDEX idx_customers_invoice
ON retail_customers (InvoiceNo);

CREATE INDEX idx_customers_date
ON retail_customers (InvoiceDate);

CREATE INDEX idx_customers_country
ON retail_customers (Country);
-- Verify retail customer indexes

SHOW INDEX FROM retail_customers;
-- Section 2.8: Final Table Validation

SELECT
    TABLE_NAME,
    COUNT(*) AS TotalColumns,
    SUM(COLUMN_KEY = 'PRI') AS PrimaryKeys
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'retail_customer_behaviour'
    AND TABLE_NAME IN ('retail_sales', 'retail_customers')
GROUP BY TABLE_NAME;
-- Validate the number of indexes in each table

SELECT
    TABLE_NAME,
    COUNT(DISTINCT INDEX_NAME) AS TotalIndexes
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'retail_customer_behaviour'
    AND TABLE_NAME IN ('retail_sales', 'retail_customers')
GROUP BY TABLE_NAME;
-- Validate customer identification constraints

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'retail_customer_behaviour'
    AND TABLE_NAME IN ('retail_sales', 'retail_customers')
    AND COLUMN_NAME = 'CustomerID';
-- Confirm that both tables are empty before data import

SELECT
    'retail_sales' AS TableName,
    COUNT(*) AS TotalRows
FROM retail_sales

UNION ALL

SELECT
    'retail_customers' AS TableName,
    COUNT(*) AS TotalRows
FROM retail_customers;