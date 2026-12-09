-- Cohort Analysis --
 
/* Ex1. Using Database AdventureWorksDW2020, table dbo.FactInternetSales 
Write a query that'll query Rention Cohort Analysis based on First time Customer Purchase in the period of Jan 2020 to Jan 2021*/ 
USE AdventureWorksDW2020

; WITH List_Order AS (
SELECT 
DISTINCT 
	CustomerKey
	, OrderDate
FROM FactInternetSales
-- ORDER BY CustomerKey
)
 
-- Aggregate the first purchase date and month
, ListMinPurchase AS (
SELECT 
	CustomerKey
	, MIN(OrderDate) AS FirstPurchaseDate
	, FORMAT(MIN(OrderDate),'yyyy-MM') AS FirstPurchaseMonth
FROM List_Order
GROUP BY CustomerKey
)
-- Create Cohort Index DIFF(OrderDate,FirstPurchaseDate)
, CohortIndex AS ( 
SELECT 
	DISTINCT 
	LO.CustomerKey
	, LMP.FirstPurchaseMonth
	, DATEDIFF(MONTH,LMP.FirstPurchaseDate,LO.OrderDate) AS CohortIndex -- So thang khach hang quay tro lai
FROM List_Order as LO 
LEFT JOIN ListMinPurchase AS LMP 
ON LO.CustomerKey = LMP.CustomerKey 
)
-- Cohort analysis
SELECT *
INTO #CohortTab
FROM CohortIndex 
PIVOT(
COUNT(CustomerKey) -- Values
FOR CohortIndex IN (
[0], [1], [2], [3], [4], [5], [6]
, [7],[8],[9], [10], [11], [12] )
) AS PVT
WHERE FirstPurchaseMonth > '2020-01'
ORDER BY FirstPurchaseMonth



SELECT 
	FirstPurchaseMonth
	, FORMAT(1.0*[0]/[0], 'P') AS [0]
	, FORMAT(1.0*[1]/[0], 'P') AS [1]
	, FORMAT(1.0*[2]/[0], 'P') AS [2]
	, FORMAT(1.0*[3]/[0], 'P') AS [3]
	, FORMAT(1.0*[4]/[0], 'P') AS [4]
	, FORMAT(1.0*[5]/[0], 'P') AS [5]
	, FORMAT(1.0*[6]/[0], 'P') AS [6]
	, FORMAT(1.0*[7]/[0], 'P') AS [7]
	, FORMAT(1.0*[8]/[0], 'P') AS [8]
	, FORMAT(1.0*[9]/[0], 'P') AS [9]
	, FORMAT(1.0*[10]/[0], 'P') AS [10]
	, FORMAT(1.0*[11]/[0], 'P') AS [11]
	, FORMAT(1.0*[12]/[0], 'P') AS [12]	
FROM #CohortTab




/* Ex2.(hard) (optional) Sử dụng Database AdventureWorksFull, bảng Sales.SalesOrderHeder 
Xác định các CustomerID của Khách hàng mua hàng từ 2 đơn vào 2 ngày liên tiếp 
 */ 
 USE AdventureWorksFull

 -- Opt 1: Window Function
SELECT 
	DISTINCT CustomerID 
FROM(
	SELECT
		CustomerID
		, OrderDate
		, LEAD(OrderDate) Over(partition by CustomerID ORDER BY OrderDate) AS NextOrderDate
	 FROM Sales.SalesOrderHeader
	 ) AS D
WHERE DATEDIFF(DAY, D.OrderDate, D.NextOrderDate) =1 

-- Opt 2: Self Join
SELECT
 DISTINCT S1.CustomerID
FROM Sales.SalesOrderHeader AS S1
JOIN Sales.SalesOrderHeader AS S2
ON S1.CustomerID = S2.CustomerID
AND S1.OrderDate = S2.OrderDate -1