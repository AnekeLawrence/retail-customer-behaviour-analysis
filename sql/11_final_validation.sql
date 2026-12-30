-- ==================================================
-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Section 11: Final SQL Validation
-- ==================================================

USE retail_customer_behaviour;

SELECT
    COUNT(*) AS TotalTransactionRows,

    COUNT(DISTINCT InvoiceNo) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

    COUNT(DISTINCT StockCode) AS TotalProducts,

    COUNT(DISTINCT Country) AS TotalCountries,

    COUNT(CustomerID) AS IdentifiedCustomerRows,

    COUNT(*) - COUNT(CustomerID)
        AS UnidentifiedCustomerRows,

    SUM(Quantity) AS TotalUnitsSold,

    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,

    DATE(MIN(InvoiceDate)) AS FirstTransactionDate,

    DATE(MAX(InvoiceDate)) AS LastTransactionDate

FROM retail_sales;