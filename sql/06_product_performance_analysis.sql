-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 4: SQL Business Analysis
-- Section 4.3: Product Performance Analysis

-- Select the project database

USE retail_customer_behaviour;

-- Confirm the active database

SELECT DATABASE() AS ActiveDatabase;

-- Question 12: What are the top 10 products by revenue?

SELECT
    StockCode,
    MAX(Description) AS ProductName,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    SUM(Quantity) AS TotalUnitsSold,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
    ROUND(
        SUM(TotalPrice) * 100.0 /
        (SELECT SUM(TotalPrice) FROM retail_sales),
        2
    ) AS RevenuePercentage
FROM retail_sales
GROUP BY StockCode
ORDER BY TotalRevenue DESC
LIMIT 10;

-- Question 13: What are the top 10 products by quantity sold?

SELECT
    StockCode,
    MAX(Description) AS ProductName,
    SUM(Quantity) AS TotalUnitsSold,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
    ROUND(
        SUM(TotalPrice) / NULLIF(SUM(Quantity), 0),
        2
    ) AS AverageRevenuePerUnit
FROM retail_sales
WHERE StockCode NOT IN ('DOT', 'POST', 'M')
GROUP BY StockCode
ORDER BY TotalUnitsSold DESC
LIMIT 10;

-- Question 14: What is the revenue contribution of each product?

WITH ProductRevenue AS (
    SELECT
        StockCode,
        MAX(Description) AS ProductName,
        SUM(Quantity) AS TotalUnitsSold,
        COUNT(DISTINCT InvoiceNo) AS TotalOrders,
        SUM(TotalPrice) AS TotalRevenue
    FROM retail_sales
    WHERE StockCode NOT IN ('DOT', 'POST', 'M')
    GROUP BY StockCode
)

SELECT
    StockCode,
    ProductName,
    TotalUnitsSold,
    TotalOrders,
    ROUND(TotalRevenue, 2) AS ProductRevenue,
    ROUND(
        TotalRevenue * 100.0 /
        SUM(TotalRevenue) OVER (), 4
    ) AS RevenueContributionPercentage,
    RANK() OVER (
        ORDER BY TotalRevenue DESC
    ) AS RevenueRank
FROM ProductRevenue
ORDER BY RevenueRank;

-- Question 15: Pareto analysis of product revenue (80/20 rule)

WITH ProductRevenue AS (
    SELECT
        StockCode,
        MAX(Description) AS ProductName,
        SUM(TotalPrice) AS TotalRevenue
    FROM retail_sales
    WHERE StockCode NOT IN ('DOT', 'POST', 'M')
    GROUP BY StockCode
),

ParetoAnalysis AS (
    SELECT
        StockCode,
        ProductName,
        TotalRevenue,

        ROW_NUMBER() OVER (
            ORDER BY TotalRevenue DESC, StockCode
        ) AS ProductRank,

        COUNT(*) OVER () AS TotalProducts,

        SUM(TotalRevenue) OVER () AS OverallRevenue,

        SUM(TotalRevenue) OVER (
            ORDER BY TotalRevenue DESC, StockCode
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS CumulativeRevenue

    FROM ProductRevenue
)

SELECT
    ProductRank,
    StockCode,
    ProductName,
    ROUND(TotalRevenue, 2) AS ProductRevenue,

    ROUND(
        ProductRank * 100.0 / TotalProducts, 2
    ) AS CumulativeProductPercentage,

    ROUND(CumulativeRevenue, 2) AS CumulativeRevenue,

    ROUND(
        CumulativeRevenue * 100.0 / OverallRevenue, 2
    ) AS CumulativeRevenuePercentage

FROM ParetoAnalysis
ORDER BY ProductRank;

-- Question 15.1: Determine the exact Pareto threshold

WITH ProductRevenue AS (
    SELECT
        StockCode,
        SUM(TotalPrice) AS TotalRevenue
    FROM retail_sales
    WHERE StockCode NOT IN ('DOT', 'POST', 'M')
    GROUP BY StockCode
),

ParetoAnalysis AS (
    SELECT
        StockCode,
        TotalRevenue,

        ROW_NUMBER() OVER (
            ORDER BY TotalRevenue DESC, StockCode
        ) AS ProductRank,

        COUNT(*) OVER () AS TotalProducts,

        SUM(TotalRevenue) OVER () AS OverallRevenue,

        SUM(TotalRevenue) OVER (
            ORDER BY TotalRevenue DESC, StockCode
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS CumulativeRevenue

    FROM ProductRevenue
)

SELECT
    MAX(TotalProducts) AS TotalProducts,

    MIN(
        CASE
            WHEN CumulativeRevenue >= OverallRevenue * 0.80
            THEN ProductRank
        END
    ) AS ProductsGenerating80Percent,

    ROUND(
        MIN(
            CASE
                WHEN CumulativeRevenue >= OverallRevenue * 0.80
                THEN ProductRank
            END
        ) * 100.0 / MAX(TotalProducts), 2
    ) AS ProductPercentage,

    ROUND(
        SUM(
            CASE
                WHEN ProductRank <= CEIL(TotalProducts * 0.20)
                THEN TotalRevenue
                ELSE 0
            END
        ) * 100.0 / MAX(OverallRevenue), 2
    ) AS Top20PercentRevenueShare

FROM ParetoAnalysis;

-- Question 16: Classify products using ABC Analysis

WITH ProductRevenue AS (
    SELECT
        StockCode,
        MAX(Description) AS ProductName,
        SUM(Quantity) AS TotalUnitsSold,
        SUM(TotalPrice) AS TotalRevenue
    FROM retail_sales
    WHERE StockCode NOT IN ('DOT', 'POST', 'M')
    GROUP BY StockCode
),

CumulativeAnalysis AS (
    SELECT
        StockCode,
        ProductName,
        TotalUnitsSold,
        TotalRevenue,

        SUM(TotalRevenue) OVER () AS OverallRevenue,

        SUM(TotalRevenue) OVER (
            ORDER BY TotalRevenue DESC, StockCode
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS CumulativeRevenue

    FROM ProductRevenue
)

SELECT
    StockCode,
    ProductName,
    TotalUnitsSold,
    ROUND(TotalRevenue, 2) AS ProductRevenue,

    ROUND(
        CumulativeRevenue * 100.0 / OverallRevenue, 2
    ) AS CumulativeRevenuePercentage,

    CASE
        WHEN CumulativeRevenue - TotalRevenue
            < OverallRevenue * 0.80
            THEN 'A - High Value'

        WHEN CumulativeRevenue - TotalRevenue
            < OverallRevenue * 0.95
            THEN 'B - Medium Value'

        ELSE 'C - Low Value'
    END AS ProductCategory

FROM CumulativeAnalysis
ORDER BY TotalRevenue DESC, StockCode;

-- Question 16.1: Summarise ABC product classification

WITH ProductRevenue AS (
    SELECT
        StockCode,
        SUM(Quantity) AS TotalUnitsSold,
        SUM(TotalPrice) AS TotalRevenue
    FROM retail_sales
    WHERE StockCode NOT IN ('DOT', 'POST', 'M')
    GROUP BY StockCode
),

CumulativeAnalysis AS (
    SELECT
        StockCode,
        TotalUnitsSold,
        TotalRevenue,

        SUM(TotalRevenue) OVER () AS OverallRevenue,

        SUM(TotalRevenue) OVER (
            ORDER BY TotalRevenue DESC, StockCode
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS CumulativeRevenue

    FROM ProductRevenue
),

ABCClassification AS (
    SELECT
        StockCode,
        TotalUnitsSold,
        TotalRevenue,

        CASE
            WHEN CumulativeRevenue - TotalRevenue
                < OverallRevenue * 0.80
                THEN 'A - High Value'

            WHEN CumulativeRevenue - TotalRevenue
                < OverallRevenue * 0.95
                THEN 'B - Medium Value'

            ELSE 'C - Low Value'
        END AS ProductCategory

    FROM CumulativeAnalysis
)

SELECT
    ProductCategory,

    COUNT(*) AS TotalProducts,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS ProductPercentage,

    SUM(TotalUnitsSold) AS TotalUnitsSold,

    ROUND(SUM(TotalRevenue), 2) AS CategoryRevenue,

    ROUND(
        SUM(TotalRevenue) * 100.0 /
        SUM(SUM(TotalRevenue)) OVER (), 2
    ) AS RevenuePercentage,

    ROUND(
        AVG(TotalRevenue), 2
    ) AS AverageRevenuePerProduct

FROM ABCClassification
GROUP BY ProductCategory
ORDER BY ProductCategory;

-- Question 17: Identify the 20 lowest-performing
-- products by revenue

SELECT
    StockCode,
    MAX(Description) AS ProductName,

    SUM(Quantity) AS TotalUnitsSold,

    COUNT(DISTINCT InvoiceNo) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS UniqueCustomers,

    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,

    ROUND(
        SUM(TotalPrice) /
        NULLIF(SUM(Quantity), 0), 2
    ) AS AverageRevenuePerUnit,

    MIN(InvoiceDate) AS FirstSaleDate,

    MAX(InvoiceDate) AS LastSaleDate,

    DATEDIFF(
        (SELECT MAX(InvoiceDate) FROM retail_sales),
        MAX(InvoiceDate)
    ) AS DaysSinceLastSale

FROM retail_sales

WHERE StockCode NOT IN ('DOT', 'POST', 'M')

GROUP BY StockCode

ORDER BY TotalRevenue ASC, StockCode

LIMIT 20;

-- Investigate unusually low revenue for stock code PADS

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    UnitPrice,
    TotalPrice,
    InvoiceDate,
    CustomerID
FROM retail_sales
WHERE StockCode = 'PADS'
ORDER BY InvoiceDate;

-- Data Quality Investigation Conclusion:
-- StockCode PADS contains three valid transactions.
-- Each transaction has a unit price of 0.0010.
-- Actual combined revenue is 0.0030.
-- Rounding to two decimal places displays 0.00.
-- The original reason for the low price is unknown.
-- Records are retained to preserve data integrity.
-- No data modification is required.

-- End of Section 4.3: Product Performance Analysis