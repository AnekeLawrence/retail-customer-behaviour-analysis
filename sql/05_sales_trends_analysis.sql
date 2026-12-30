-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 4: SQL Business Analysis
-- Section 4.2: Sales Trends and Time-Series Analysis

-- Select the project database

USE retail_customer_behaviour;

-- Confirm the active database

SELECT DATABASE() AS ActiveDatabase;

-- Question 5: What is the monthly sales performance?

SELECT
    YearMonth,
    Year,
    Month,
    MonthName,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    SUM(Quantity) AS TotalUnitsSold,
    ROUND(SUM(TotalPrice), 2) AS MonthlyRevenue,
    ROUND(
        SUM(TotalPrice) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageOrderValue
FROM retail_sales
GROUP BY
    YearMonth,
    Year,
    Month,
    MonthName
ORDER BY Year, Month;

-- Question 6: What is the month-over-month revenue growth?

WITH MonthlySales AS (
    SELECT
        YearMonth,
        ROUND(SUM(TotalPrice), 2) AS MonthlyRevenue
    FROM retail_sales
    GROUP BY YearMonth
),

RevenueComparison AS (
    SELECT
        YearMonth,
        MonthlyRevenue,
        LAG(MonthlyRevenue) OVER (
            ORDER BY YearMonth
        ) AS PreviousMonthRevenue
    FROM MonthlySales
)

SELECT
    YearMonth,
    MonthlyRevenue,
    PreviousMonthRevenue,
    ROUND(
        MonthlyRevenue - PreviousMonthRevenue, 2
    ) AS RevenueChange,
    ROUND(
        (MonthlyRevenue - PreviousMonthRevenue)
        / NULLIF(PreviousMonthRevenue, 0) * 100, 2
    ) AS MoMGrowthPercentage
FROM RevenueComparison
ORDER BY YearMonth;

-- Question 7: What is the quarterly sales performance?

SELECT
    Year,
    Quarter,
    CONCAT(Year, '-Q', Quarter) AS YearQuarter,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    SUM(Quantity) AS TotalUnitsSold,
    ROUND(SUM(TotalPrice), 2) AS QuarterlyRevenue,
    ROUND(
        SUM(TotalPrice) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageOrderValue
FROM retail_sales
GROUP BY Year, Quarter
ORDER BY Year, Quarter;

-- Question 8: Which months generated the highest
-- and lowest sales revenue?

WITH MonthlyRevenue AS (
    SELECT
        YearMonth,
        MonthName,
        COUNT(DISTINCT InvoiceNo) AS TotalOrders,
        SUM(Quantity) AS TotalUnitsSold,
        ROUND(SUM(TotalPrice), 2) AS TotalRevenue
    FROM retail_sales
    GROUP BY YearMonth, MonthName
)

SELECT
    YearMonth,
    MonthName,
    TotalOrders,
    TotalUnitsSold,
    TotalRevenue,
    RANK() OVER (
        ORDER BY TotalRevenue DESC
    ) AS RevenueRank,
    ROUND(
        TotalRevenue * 100.0 /
        SUM(TotalRevenue) OVER (), 2
    ) AS RevenueContributionPercentage
FROM MonthlyRevenue
ORDER BY RevenueRank;

-- Question 9: How does sales performance compare
-- between weekdays and weekends?

SELECT
    DayType,
    COUNT(DISTINCT DATE(InvoiceDate)) AS ActiveSalesDays,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    SUM(Quantity) AS TotalUnitsSold,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
    ROUND(
        SUM(TotalPrice) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageOrderValue,
    ROUND(
        SUM(TotalPrice) /
        COUNT(DISTINCT DATE(InvoiceDate)), 2
    ) AS AverageDailyRevenue,
    ROUND(
        SUM(TotalPrice) * 100.0 /
        (SELECT SUM(TotalPrice) FROM retail_sales), 2
    ) AS RevenuePercentage
FROM retail_sales
GROUP BY DayType
ORDER BY TotalRevenue DESC;

-- Question 10: What are the peak shopping hours?

SELECT
    Hour,
    CONCAT(
        LPAD(Hour, 2, '0'), ':00'
    ) AS ShoppingHour,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    SUM(Quantity) AS TotalUnitsSold,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
    ROUND(
        SUM(TotalPrice) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageOrderValue,
    ROUND(
        SUM(TotalPrice) * 100.0 /
        (SELECT SUM(TotalPrice) FROM retail_sales), 2
    ) AS RevenuePercentage
FROM retail_sales
GROUP BY Hour
ORDER BY TotalRevenue DESC;

-- Question 11: Which days of the week generate
-- the highest sales performance?

SELECT
    DayName,
    COUNT(DISTINCT DATE(InvoiceDate)) AS ActiveSalesDays,
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    SUM(Quantity) AS TotalUnitsSold,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
    ROUND(
        SUM(TotalPrice) / COUNT(DISTINCT InvoiceNo), 2
    ) AS AverageOrderValue,
    ROUND(
        SUM(TotalPrice) /
        COUNT(DISTINCT DATE(InvoiceDate)), 2
    ) AS AverageDailyRevenue,
    ROUND(
        SUM(TotalPrice) * 100.0 /
        (SELECT SUM(TotalPrice) FROM retail_sales), 2
    ) AS RevenuePercentage
FROM retail_sales
GROUP BY DayName
ORDER BY TotalRevenue DESC;