-- =====================================================
-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 3: SQL Business Analysis
-- Section 10: Cohort and Customer Retention Analysis
-- =====================================================

USE retail_customer_behaviour;

-- Question 37: Identify each customer's first purchase
-- date and assign their monthly acquisition cohort.

WITH CustomerFirstPurchase AS (
    SELECT
        CustomerID,

        MIN(InvoiceDate) AS FirstPurchaseDate

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
)

SELECT
    CustomerID,

    DATE(FirstPurchaseDate) AS FirstPurchaseDate,

    DATE_FORMAT(
        FirstPurchaseDate, '%Y-%m'
    ) AS CohortMonth

FROM CustomerFirstPurchase

ORDER BY FirstPurchaseDate, CustomerID;

-- Question 38: Monthly customer acquisition analysis

WITH CustomerFirstPurchase AS (
    SELECT
        CustomerID,

        MIN(InvoiceDate) AS FirstPurchaseDate

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

MonthlyAcquisition AS (
    SELECT
        DATE_FORMAT(
            FirstPurchaseDate, '%Y-%m'
        ) AS CohortMonth,

        COUNT(*) AS NewCustomers

    FROM CustomerFirstPurchase

    GROUP BY CohortMonth
)

SELECT
    CohortMonth,

    NewCustomers,

    SUM(NewCustomers) OVER (
        ORDER BY CohortMonth
    ) AS CumulativeCustomers,

    ROUND(
        NewCustomers * 100.0 /
        SUM(NewCustomers) OVER (), 2
    ) AS AcquisitionPercentage,

    RANK() OVER (
        ORDER BY NewCustomers DESC
    ) AS AcquisitionRank

FROM MonthlyAcquisition

ORDER BY CohortMonth;


-- Question 39: Customer cohort activity analysis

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

CohortActivity AS (
    SELECT
        c.CustomerID,

        c.CohortMonth,

        a.ActivityMonth,

        TIMESTAMPDIFF(
            MONTH,
            c.CohortMonth,
            a.ActivityMonth
        ) AS CohortIndex

    FROM CustomerCohorts c

    INNER JOIN CustomerActivity a
        ON c.CustomerID = a.CustomerID
)

SELECT
    DATE_FORMAT(
        CohortMonth, '%Y-%m'
    ) AS CohortMonth,

    DATE_FORMAT(
        ActivityMonth, '%Y-%m'
    ) AS ActivityMonth,

    CohortIndex,

    COUNT(DISTINCT CustomerID)
        AS ActiveCustomers

FROM CohortActivity

GROUP BY
    CohortMonth,
    ActivityMonth,
    CohortIndex

ORDER BY
    CohortMonth,
    CohortIndex;


    -- Question 40: Cohort retention rate analysis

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

CohortActivity AS (
    SELECT
        c.CohortMonth,

        a.ActivityMonth,

        TIMESTAMPDIFF(
            MONTH,
            c.CohortMonth,
            a.ActivityMonth
        ) AS CohortIndex,

        COUNT(DISTINCT c.CustomerID)
            AS ActiveCustomers

    FROM CustomerCohorts c

    INNER JOIN CustomerActivity a
        ON c.CustomerID = a.CustomerID

    GROUP BY
        c.CohortMonth,
        a.ActivityMonth,
        CohortIndex
),

CohortSizes AS (
    SELECT
        CohortMonth,

        COUNT(*) AS CohortSize

    FROM CustomerCohorts

    GROUP BY CohortMonth
)

SELECT
    DATE_FORMAT(
        a.CohortMonth, '%Y-%m'
    ) AS CohortMonth,

    DATE_FORMAT(
        a.ActivityMonth, '%Y-%m'
    ) AS ActivityMonth,

    a.CohortIndex,

    s.CohortSize,

    a.ActiveCustomers,

    ROUND(
        a.ActiveCustomers * 100.0 /
        NULLIF(s.CohortSize, 0), 2
    ) AS RetentionRate

FROM CohortActivity a

INNER JOIN CohortSizes s
    ON a.CohortMonth = s.CohortMonth

ORDER BY
    a.CohortMonth,
    a.CohortIndex;


-- Question 41: Build the customer retention matrix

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

CohortActivity AS (
    SELECT
        c.CohortMonth,

        TIMESTAMPDIFF(
            MONTH,
            c.CohortMonth,
            a.ActivityMonth
        ) AS CohortIndex,

        COUNT(DISTINCT c.CustomerID)
            AS ActiveCustomers

    FROM CustomerCohorts c

    INNER JOIN CustomerActivity a
        ON c.CustomerID = a.CustomerID

    GROUP BY
        c.CohortMonth,
        CohortIndex
),

CohortSizes AS (
    SELECT
        CohortMonth,

        COUNT(*) AS CohortSize

    FROM CustomerCohorts

    GROUP BY CohortMonth
),

CohortRetention AS (
    SELECT
        a.CohortMonth,

        a.CohortIndex,

        s.CohortSize,

        ROUND(
            a.ActiveCustomers * 100.0 /
            NULLIF(s.CohortSize, 0), 2
        ) AS RetentionRate

    FROM CohortActivity a

    INNER JOIN CohortSizes s
        ON a.CohortMonth = s.CohortMonth
)

SELECT
    DATE_FORMAT(
        CohortMonth, '%Y-%m'
    ) AS CohortMonth,

    MAX(CohortSize) AS CohortSize,

    MAX(CASE WHEN CohortIndex = 0
        THEN RetentionRate END) AS Month_0,

    MAX(CASE WHEN CohortIndex = 1
        THEN RetentionRate END) AS Month_1,

    MAX(CASE WHEN CohortIndex = 2
        THEN RetentionRate END) AS Month_2,

    MAX(CASE WHEN CohortIndex = 3
        THEN RetentionRate END) AS Month_3,

    MAX(CASE WHEN CohortIndex = 4
        THEN RetentionRate END) AS Month_4,

    MAX(CASE WHEN CohortIndex = 5
        THEN RetentionRate END) AS Month_5,

    MAX(CASE WHEN CohortIndex = 6
        THEN RetentionRate END) AS Month_6,

    MAX(CASE WHEN CohortIndex = 7
        THEN RetentionRate END) AS Month_7,

    MAX(CASE WHEN CohortIndex = 8
        THEN RetentionRate END) AS Month_8,

    MAX(CASE WHEN CohortIndex = 9
        THEN RetentionRate END) AS Month_9,

    MAX(CASE WHEN CohortIndex = 10
        THEN RetentionRate END) AS Month_10,

    MAX(CASE WHEN CohortIndex = 11
        THEN RetentionRate END) AS Month_11,

    MAX(CASE WHEN CohortIndex = 12
        THEN RetentionRate END) AS Month_12

FROM CohortRetention

GROUP BY CohortMonth

ORDER BY CohortMonth;


-- Question 42: Calculate overall weighted customer retention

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

CohortActivity AS (
    SELECT
        c.CohortMonth,

        a.ActivityMonth,

        TIMESTAMPDIFF(
            MONTH,
            c.CohortMonth,
            a.ActivityMonth
        ) AS CohortIndex,

        COUNT(DISTINCT c.CustomerID)
            AS ActiveCustomers

    FROM CustomerCohorts c

    INNER JOIN CustomerActivity a
        ON c.CustomerID = a.CustomerID

    GROUP BY
        c.CohortMonth,
        a.ActivityMonth,
        CohortIndex
),

CohortSizes AS (
    SELECT
        CohortMonth,

        COUNT(*) AS CohortSize

    FROM CustomerCohorts

    GROUP BY CohortMonth
)

SELECT
    a.CohortIndex,

    COUNT(DISTINCT a.CohortMonth)
        AS EligibleCohorts,

    SUM(s.CohortSize)
        AS EligibleCustomers,

    SUM(a.ActiveCustomers)
        AS TotalActiveCustomers,

    ROUND(
        SUM(a.ActiveCustomers) * 100.0 /
        NULLIF(SUM(s.CohortSize), 0), 2
    ) AS WeightedRetentionRate,

    ROUND(
        100 - (
            SUM(a.ActiveCustomers) * 100.0 /
            NULLIF(SUM(s.CohortSize), 0)
        ), 2
    ) AS NonReturnRate

FROM CohortActivity a

INNER JOIN CohortSizes s
    ON a.CohortMonth = s.CohortMonth

GROUP BY a.CohortIndex

ORDER BY a.CohortIndex;


-- Question 43: Analyse revenue performance by customer cohort

WITH CustomerCohorts AS (
    SELECT
        CustomerID,

        DATE_FORMAT(
            MIN(InvoiceDate), '%Y-%m'
        ) AS CohortMonth

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

CohortRevenue AS (
    SELECT
        c.CohortMonth,

        COUNT(DISTINCT s.CustomerID)
            AS TotalCustomers,

        COUNT(DISTINCT s.InvoiceNo)
            AS TotalOrders,

        SUM(s.Quantity)
            AS TotalUnitsSold,

        SUM(s.TotalPrice)
            AS TotalRevenue

    FROM retail_sales s

    INNER JOIN CustomerCohorts c
        ON s.CustomerID = c.CustomerID

    GROUP BY c.CohortMonth
)

SELECT
    CohortMonth,

    TotalCustomers,

    TotalOrders,

    TotalUnitsSold,

    ROUND(TotalRevenue, 2)
        AS TotalRevenue,

    ROUND(
        TotalRevenue /
        NULLIF(TotalCustomers, 0), 2
    ) AS AverageRevenuePerCustomer,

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

FROM CohortRevenue

ORDER BY RevenueRank, CohortMonth;


-- Question 44: Compare cohort revenue within
-- the first 90 days of customer acquisition

WITH DatasetEnd AS (
    SELECT
        DATE(MAX(InvoiceDate)) AS LastDatasetDate

    FROM retail_sales
),

CustomerCohorts AS (
    SELECT
        CustomerID,

        DATE(MIN(InvoiceDate))
            AS FirstPurchaseDate,

        DATE_FORMAT(
            MIN(InvoiceDate), '%Y-%m'
        ) AS CohortMonth

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID
),

EligibleCustomers AS (
    SELECT
        c.CustomerID,
        c.FirstPurchaseDate,
        c.CohortMonth

    FROM CustomerCohorts c

    CROSS JOIN DatasetEnd d

    WHERE DATE_ADD(
        c.FirstPurchaseDate,
        INTERVAL 89 DAY
    ) <= d.LastDatasetDate
),

Customer90DayPerformance AS (
    SELECT
        e.CustomerID,

        e.CohortMonth,

        COUNT(DISTINCT s.InvoiceNo)
            AS TotalOrders,

        SUM(s.TotalPrice)
            AS Revenue90Days

    FROM EligibleCustomers e

    INNER JOIN retail_sales s
        ON e.CustomerID = s.CustomerID

    WHERE s.InvoiceDate >= e.FirstPurchaseDate

        AND s.InvoiceDate < DATE_ADD(
            e.FirstPurchaseDate,
            INTERVAL 90 DAY
        )

    GROUP BY
        e.CustomerID,
        e.CohortMonth
)

SELECT
    CohortMonth,

    COUNT(*) AS EligibleCustomers,

    SUM(TotalOrders)
        AS TotalOrders90Days,

    ROUND(SUM(Revenue90Days), 2)
        AS TotalRevenue90Days,

    ROUND(AVG(Revenue90Days), 2)
        AS AverageRevenuePerCustomer90Days,

    ROUND(AVG(TotalOrders), 2)
        AS AverageOrdersPerCustomer90Days,

    ROUND(
        SUM(Revenue90Days) /
        NULLIF(SUM(TotalOrders), 0), 2
    ) AS AverageOrderValue90Days,

    RANK() OVER (
        ORDER BY AVG(Revenue90Days) DESC
    ) AS CohortPerformanceRank

FROM Customer90DayPerformance

GROUP BY CohortMonth

ORDER BY CohortPerformanceRank, CohortMonth;


-- Question 45: Analyse time to second purchase

WITH CustomerOrders AS (
    SELECT
        CustomerID,

        InvoiceNo,

        MIN(InvoiceDate) AS OrderDate

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY
        CustomerID,
        InvoiceNo
),

RankedOrders AS (
    SELECT
        CustomerID,

        InvoiceNo,

        OrderDate,

        ROW_NUMBER() OVER (
            PARTITION BY CustomerID
            ORDER BY OrderDate, InvoiceNo
        ) AS OrderNumber

    FROM CustomerOrders
),

FirstSecondPurchase AS (
    SELECT
        CustomerID,

        MAX(
            CASE WHEN OrderNumber = 1
                THEN OrderDate
            END
        ) AS FirstPurchaseDate,

        MAX(
            CASE WHEN OrderNumber = 2
                THEN OrderDate
            END
        ) AS SecondPurchaseDate

    FROM RankedOrders

    WHERE OrderNumber <= 2

    GROUP BY CustomerID
),

PurchaseIntervals AS (
    SELECT
        CustomerID,

        DATEDIFF(
            SecondPurchaseDate,
            FirstPurchaseDate
        ) AS DaysToSecondPurchase

    FROM FirstSecondPurchase

    WHERE SecondPurchaseDate IS NOT NULL
),

ReturnClassification AS (
    SELECT
        CustomerID,

        DaysToSecondPurchase,

        CASE
            WHEN DaysToSecondPurchase <= 7
                THEN 'Very Fast Return'

            WHEN DaysToSecondPurchase <= 14
                THEN 'Fast Return'

            WHEN DaysToSecondPurchase <= 30
                THEN 'Moderate Return'

            WHEN DaysToSecondPurchase <= 60
                THEN 'Slow Return'

            WHEN DaysToSecondPurchase <= 90
                THEN 'Delayed Return'

            ELSE 'Very Delayed Return'

        END AS ReturnSegment

    FROM PurchaseIntervals
)

SELECT
    ReturnSegment,

    COUNT(*) AS TotalCustomers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS CustomerPercentage,

    ROUND(
        AVG(DaysToSecondPurchase), 2
    ) AS AverageDaysToSecondPurchase,

    MIN(DaysToSecondPurchase)
        AS MinimumDays,

    MAX(DaysToSecondPurchase)
        AS MaximumDays

FROM ReturnClassification

GROUP BY ReturnSegment

ORDER BY MIN(DaysToSecondPurchase);

-- Question 46: Customer repeat purchase conversion
-- within 30, 60 and 90 days

WITH ReferenceDate AS (
    SELECT
        DATE(MAX(InvoiceDate)) AS AnalysisDate
    FROM retail_sales
),

CustomerOrders AS (
    SELECT
        CustomerID,
        InvoiceNo,
        MIN(InvoiceDate) AS OrderDate

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID, InvoiceNo
),

RankedOrders AS (
    SELECT
        CustomerID,
        OrderDate,

        ROW_NUMBER() OVER (
            PARTITION BY CustomerID
            ORDER BY OrderDate, InvoiceNo
        ) AS OrderNumber

    FROM CustomerOrders
),

CustomerPurchases AS (
    SELECT
        CustomerID,

        MAX(
            CASE WHEN OrderNumber = 1
                THEN OrderDate
            END
        ) AS FirstPurchaseDate,

        MAX(
            CASE WHEN OrderNumber = 2
                THEN OrderDate
            END
        ) AS SecondPurchaseDate

    FROM RankedOrders

    WHERE OrderNumber <= 2

    GROUP BY CustomerID
),

CustomerIntervals AS (
    SELECT
        c.CustomerID,

        DATEDIFF(
            r.AnalysisDate,
            c.FirstPurchaseDate
        ) AS ObservationDays,

        DATEDIFF(
            c.SecondPurchaseDate,
            c.FirstPurchaseDate
        ) AS DaysToSecondPurchase

    FROM CustomerPurchases c

    CROSS JOIN ReferenceDate r
),

ObservationWindows AS (
    SELECT 30 AS WindowDays

    UNION ALL

    SELECT 60

    UNION ALL

    SELECT 90
)

SELECT
    w.WindowDays,

    COUNT(c.CustomerID)
        AS EligibleCustomers,

    SUM(
        CASE
            WHEN c.DaysToSecondPurchase <= w.WindowDays
                THEN 1
            ELSE 0
        END
    ) AS ConvertedCustomers,

    COUNT(c.CustomerID) -

    SUM(
        CASE
            WHEN c.DaysToSecondPurchase <= w.WindowDays
                THEN 1
            ELSE 0
        END
    ) AS NonConvertedCustomers,

    ROUND(
        SUM(
            CASE
                WHEN c.DaysToSecondPurchase <= w.WindowDays
                    THEN 1
                ELSE 0
            END
        ) * 100.0 /
        NULLIF(COUNT(c.CustomerID), 0), 2
    ) AS ConversionRate

FROM ObservationWindows w

INNER JOIN CustomerIntervals c
    ON c.ObservationDays >= w.WindowDays

GROUP BY w.WindowDays

ORDER BY w.WindowDays;


-- Question 47: Customer retention by country

WITH CustomerCountryOrders AS (
    SELECT
        Country,
        CustomerID,

        COUNT(DISTINCT InvoiceNo)
            AS TotalOrders,

        SUM(TotalPrice)
            AS TotalSpent

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY Country, CustomerID
),

CountryRetention AS (
    SELECT
        Country,

        COUNT(*) AS TotalCustomers,

        SUM(
            CASE
                WHEN TotalOrders > 1 THEN 1
                ELSE 0
            END
        ) AS RepeatCustomers,

        SUM(
            CASE
                WHEN TotalOrders = 1 THEN 1
                ELSE 0
            END
        ) AS OneTimeCustomers,

        ROUND(
            SUM(
                CASE
                    WHEN TotalOrders > 1 THEN 1
                    ELSE 0
                END
            ) * 100.0 / COUNT(*), 2
        ) AS RepeatPurchaseRate,

        ROUND(SUM(TotalSpent), 2)
            AS TotalRevenue,

        ROUND(AVG(TotalSpent), 2)
            AS AverageSpendPerCustomer,

        ROUND(AVG(TotalOrders), 2)
            AS AverageOrdersPerCustomer

    FROM CustomerCountryOrders

    GROUP BY Country

    HAVING COUNT(*) >= 10
)

SELECT
    *,

    DENSE_RANK() OVER (
        ORDER BY RepeatPurchaseRate DESC
    ) AS RetentionRank

FROM CountryRetention

ORDER BY RetentionRank, TotalCustomers DESC;


-- Question 48: Revenue dependency on repeat
-- customers across geographical markets

WITH CustomerCountryOrders AS (
    SELECT
        Country,
        CustomerID,

        COUNT(DISTINCT InvoiceNo)
            AS TotalOrders,

        SUM(TotalPrice)
            AS TotalSpent

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY Country, CustomerID
),

CountryRevenue AS (
    SELECT
        Country,

        COUNT(*) AS TotalCustomers,

        SUM(
            CASE
                WHEN TotalOrders > 1 THEN 1
                ELSE 0
            END
        ) AS RepeatCustomers,

        SUM(TotalSpent)
            AS TotalRevenue,

        SUM(
            CASE
                WHEN TotalOrders > 1
                    THEN TotalSpent
                ELSE 0
            END
        ) AS RepeatCustomerRevenue,

        SUM(
            CASE
                WHEN TotalOrders = 1
                    THEN TotalSpent
                ELSE 0
            END
        ) AS OneTimeCustomerRevenue

    FROM CustomerCountryOrders

    GROUP BY Country

    HAVING COUNT(*) >= 10
)

SELECT
    Country,

    TotalCustomers,

    RepeatCustomers,

    ROUND(TotalRevenue, 2)
        AS TotalRevenue,

    ROUND(RepeatCustomerRevenue, 2)
        AS RepeatCustomerRevenue,

    ROUND(OneTimeCustomerRevenue, 2)
        AS OneTimeCustomerRevenue,

    ROUND(
        RepeatCustomerRevenue * 100.0 /
        NULLIF(TotalRevenue, 0), 2
    ) AS RepeatRevenuePercentage,

    ROUND(
        OneTimeCustomerRevenue * 100.0 /
        NULLIF(TotalRevenue, 0), 2
    ) AS OneTimeRevenuePercentage,

    CASE
        WHEN RepeatCustomerRevenue /
            NULLIF(TotalRevenue, 0) >= 0.90
            THEN 'Very High Dependency'

        WHEN RepeatCustomerRevenue /
            NULLIF(TotalRevenue, 0) >= 0.75
            THEN 'High Dependency'

        WHEN RepeatCustomerRevenue /
            NULLIF(TotalRevenue, 0) >= 0.50
            THEN 'Moderate Dependency'

        ELSE 'Low Dependency'

    END AS RevenueDependency

FROM CountryRevenue

ORDER BY RepeatRevenuePercentage DESC;


-- Question 49: Customer purchase lifecycle
-- and spending behaviour analysis

WITH CustomerOrders AS (
    SELECT
        CustomerID,

        InvoiceNo,

        MIN(InvoiceDate) AS OrderDate,

        SUM(TotalPrice) AS OrderRevenue,

        SUM(Quantity) AS UnitsPurchased

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID, InvoiceNo
),

RankedOrders AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY CustomerID
            ORDER BY OrderDate, InvoiceNo
        ) AS PurchaseNumber

    FROM CustomerOrders
),

PurchaseLifecycle AS (
    SELECT
        *,

        CASE
            WHEN PurchaseNumber = 1
                THEN 'First Purchase'

            WHEN PurchaseNumber = 2
                THEN 'Second Purchase'

            WHEN PurchaseNumber = 3
                THEN 'Third Purchase'

            WHEN PurchaseNumber = 4
                THEN 'Fourth Purchase'

            WHEN PurchaseNumber = 5
                THEN 'Fifth Purchase'

            ELSE 'Sixth and Subsequent Purchases'

        END AS PurchaseStage,

        LEAST(PurchaseNumber, 6)
            AS StageOrder

    FROM RankedOrders
)

SELECT
    PurchaseStage,

    COUNT(DISTINCT CustomerID)
        AS TotalCustomers,

    COUNT(*) AS TotalOrders,

    SUM(UnitsPurchased)
        AS TotalUnitsPurchased,

    ROUND(SUM(OrderRevenue), 2)
        AS TotalRevenue,

    ROUND(AVG(OrderRevenue), 2)
        AS AverageOrderValue,

    ROUND(AVG(UnitsPurchased), 2)
        AS AverageUnitsPerOrder,

    ROUND(
        SUM(OrderRevenue) * 100.0 /
        SUM(SUM(OrderRevenue)) OVER (), 2
    ) AS RevenuePercentage

FROM PurchaseLifecycle

GROUP BY PurchaseStage, StageOrder

ORDER BY StageOrder;

-- Question 50: Customer retention
-- and potential revenue opportunity

WITH CustomerOrders AS (
    SELECT
        CustomerID,
        InvoiceNo,

        MIN(InvoiceDate) AS OrderDate,

        SUM(TotalPrice) AS OrderRevenue

    FROM retail_sales

    WHERE CustomerID IS NOT NULL

    GROUP BY CustomerID, InvoiceNo
),

RankedOrders AS (
    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY CustomerID
            ORDER BY OrderDate, InvoiceNo
        ) AS PurchaseNumber

    FROM CustomerOrders
),

CustomerSummary AS (
    SELECT
        CustomerID,

        COUNT(*) AS TotalOrders

    FROM CustomerOrders

    GROUP BY CustomerID
),

CustomerMetrics AS (
    SELECT
        COUNT(*) AS TotalCustomers,

        SUM(
            CASE
                WHEN TotalOrders = 1 THEN 1
                ELSE 0
            END
        ) AS OneTimeCustomers,

        SUM(
            CASE
                WHEN TotalOrders > 1 THEN 1
                ELSE 0
            END
        ) AS RepeatCustomers

    FROM CustomerSummary
),

RevenueBenchmark AS (
    SELECT
        AVG(OrderRevenue)
            AS AverageSecondOrderValue

    FROM RankedOrders

    WHERE PurchaseNumber = 2
),

ConversionScenarios AS (
    SELECT 5 AS ConversionPercentage
    UNION ALL
    SELECT 10
    UNION ALL
    SELECT 15
    UNION ALL
    SELECT 20
)

SELECT
    s.ConversionPercentage,

    c.TotalCustomers,

    c.OneTimeCustomers,

    c.RepeatCustomers,

    ROUND(
        c.RepeatCustomers * 100.0 /
        c.TotalCustomers, 2
    ) AS CurrentRepeatPurchaseRate,

    ROUND(
        r.AverageSecondOrderValue, 2
    ) AS AverageSecondOrderValue,

    FLOOR(
        c.OneTimeCustomers *
        s.ConversionPercentage / 100.0
    ) AS AdditionalRepeatCustomers,

    ROUND(
        FLOOR(
            c.OneTimeCustomers *
            s.ConversionPercentage / 100.0
        ) * r.AverageSecondOrderValue, 2
    ) AS PotentialAdditionalRevenue,

    ROUND(
        (
            c.RepeatCustomers +
            FLOOR(
                c.OneTimeCustomers *
                s.ConversionPercentage / 100.0
            )
        ) * 100.0 /
        c.TotalCustomers, 2
    ) AS ProjectedRepeatPurchaseRate

FROM ConversionScenarios s

CROSS JOIN CustomerMetrics c

CROSS JOIN RevenueBenchmark r

ORDER BY s.ConversionPercentage;

-- Business Insights:
-- The business has 4,338 identified customers,
-- including 1,493 one-time customers and
-- 2,845 repeat customers.

-- The current repeat purchase rate is 65.58%,
-- with an average second-order value of GBP 442.24.

-- Converting 10% of one-time customers could
-- generate GBP 65,893.62 in additional revenue.

-- Converting 20% could generate GBP 131,787.24
-- and increase the repeat purchase rate to 72.45%.

-- Recommendation:
-- Implement targeted customer retention campaigns,
-- second-purchase incentives and loyalty programmes.

-- Limitation:
-- These estimates represent hypothetical scenarios,
-- not guaranteed revenue forecasts.
-- Marketing costs and profitability are not included.