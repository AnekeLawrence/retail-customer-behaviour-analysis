-- =====================================================
-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 3: SQL Business Analysis
-- Section 8: Customer Behaviour Analysis
-- =====================================================

USE retail_customer_behaviour;

-- Objective:
-- Analyse customer purchasing behaviour, spending,
-- purchase frequency, loyalty, repeat purchases
-- and customer revenue concentration.
-- =====================================================

-- Question 24: What is the overall customer
-- purchasing behaviour?

WITH CustomerPerformance AS (
    SELECT
        CustomerID,
        COUNT(DISTINCT InvoiceNo) AS TotalOrders,
        SUM(Quantity) AS TotalUnitsPurchased,
        SUM(TotalPrice) AS TotalSpent

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
)

SELECT
    COUNT(*) AS TotalCustomers,

    SUM(TotalOrders) AS TotalCustomerOrders,

    SUM(TotalUnitsPurchased) AS TotalUnitsPurchased,

    ROUND(SUM(TotalSpent), 2) AS TotalCustomerRevenue,

    ROUND(AVG(TotalOrders), 2) AS AverageOrdersPerCustomer,

    ROUND(AVG(TotalSpent), 2) AS AverageSpendPerCustomer,

    ROUND(AVG(TotalUnitsPurchased), 2)
        AS AverageUnitsPerCustomer,

    ROUND(MAX(TotalSpent), 2) AS HighestCustomerSpend,

    ROUND(MIN(TotalSpent), 2) AS LowestCustomerSpend

FROM CustomerPerformance;

-- Question 25: Who are the top 10 customers by revenue?

WITH CustomerRevenue AS (
    SELECT
        CustomerID,

        COUNT(DISTINCT InvoiceNo) AS TotalOrders,

        SUM(Quantity) AS TotalUnitsPurchased,

        SUM(TotalPrice) AS TotalSpent,

        MIN(InvoiceDate) AS FirstPurchaseDate,

        MAX(InvoiceDate) AS LastPurchaseDate

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
)

SELECT
    CustomerID,

    TotalOrders,

    TotalUnitsPurchased,

    ROUND(TotalSpent, 2) AS TotalRevenue,

    ROUND(
        TotalSpent / NULLIF(TotalOrders, 0), 2
    ) AS AverageOrderValue,

    ROUND(
        TotalSpent * 100.0 /
        SUM(TotalSpent) OVER (), 2
    ) AS CustomerRevenuePercentage,

    FirstPurchaseDate,

    LastPurchaseDate,

    DATEDIFF(
        LastPurchaseDate,
        FirstPurchaseDate
    ) AS CustomerLifespanDays,

    RANK() OVER (
        ORDER BY TotalSpent DESC
    ) AS CustomerRevenueRank

FROM CustomerRevenue

ORDER BY CustomerRevenueRank, CustomerID

LIMIT 10;

-- Question 26: How many customers are one-time
-- buyers versus repeat buyers?

WITH CustomerOrders AS (
    SELECT
        CustomerID,

        COUNT(DISTINCT InvoiceNo) AS TotalOrders,

        SUM(Quantity) AS TotalUnitsPurchased,

        SUM(TotalPrice) AS TotalSpent

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

CustomerClassification AS (
    SELECT
        *,

        CASE
            WHEN TotalOrders = 1
                THEN 'One-Time Customer'

            ELSE 'Repeat Customer'

        END AS CustomerType

    FROM CustomerOrders
)

SELECT
    CustomerType,

    COUNT(*) AS TotalCustomers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS CustomerPercentage,

    SUM(TotalOrders) AS TotalOrders,

    SUM(TotalUnitsPurchased) AS TotalUnitsPurchased,

    ROUND(SUM(TotalSpent), 2) AS TotalRevenue,

    ROUND(
        SUM(TotalSpent) * 100.0 /
        SUM(SUM(TotalSpent)) OVER (), 2
    ) AS RevenuePercentage,

    ROUND(AVG(TotalSpent), 2) AS AverageSpendPerCustomer,

    ROUND(AVG(TotalOrders), 2) AS AverageOrdersPerCustomer

FROM CustomerClassification

GROUP BY CustomerType

ORDER BY TotalRevenue DESC;

-- Question 27: What is the customer repeat purchase rate?

WITH CustomerOrders AS (
    SELECT
        CustomerID,

        COUNT(DISTINCT InvoiceNo) AS TotalOrders

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
)

SELECT
    COUNT(*) AS TotalCustomers,

    SUM(
        CASE WHEN TotalOrders > 1
            THEN 1 ELSE 0
        END
    ) AS RepeatCustomers,

    SUM(
        CASE WHEN TotalOrders = 1
            THEN 1 ELSE 0
        END
    ) AS OneTimeCustomers,

    ROUND(
        SUM(
            CASE WHEN TotalOrders > 1
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS RepeatPurchaseRate,

    SUM(TotalOrders) AS TotalOrders,

    SUM(TotalOrders - 1) AS RepeatOrders,

    ROUND(
        SUM(TotalOrders - 1) * 100.0 /
        NULLIF(SUM(TotalOrders), 0), 2
    ) AS RepeatOrderRate

FROM CustomerOrders;

-- Question 28: How frequently do customers purchase?

WITH CustomerFrequency AS (
    SELECT
        CustomerID,

        COUNT(DISTINCT InvoiceNo) AS TotalOrders,

        SUM(Quantity) AS TotalUnitsPurchased,

        SUM(TotalPrice) AS TotalSpent

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

FrequencyClassification AS (
    SELECT
        CustomerID,
        TotalOrders,
        TotalUnitsPurchased,
        TotalSpent,

        CASE
            WHEN TotalOrders = 1
                THEN 'One-Time Buyers'

            WHEN TotalOrders BETWEEN 2 AND 3
                THEN 'Occasional Buyers'

            WHEN TotalOrders BETWEEN 4 AND 5
                THEN 'Regular Buyers'

            WHEN TotalOrders BETWEEN 6 AND 10
                THEN 'Frequent Buyers'

            ELSE 'Highly Frequent Buyers'

        END AS FrequencySegment

    FROM CustomerFrequency
)

SELECT
    FrequencySegment,

    COUNT(*) AS TotalCustomers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS CustomerPercentage,

    SUM(TotalOrders) AS TotalOrders,

    SUM(TotalUnitsPurchased) AS TotalUnitsPurchased,

    ROUND(SUM(TotalSpent), 2) AS TotalRevenue,

    ROUND(
        SUM(TotalSpent) * 100.0 /
        SUM(SUM(TotalSpent)) OVER (), 2
    ) AS RevenuePercentage,

    ROUND(AVG(TotalSpent), 2)
        AS AverageSpendPerCustomer,

    ROUND(AVG(TotalOrders), 2)
        AS AverageOrdersPerCustomer

FROM FrequencyClassification

GROUP BY FrequencySegment

ORDER BY MIN(TotalOrders);

-- Question 29: Customer revenue concentration analysis

WITH CustomerRevenue AS (
    SELECT
        CustomerID,

        COUNT(DISTINCT InvoiceNo) AS TotalOrders,

        SUM(TotalPrice) AS TotalSpent

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

CustomerPareto AS (
    SELECT
        CustomerID,
        TotalOrders,
        TotalSpent,

        ROW_NUMBER() OVER (
            ORDER BY TotalSpent DESC, CustomerID
        ) AS CustomerRank,

        COUNT(*) OVER () AS TotalCustomers,

        SUM(TotalSpent) OVER () AS OverallRevenue,

        SUM(TotalSpent) OVER (
            ORDER BY TotalSpent DESC, CustomerID
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS CumulativeRevenue

    FROM CustomerRevenue
)

SELECT
    MAX(TotalCustomers) AS TotalCustomers,

    MIN(
        CASE
            WHEN CumulativeRevenue >= OverallRevenue * 0.80
            THEN CustomerRank
        END
    ) AS CustomersGenerating80Percent,

    ROUND(
        MIN(
            CASE
                WHEN CumulativeRevenue >= OverallRevenue * 0.80
                THEN CustomerRank
            END
        ) * 100.0 / MAX(TotalCustomers), 2
    ) AS CustomerPercentage,

    ROUND(
        SUM(
            CASE
                WHEN CustomerRank <= CEIL(TotalCustomers * 0.20)
                THEN TotalSpent
                ELSE 0
            END
        ) * 100.0 / MAX(OverallRevenue), 2
    ) AS Top20PercentRevenueShare

FROM CustomerPareto;

-- Question 30: Customer retention and inactivity analysis

WITH CustomerActivity AS (
    SELECT
        CustomerID,

        MAX(InvoiceDate) AS LastPurchaseDate,

        COUNT(DISTINCT InvoiceNo) AS TotalOrders,

        SUM(TotalPrice) AS TotalSpent,

        DATEDIFF(
            (SELECT MAX(InvoiceDate) FROM retail_sales),
            MAX(InvoiceDate)
        ) AS DaysSinceLastPurchase

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

CustomerRetention AS (
    SELECT
        CustomerID,
        LastPurchaseDate,
        TotalOrders,
        TotalSpent,
        DaysSinceLastPurchase,

        CASE
            WHEN DaysSinceLastPurchase <= 30
                THEN 'Active Customers'

            WHEN DaysSinceLastPurchase <= 60
                THEN 'Recently Active Customers'

            WHEN DaysSinceLastPurchase <= 90
                THEN 'At-Risk Customers'

            WHEN DaysSinceLastPurchase <= 180
                THEN 'Inactive Customers'

            ELSE 'Dormant Customers'

        END AS RetentionStatus

    FROM CustomerActivity
)

SELECT
    RetentionStatus,

    COUNT(*) AS TotalCustomers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS CustomerPercentage,

    SUM(TotalOrders) AS TotalOrders,

    ROUND(SUM(TotalSpent), 2) AS TotalRevenue,

    ROUND(
        SUM(TotalSpent) * 100.0 /
        SUM(SUM(TotalSpent)) OVER (), 2
    ) AS RevenuePercentage,

    ROUND(AVG(TotalSpent), 2)
        AS AverageSpendPerCustomer,

    ROUND(AVG(DaysSinceLastPurchase), 2)
        AS AverageDaysSinceLastPurchase

FROM CustomerRetention

GROUP BY RetentionStatus

ORDER BY MIN(DaysSinceLastPurchase);

-- =====================================================
-- CUSTOMER BEHAVIOUR ANALYSIS: KEY BUSINESS FINDINGS
-- =====================================================

-- 1. The business has 4,338 identified customers
--    generating £8,887,208.89 in total revenue.

-- 2. Customers place an average of 4.27 orders
--    and spend an average of £2,048.69.

-- 3. Repeat customers represent 65.58% of customers
--    and generate 93.09% of identified customer revenue.

-- 4. The repeat order rate is 76.59%, excluding
--    each customer's first order.

-- 5. Highly frequent buyers represent only 7.77%
--    of customers but generate 49.33% of revenue.

-- 6. The top 20% of customers generate 74.68%
--    of identified customer revenue.

-- 7. Approximately 26.05% of customers account
--    for 80% of identified customer revenue.

-- 8. Active customers represent 38.43% of customers
--    and contribute 70.78% of revenue.

-- 9. A total of 1,928 customers have not purchased
--    within the last 60 days of the observation period.

-- 10. Dormant customers represent 19.78%
--     of the identified customer base.


-- =====================================================
-- BUSINESS RECOMMENDATIONS
-- =====================================================

-- 1. Develop loyalty programmes for repeat customers.

-- 2. Prioritise retention of high-value customers.

-- 3. Encourage one-time buyers to make a second purchase.

-- 4. Launch targeted re-engagement campaigns
--    for at-risk and inactive customers.

-- 5. Investigate dormant customer purchasing behaviour.

-- 6. Implement RFM segmentation to improve
--    personalised marketing and customer targeting.


-- =====================================================
-- ANALYTICAL LIMITATIONS
-- =====================================================

-- Customer analysis excludes unidentified customers.

-- Customer activity thresholds are analyst-defined.

-- Inactivity does not necessarily indicate permanent churn.

-- Revenue reflects historical purchasing activity
-- and does not predict future customer spending.

-- =====================================================
-- END OF CUSTOMER BEHAVIOUR ANALYSIS
-- =====================================================