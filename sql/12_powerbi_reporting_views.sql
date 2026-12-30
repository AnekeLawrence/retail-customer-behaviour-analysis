-- ==================================================
-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Section 11: Power BI Reporting Views
-- ==================================================

USE retail_customer_behaviour;

-- View 1: Main sales reporting dataset

CREATE OR REPLACE VIEW vw_sales_reporting AS

SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    DATE(InvoiceDate) AS TransactionDate,
    UnitPrice,
    CustomerID,
    Country,
    TotalPrice,
    Year,
    Month,
    MonthName,
    YearMonth,
    Quarter,
    Day,
    DayName,
    Hour,
    DayType,
    CustomerStatus

FROM retail_sales;


SELECT *
FROM vw_sales_reporting
LIMIT 10;

SELECT
    COUNT(*) AS TotalRows,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue
FROM vw_sales_reporting;


-- Customer Reporting View

CREATE OR REPLACE VIEW vw_customer_reporting AS

SELECT
    CustomerID,

    DATE(MIN(InvoiceDate)) AS FirstPurchaseDate,

    DATE(MAX(InvoiceDate)) AS LastPurchaseDate,

    COUNT(DISTINCT InvoiceNo) AS TotalOrders,

    SUM(Quantity) AS TotalUnitsPurchased,

    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,

    ROUND(
        SUM(TotalPrice) /
        NULLIF(COUNT(DISTINCT InvoiceNo), 0), 2
    ) AS AverageOrderValue,

    CASE
        WHEN COUNT(DISTINCT InvoiceNo) > 1
        THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS CustomerType

FROM retail_sales

WHERE CustomerID IS NOT NULL

GROUP BY CustomerID;


SELECT *
FROM vw_customer_reporting
LIMIT 10;


SELECT
    COUNT(*) AS TotalCustomers,

    SUM(
        CASE
            WHEN CustomerType = 'Repeat Customer'
            THEN 1 ELSE 0
        END
    ) AS RepeatCustomers,

    SUM(
        CASE
            WHEN CustomerType = 'One-Time Customer'
            THEN 1 ELSE 0
        END
    ) AS OneTimeCustomers,

    ROUND(SUM(TotalRevenue), 2) AS TotalRevenue

FROM vw_customer_reporting;


-- RFM Customer Segmentation Reporting View

CREATE OR REPLACE VIEW vw_rfm_reporting AS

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
            LastPurchaseDate
        ) AS Recency,

        TotalOrders AS Frequency,

        TotalRevenue AS Monetary

    FROM vw_customer_reporting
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
)

SELECT
    *,

    CONCAT(RScore, FScore, MScore) AS RFMCode,

    RScore + FScore + MScore AS RFMTotalScore

FROM RFMScores;

SELECT *
FROM vw_rfm_reporting
ORDER BY RFMTotalScore DESC, Monetary DESC
LIMIT 10;

SELECT
    COUNT(*) AS TotalCustomers,

    MIN(RFMTotalScore) AS MinimumRFMScore,

    MAX(RFMTotalScore) AS MaximumRFMScore,

    ROUND(SUM(Monetary), 2) AS TotalRevenue

FROM vw_rfm_reporting;


-- Customer Segmentation Reporting View

CREATE OR REPLACE VIEW vw_customer_segmentation AS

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

FROM vw_rfm_reporting;

SELECT
    CustomerSegment,

    COUNT(*) AS TotalCustomers,

    ROUND(SUM(Monetary), 2) AS TotalRevenue,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS CustomerPercentage

FROM vw_customer_segmentation

GROUP BY CustomerSegment

ORDER BY TotalRevenue DESC;


-- Cohort Retention Reporting View

CREATE OR REPLACE VIEW vw_cohort_retention AS

WITH CustomerCohorts AS (
    SELECT
        CustomerID,

        CAST(
            DATE_FORMAT(
                MIN(InvoiceDate), '%Y-%m-01'
            ) AS DATE
        ) AS CohortMonth

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

CustomerActivity AS (
    SELECT DISTINCT
        CustomerID,

        CAST(
            DATE_FORMAT(
                InvoiceDate, '%Y-%m-01'
            ) AS DATE
        ) AS ActivityMonth

    FROM retail_sales

    WHERE CustomerID IS NOT NULL
),

CohortSizes AS (
    SELECT
        CohortMonth,

        COUNT(*) AS CohortSize

    FROM CustomerCohorts

    GROUP BY CohortMonth
),

CohortActivity AS (
    SELECT
        c.CohortMonth,

        a.ActivityMonth,

        TIMESTAMPDIFF(
            MONTH,
            c.CohortMonth,
            a.ActivityMonth
        ) AS CohortIndex,

        COUNT(DISTINCT a.CustomerID)
            AS ActiveCustomers

    FROM CustomerCohorts c

    INNER JOIN CustomerActivity a
        ON c.CustomerID = a.CustomerID

    GROUP BY
        c.CohortMonth,
        a.ActivityMonth,
        CohortIndex
)

SELECT
    a.CohortMonth,

    a.ActivityMonth,

    a.CohortIndex,

    s.CohortSize,

    a.ActiveCustomers,

    ROUND(
        a.ActiveCustomers * 100.0 /
        NULLIF(s.CohortSize, 0), 2
    ) AS RetentionRate

FROM CohortActivity a

INNER JOIN CohortSizes s
    ON a.CohortMonth = s.CohortMonth;


SELECT *
FROM vw_cohort_retention
ORDER BY CohortMonth, CohortIndex
LIMIT 15;


SELECT
    COUNT(*) AS TotalRows,

    COUNT(DISTINCT CohortMonth)
        AS TotalCohorts,

    MIN(CohortIndex) AS MinimumCohortIndex,

    MAX(CohortIndex) AS MaximumCohortIndex,

    SUM(
        CASE
            WHEN CohortIndex = 0
            THEN CohortSize
            ELSE 0
        END
    ) AS TotalCustomers,

    SUM(
        CASE
            WHEN CohortIndex = 0
                AND RetentionRate <> 100
            THEN 1 ELSE 0
        END
    ) AS InvalidInitialRetention

FROM vw_cohort_retention;


-- Final Verification of Power BI Reporting Views

SELECT
    TABLE_NAME AS ReportingView,
    TABLE_TYPE AS ObjectType

FROM information_schema.TABLES

WHERE TABLE_SCHEMA = 'retail_customer_behaviour'

    AND TABLE_TYPE = 'VIEW'

    AND TABLE_NAME IN (
        'vw_sales_reporting',
        'vw_customer_reporting',
        'vw_rfm_reporting',
        'vw_customer_segmentation',
        'vw_cohort_retention'
    )

ORDER BY TABLE_NAME;