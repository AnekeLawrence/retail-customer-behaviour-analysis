-- =====================================================
-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 3: SQL Database Development
-- Section 9: RFM Customer Segmentation
-- =====================================================

USE retail_customer_behaviour;

-- OBJECTIVES:
-- 1. Calculate Recency, Frequency and Monetary metrics.
-- 2. Assign RFM scores to individual customers.
-- 3. Classify customers into meaningful segments.
-- 4. Analyse customer segment performance.
-- 5. Develop targeted business recommendations.

-- Question 31: Calculate customer-level RFM metrics

WITH ReferenceDate AS (
    SELECT
        DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
            AS AnalysisDate
    FROM retail_sales
),

CustomerRFM AS (
    SELECT
        CustomerID,

        MIN(InvoiceDate) AS FirstPurchaseDate,

        MAX(InvoiceDate) AS LastPurchaseDate,

        DATEDIFF(
            (SELECT AnalysisDate FROM ReferenceDate),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        ROUND(SUM(TotalPrice), 2) AS Monetary

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
)

SELECT *
FROM CustomerRFM
ORDER BY Monetary DESC, CustomerID;

-- Question 32: Assign RFM scores using NTILE(5)

WITH ReferenceDate AS (
    SELECT
        DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
            AS AnalysisDate
    FROM retail_sales
),

CustomerRFM AS (
    SELECT
        CustomerID,

        DATEDIFF(
            (SELECT AnalysisDate FROM ReferenceDate),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        ROUND(SUM(TotalPrice), 2) AS Monetary

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

RFMScores AS (
    SELECT
        CustomerID,
        Recency,
        Frequency,
        Monetary,

        NTILE(5) OVER (
            ORDER BY Recency DESC, CustomerID
        ) AS RScore,

        NTILE(5) OVER (
            ORDER BY Frequency ASC, CustomerID
        ) AS FScore,

        NTILE(5) OVER (
            ORDER BY Monetary ASC, CustomerID
        ) AS MScore

    FROM CustomerRFM
)

SELECT *
FROM RFMScores
ORDER BY Monetary DESC, CustomerID;

-- Question 33: Combine individual RFM scores

WITH ReferenceDate AS (
    SELECT
        DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
            AS AnalysisDate
    FROM retail_sales
),

CustomerRFM AS (
    SELECT
        CustomerID,

        DATEDIFF(
            (SELECT AnalysisDate FROM ReferenceDate),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        ROUND(SUM(TotalPrice), 2) AS Monetary

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

RFMScores AS (
    SELECT
        CustomerID,
        Recency,
        Frequency,
        Monetary,

        NTILE(5) OVER (
            ORDER BY Recency DESC, CustomerID
        ) AS RScore,

        NTILE(5) OVER (
            ORDER BY Frequency ASC, CustomerID
        ) AS FScore,

        NTILE(5) OVER (
            ORDER BY Monetary ASC, CustomerID
        ) AS MScore

    FROM CustomerRFM
)

SELECT
    CustomerID,
    Recency,
    Frequency,
    Monetary,
    RScore,
    FScore,
    MScore,

    CONCAT(
        RScore,
        FScore,
        MScore
    ) AS RFMCode,

    RScore + FScore + MScore AS RFMTotalScore

FROM RFMScores

ORDER BY RFMTotalScore DESC, Monetary DESC, CustomerID;


-- Question 34: RFM customer segment classification

WITH ReferenceDate AS (
    SELECT
        DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
            AS AnalysisDate
    FROM retail_sales
),

CustomerRFM AS (
    SELECT
        CustomerID,

        DATEDIFF(
            (SELECT AnalysisDate FROM ReferenceDate),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        ROUND(SUM(TotalPrice), 2) AS Monetary

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

RFMScores AS (
    SELECT
        CustomerID,
        Recency,
        Frequency,
        Monetary,

        NTILE(5) OVER (
            ORDER BY Recency DESC, CustomerID
        ) AS RScore,

        NTILE(5) OVER (
            ORDER BY Frequency ASC, CustomerID
        ) AS FScore,

        NTILE(5) OVER (
            ORDER BY Monetary ASC, CustomerID
        ) AS MScore

    FROM CustomerRFM
),

RFMSegmentation AS (
    SELECT
        *,

        CONCAT(
            RScore, FScore, MScore
        ) AS RFMCode,

        RScore + FScore + MScore
            AS RFMTotalScore,

        CASE

            WHEN RScore >= 4
                AND FScore >= 4
                AND MScore >= 4
                THEN 'Champions'

            WHEN RScore >= 3
                AND FScore >= 4
                THEN 'Loyal Customers'

            WHEN RScore >= 4
                AND FScore = 3
                THEN 'Potential Loyalists'

            WHEN RScore = 5
                AND FScore <= 2
                AND Frequency = 1
                THEN 'New Customers'

            WHEN RScore >= 4
                AND FScore <= 2
                THEN 'Promising Customers'

            WHEN RScore <= 2
                AND MScore >= 4
                THEN 'Cannot Lose Them'

            WHEN RScore <= 2
                AND FScore >= 3
                THEN 'At-Risk Customers'

            WHEN RScore = 1
                AND FScore <= 2
                AND MScore <= 2
                THEN 'Lost Customers'

            WHEN RScore <= 2
                AND FScore <= 2
                THEN 'Hibernating Customers'

            ELSE 'Need Attention'

        END AS CustomerSegment

    FROM RFMScores
)

SELECT *
FROM RFMSegmentation
ORDER BY RFMTotalScore DESC, Monetary DESC, CustomerID;

-- Question 35: Customer segment revenue and performance

WITH ReferenceDate AS (
    SELECT
        DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
            AS AnalysisDate
    FROM retail_sales
),

CustomerRFM AS (
    SELECT
        CustomerID,

        DATEDIFF(
            (SELECT AnalysisDate FROM ReferenceDate),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        ROUND(SUM(TotalPrice), 2) AS Monetary

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

RFMScores AS (
    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY Recency DESC, CustomerID
        ) AS RScore,

        NTILE(5) OVER (
            ORDER BY Frequency ASC, CustomerID
        ) AS FScore,

        NTILE(5) OVER (
            ORDER BY Monetary ASC, CustomerID
        ) AS MScore

    FROM CustomerRFM
),

RFMSegmentation AS (
    SELECT
        *,

        CASE

            WHEN RScore >= 4
                AND FScore >= 4
                AND MScore >= 4
                THEN 'Champions'

            WHEN RScore >= 3
                AND FScore >= 4
                THEN 'Loyal Customers'

            WHEN RScore >= 4
                AND FScore = 3
                THEN 'Potential Loyalists'

            WHEN RScore = 5
                AND FScore <= 2
                AND Frequency = 1
                THEN 'New Customers'

            WHEN RScore >= 4
                AND FScore <= 2
                THEN 'Promising Customers'

            WHEN RScore <= 2
                AND MScore >= 4
                THEN 'Cannot Lose Them'

            WHEN RScore <= 2
                AND FScore >= 3
                THEN 'At-Risk Customers'

            WHEN RScore = 1
                AND FScore <= 2
                AND MScore <= 2
                THEN 'Lost Customers'

            WHEN RScore <= 2
                AND FScore <= 2
                THEN 'Hibernating Customers'

            ELSE 'Need Attention'

        END AS CustomerSegment

    FROM RFMScores
)

SELECT
    CustomerSegment,

    COUNT(*) AS TotalCustomers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS CustomerPercentage,

    SUM(Frequency) AS TotalOrders,

    ROUND(SUM(Monetary), 2) AS TotalRevenue,

    ROUND(
        SUM(Monetary) * 100.0 /
        SUM(SUM(Monetary)) OVER (), 2
    ) AS RevenuePercentage,

    ROUND(AVG(Monetary), 2)
        AS AverageSpendPerCustomer,

    ROUND(AVG(Frequency), 2)
        AS AverageOrdersPerCustomer,

    ROUND(AVG(Recency), 2)
        AS AverageRecencyDays,

    ROUND(
        SUM(Monetary) /
        NULLIF(SUM(Frequency), 0), 2
    ) AS AverageOrderValue

FROM RFMSegmentation

GROUP BY CustomerSegment

ORDER BY TotalRevenue DESC;

-- Question 36: Targeted customer marketing strategies

WITH ReferenceDate AS (
    SELECT
        DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
            AS AnalysisDate
    FROM retail_sales
),

CustomerRFM AS (
    SELECT
        CustomerID,

        DATEDIFF(
            (SELECT AnalysisDate FROM ReferenceDate),
            MAX(InvoiceDate)
        ) AS Recency,

        COUNT(DISTINCT InvoiceNo) AS Frequency,

        ROUND(SUM(TotalPrice), 2) AS Monetary

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

RFMScores AS (
    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY Recency DESC, CustomerID
        ) AS RScore,

        NTILE(5) OVER (
            ORDER BY Frequency ASC, CustomerID
        ) AS FScore,

        NTILE(5) OVER (
            ORDER BY Monetary ASC, CustomerID
        ) AS MScore

    FROM CustomerRFM
),

RFMSegmentation AS (
    SELECT
        *,

        CASE
            WHEN RScore >= 4
                AND FScore >= 4
                AND MScore >= 4
                THEN 'Champions'

            WHEN RScore >= 3
                AND FScore >= 4
                THEN 'Loyal Customers'

            WHEN RScore >= 4
                AND FScore = 3
                THEN 'Potential Loyalists'

            WHEN RScore = 5
                AND FScore <= 2
                AND Frequency = 1
                THEN 'New Customers'

            WHEN RScore >= 4
                AND FScore <= 2
                THEN 'Promising Customers'

            WHEN RScore <= 2
                AND MScore >= 4
                THEN 'Cannot Lose Them'

            WHEN RScore <= 2
                AND FScore >= 3
                THEN 'At-Risk Customers'

            WHEN RScore = 1
                AND FScore <= 2
                AND MScore <= 2
                THEN 'Lost Customers'

            WHEN RScore <= 2
                AND FScore <= 2
                THEN 'Hibernating Customers'

            ELSE 'Need Attention'

        END AS CustomerSegment

    FROM RFMScores
)

SELECT
    CustomerSegment,

    COUNT(*) AS TotalCustomers,

    ROUND(SUM(Monetary), 2) AS TotalRevenue,

    ROUND(AVG(Recency), 2) AS AverageRecencyDays,

    ROUND(AVG(Monetary), 2) AS AverageCustomerSpend,

    CASE
        WHEN CustomerSegment = 'Champions'
            THEN 'VIP rewards and exclusive offers'

        WHEN CustomerSegment = 'Loyal Customers'
            THEN 'Loyalty programmes and cross-selling'

        WHEN CustomerSegment = 'Potential Loyalists'
            THEN 'Personalised recommendations'

        WHEN CustomerSegment = 'New Customers'
            THEN 'Welcome offers and onboarding'

        WHEN CustomerSegment = 'Promising Customers'
            THEN 'Second-purchase incentives'

        WHEN CustomerSegment = 'Cannot Lose Them'
            THEN 'Personalised win-back campaigns'

        WHEN CustomerSegment = 'At-Risk Customers'
            THEN 'Targeted reactivation discounts'

        WHEN CustomerSegment = 'Hibernating Customers'
            THEN 'Low-cost re-engagement campaigns'

        WHEN CustomerSegment = 'Lost Customers'
            THEN 'Limited-cost win-back campaigns'

        ELSE 'Personalised engagement campaigns'

    END AS RecommendedStrategy,

    CASE
        WHEN CustomerSegment IN (
            'Champions',
            'Cannot Lose Them'
        ) THEN 'Critical'

        WHEN CustomerSegment IN (
            'Loyal Customers',
            'At-Risk Customers',
            'Potential Loyalists'
        ) THEN 'High'

        WHEN CustomerSegment IN (
            'New Customers',
            'Promising Customers',
            'Need Attention'
        ) THEN 'Medium'

        ELSE 'Low'

    END AS MarketingPriority

FROM RFMSegmentation

GROUP BY CustomerSegment

ORDER BY
    CASE MarketingPriority
        WHEN 'Critical' THEN 1
        WHEN 'High' THEN 2
        WHEN 'Medium' THEN 3
        ELSE 4
    END,

    TotalRevenue DESC;


    -- =====================================================
-- RFM CUSTOMER SEGMENTATION: KEY BUSINESS FINDINGS
-- =====================================================

-- 1. A total of 4,338 identified customers were
--    classified into 10 RFM customer segments.

-- 2. Champions represent 21.72% of customers but
--    generate 64.47% of identified customer revenue.

-- 3. Champions generated GBP 5,729,483.37 in revenue.

-- 4. The Cannot Lose Them segment contains 344
--    customers who historically generated GBP 847,260.21.

-- 5. Critical-priority customers represent 29.65%
--    of customers and approximately 74% of revenue.

-- 6. The business should prioritise customer retention,
--    personalised offers and targeted win-back campaigns.

-- 7. New and promising customers should receive
--    incentives to encourage repeat purchases.

-- 8. Low-priority customers should be approached
--    through cost-effective re-engagement campaigns.

-- =====================================================
-- VALIDATION
-- =====================================================

-- Total customers: 4,338
-- Total customer revenue: GBP 8,887,208.89
-- Total customer segments: 10
-- Marketing priority levels: 4

-- =====================================================
-- METHODOLOGICAL LIMITATIONS
-- =====================================================

-- RFM scores are based on historical transactions.

-- NTILE(5) may assign different scores to customers
-- with identical metric values due to tie-breaking.

-- Customer segmentation rules and marketing priorities
-- are analyst-defined business assumptions.

-- Recommended strategies require campaign testing
-- before their effectiveness can be established.

-- Customers without CustomerID are excluded from
-- the RFM analysis.

-- =====================================================
-- END OF RFM CUSTOMER SEGMENTATION
-- =====================================================