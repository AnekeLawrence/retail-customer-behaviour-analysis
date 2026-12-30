-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 3: SQL Business Analysis
-- Section 4.4: Geographical Sales Analysis

-- Select the project database

USE retail_customer_behaviour;

-- Confirm the active database

SELECT DATABASE() AS ActiveDatabase;

-- Question 18: What is the sales performance by country?

SELECT
    Country,

    COUNT(*) AS TotalRecords,

    COUNT(DISTINCT InvoiceNo) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS UniqueCustomers,

    COUNT(DISTINCT StockCode) AS UniqueProducts,

    SUM(Quantity) AS TotalUnitsSold,

    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,

    ROUND(
        SUM(TotalPrice) /
        COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageOrderValue,

    ROUND(
        SUM(TotalPrice) * 100.0 /
        (SELECT SUM(TotalPrice) FROM retail_sales), 2
    ) AS RevenuePercentage

FROM retail_sales

GROUP BY Country

ORDER BY TotalRevenue DESC;

-- Question 19: Identify and rank the top 10
-- revenue-generating countries

WITH CountryPerformance AS (
    SELECT
        Country,
        COUNT(DISTINCT InvoiceNo) AS TotalOrders,
        COUNT(DISTINCT CustomerID) AS UniqueCustomers,
        SUM(Quantity) AS TotalUnitsSold,
        SUM(TotalPrice) AS TotalRevenue
    FROM retail_sales
    GROUP BY Country
),

RankedCountries AS (
    SELECT
        Country,
        TotalOrders,
        UniqueCustomers,
        TotalUnitsSold,

        ROUND(TotalRevenue, 2) AS CountryRevenue,

        ROUND(
            TotalRevenue /
            NULLIF(TotalOrders, 0), 2
        ) AS AverageOrderValue,

        ROUND(
            TotalRevenue * 100.0 /
            SUM(TotalRevenue) OVER (), 2
        ) AS RevenuePercentage,

        RANK() OVER (
            ORDER BY TotalRevenue DESC
        ) AS RevenueRank

    FROM CountryPerformance
)

SELECT *
FROM RankedCountries
ORDER BY RevenueRank, Country
LIMIT 10;

-- Question 20: Compare UK and international markets

WITH MarketPerformance AS (
    SELECT
        CASE
            WHEN Country = 'United Kingdom'
                THEN 'Domestic Market'
            ELSE 'International Market'
        END AS MarketSegment,

        COUNT(DISTINCT Country) AS TotalCountries,

        COUNT(*) AS TotalRecords,

        COUNT(DISTINCT InvoiceNo) AS TotalOrders,

        COUNT(DISTINCT CustomerID) AS UniqueCustomers,

        SUM(Quantity) AS TotalUnitsSold,

        SUM(TotalPrice) AS TotalRevenue

    FROM retail_sales

    GROUP BY MarketSegment
)

SELECT
    MarketSegment,
    TotalCountries,
    TotalRecords,
    TotalOrders,
    UniqueCustomers,
    TotalUnitsSold,

    ROUND(TotalRevenue, 2) AS TotalRevenue,

    ROUND(
        TotalRevenue / NULLIF(TotalOrders, 0), 2
    ) AS AverageOrderValue,

    ROUND(
        TotalRevenue * 100.0 /
        SUM(TotalRevenue) OVER (), 2
    ) AS RevenuePercentage,

    ROUND(
        TotalOrders * 100.0 /
        SUM(TotalOrders) OVER (), 2
    ) AS OrderPercentage

FROM MarketPerformance

ORDER BY TotalRevenue DESC;

-- Question 21: Which countries have the highest
-- average order value?

SELECT
    Country,

    COUNT(DISTINCT CustomerID) AS UniqueCustomers,

    COUNT(DISTINCT InvoiceNo) AS TotalOrders,

    SUM(Quantity) AS TotalUnitsSold,

    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,

    ROUND(
        SUM(TotalPrice) /
        NULLIF(COUNT(DISTINCT InvoiceNo), 0), 2
    ) AS AverageOrderValue,

    ROUND(
        SUM(Quantity) /
        NULLIF(COUNT(DISTINCT InvoiceNo), 0), 2
    ) AS AverageUnitsPerOrder,

    ROUND(
        SUM(TotalPrice) /
        NULLIF(COUNT(DISTINCT CustomerID), 0), 2
    ) AS RevenuePerIdentifiedCustomer

FROM retail_sales

GROUP BY Country

HAVING COUNT(DISTINCT InvoiceNo) >= 20

ORDER BY AverageOrderValue DESC;

-- Question 22: Analyse geographical revenue concentration

WITH CountryRevenue AS (
    SELECT
        Country,
        SUM(TotalPrice) AS TotalRevenue
    FROM retail_sales
    GROUP BY Country
),

GeographicalConcentration AS (
    SELECT
        Country,
        TotalRevenue,

        ROW_NUMBER() OVER (
            ORDER BY TotalRevenue DESC, Country
        ) AS CountryRank,

        SUM(TotalRevenue) OVER (
            ORDER BY TotalRevenue DESC, Country
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS CumulativeRevenue,

        SUM(TotalRevenue) OVER () AS OverallRevenue,

        COUNT(*) OVER () AS TotalCountries

    FROM CountryRevenue
)

SELECT
    CountryRank,
    Country,

    ROUND(TotalRevenue, 2) AS CountryRevenue,

    ROUND(
        TotalRevenue * 100.0 / OverallRevenue, 2
    ) AS RevenuePercentage,

    ROUND(
        CountryRank * 100.0 / TotalCountries, 2
    ) AS CumulativeCountryPercentage,

    ROUND(CumulativeRevenue, 2) AS CumulativeRevenue,

    ROUND(
        CumulativeRevenue * 100.0 / OverallRevenue, 2
    ) AS CumulativeRevenuePercentage

FROM GeographicalConcentration

ORDER BY CountryRank;

-- Question 23: Identify international market opportunities

WITH InternationalMarkets AS (
    SELECT
        Country,

        COUNT(DISTINCT CustomerID) AS UniqueCustomers,

        COUNT(DISTINCT InvoiceNo) AS TotalOrders,

        SUM(Quantity) AS TotalUnitsSold,

        SUM(TotalPrice) AS TotalRevenue,

        SUM(TotalPrice) /
        NULLIF(COUNT(DISTINCT InvoiceNo), 0)
        AS AverageOrderValue

    FROM retail_sales

    WHERE Country NOT IN (
        'United Kingdom',
        'Unspecified',
        'European Community'
    )

    GROUP BY Country

    HAVING COUNT(DISTINCT InvoiceNo) >= 20
),

MarketScores AS (
    SELECT
        *,

        PERCENT_RANK() OVER (
            ORDER BY TotalRevenue
        ) AS RevenueScore,

        PERCENT_RANK() OVER (
            ORDER BY TotalOrders
        ) AS OrderScore,

        PERCENT_RANK() OVER (
            ORDER BY UniqueCustomers
        ) AS CustomerScore,

        PERCENT_RANK() OVER (
            ORDER BY AverageOrderValue
        ) AS OrderValueScore

    FROM InternationalMarkets
)

SELECT
    Country,
    UniqueCustomers,
    TotalOrders,
    TotalUnitsSold,

    ROUND(TotalRevenue, 2) AS TotalRevenue,

    ROUND(AverageOrderValue, 2) AS AverageOrderValue,

    ROUND(
        (
            RevenueScore * 0.35 +
            OrderScore * 0.25 +
            CustomerScore * 0.20 +
            OrderValueScore * 0.20
        ) * 100, 2
    ) AS MarketOpportunityScore

FROM MarketScores

ORDER BY MarketOpportunityScore DESC, Country;

-- =====================================================
-- GEOGRAPHICAL SALES ANALYSIS: KEY BUSINESS FINDINGS
-- =====================================================

-- 1. The United Kingdom generates 84.59% of total revenue,
--    indicating significant geographical dependency.

-- 2. International markets contribute 15.41% of revenue.

-- 3. International average order value is GBP 845.11,
--    compared with GBP 499.57 in the domestic market.

-- 4. The top five geographical markets account for
--    94.05% of total revenue.

-- 5. Germany, Netherlands and France rank highest
--    in the weighted market opportunity model.

-- 6. Netherlands and Ireland require further customer
--    concentration analysis.

-- 7. Management should investigate international
--    expansion opportunities to diversify revenue.

-- LIMITATION:
-- Market opportunity scores are based on historical
-- performance and analyst-defined weights.
-- They do not predict future market growth.

-- =====================================================
-- END OF GEOGRAPHICAL SALES ANALYSIS
-- =====================================================