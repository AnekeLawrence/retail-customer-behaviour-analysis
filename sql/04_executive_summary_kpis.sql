-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 4: SQL Business Analysis
-- Section 4.1: Executive Summary and Business KPIs

-- Select the project database

USE retail_customer_behaviour;

-- Confirm the active database

SELECT DATABASE() AS ActiveDatabase;
-- Question 1: What are the overall business performance metrics?

SELECT
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    SUM(Quantity) AS TotalUnitsSold,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    COUNT(DISTINCT StockCode) AS UniqueProducts,
    COUNT(DISTINCT Country) AS TotalCountries
FROM retail_sales;
-- Question 2: What are the average business performance metrics?

SELECT
    ROUND(
        SUM(TotalPrice) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageOrderValue,

    ROUND(
        SUM(Quantity) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageUnitsPerOrder,

    ROUND(
        SUM(TotalPrice) / SUM(Quantity), 2
    ) AS AverageRevenuePerUnit,

    ROUND(
        COUNT(*) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageLinesPerOrder

FROM retail_sales;

-- Question 3: What is the revenue contribution by customer status?

SELECT
    CustomerStatus,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    SUM(Quantity) AS TotalUnitsSold,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
    ROUND(
        SUM(TotalPrice) * 100.0 /
        (SELECT SUM(TotalPrice) FROM retail_sales),
        2
    ) AS RevenuePercentage
FROM retail_sales
GROUP BY CustomerStatus
ORDER BY TotalRevenue DESC;
-- Question 4: What are the overall customer performance metrics?

SELECT
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,

    COUNT(DISTINCT InvoiceNo) AS TotalCustomerOrders,

    ROUND(SUM(TotalPrice), 2) AS TotalCustomerRevenue,

    ROUND(
        SUM(TotalPrice) / COUNT(DISTINCT CustomerID), 2
    ) AS AverageRevenuePerCustomer,

    ROUND(
        COUNT(DISTINCT InvoiceNo) /
        COUNT(DISTINCT CustomerID), 2
    ) AS AverageOrdersPerCustomer,

    ROUND(
        SUM(Quantity) / COUNT(DISTINCT CustomerID), 2
    ) AS AverageUnitsPerCustomer,

    ROUND(
        SUM(TotalPrice) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageCustomerOrderValue

FROM retail_customers;