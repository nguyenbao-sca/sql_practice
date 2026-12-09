-- Task 1:
/* Lab 1: 
Using AdventureWorkDWW2020, tab DimEmployee
Query the list of EmployeeKey, EmployeeFullName (combined from FirstName, MiddleName, LastName)
,Title, and BaseRate for those employees whose BaseRate is higher than the avg BaseRate of employees with their same Title 
Using 3 ways, including Corredlated Subquery, JOIN, Windows Function */
-- My code
USE AdventureWorksDW2020

-- Correlated Subquery
SELECT
	EmployeeKey
	, CONCAT_WS(' ', FirstName, MiddleName, LastName) AS EmployeeFullName
	, Title
	, BaseRate
	, AVG(BaseRate) OVER(partition by Title) AS AvgTitle
FROM DimEmployee e1
WHERE BaseRate > (
	SELECT AVG(BaseRate)
	FROM DimEmployee e2
	WHERE e1.Title = e2.Title
	GROUP BY Title
	)

-- JOIN 
WITH AvgBaseRate AS(
SELECT Title
    , Avg(BaseRate) AS AvgTitle
FROM DimEmployee
GROUP BY Title
)

SELECT
    EmployeeKey
	, CONCAT_WS(' ', FirstName, MiddleName, LastName) AS EmployeeFullName
	, ABR.Title
	, BaseRate
	, AVG(BaseRate) OVER(partition by ABR.Title) AS AvgTitle
FROM DimEmployee AS DE
LEFT JOIN AvgBaseRate AS ABR ON DE.Title = ABR.Title
WHERE DE.BaseRate > ABR.AvgTitle

-- Window Function
SELECT Temp.*
FROM (
SELECT
    EmployeeKey
	, CONCAT_WS(' ', FirstName, MiddleName, LastName) AS EmployeeFullName
	, Title
	, BaseRate
	, AVG(BaseRate) OVER(partition by Title) AS AvgTitle
FROM DimEmployee 
) AS Temp
WHERE Temp.BaseRate > Temp.AvgTitle

-- Task 2: Thực hiện các bài toán bên dưới 
/* Ex3:  
Sử dụng bộ AdventureWorksDW2020, bảng FactInternetSales 
Tính toán báo cáo doanh thu tháng cho phòng Kinh doanh gồm các chỉ số sau  
- Tổng doanh thu (sử dụng cột SalesAmount) từng tháng đặt tên là TotalRev 
- Tổng doanh thu cộng dồn từng tháng trong năm đặt tên là RunningTotalRev 
- Tổng doanh thu tháng liền trước as TotalRevLastMonth  
- Tăng trưởng % so với tổng doanh thu tháng liền trước  
 */  
-- Your code here 
USE AdventureWorksDW2020

;WITH Month_Rev AS(
SELECT
    CONCAT_WS ('/', MONTH(OrderDate), Year(OrderDate)) AS Month
	, Year(OrderDate) AS OrderYear
	, Month(OrderDate) AS OrderMonth
    , SUM(SalesAmount) AS Rev
FROM FactInternetSales AS FIS
GROUP BY Year(OrderDate), Month(OrderDate)
)

SELECT	
	Month
	, Rev AS TotalRev
--	, SUM(Rev) OVER (partition by OrderYear ORDER BY OrderMonth) AS RunningTotalRev -- Monthly Cumulative Rev
	, LAG(Rev) OVER (ORDER BY OrderYear, OrderMonth) AS TotalRevLastMonth
	, FORMAT((Rev - LAG(Rev) OVER (ORDER BY OrderYear, OrderMonth))
	/ LAG(Rev) OVER (ORDER BY OrderYear, OrderMonth), 'P') AS '%Growth'
FROM Month_Rev AS MR

 

/* Ex4:  
Sử dụng bộ AdventureWorksDW2020, bảng FactInternetSales 
Tính toán báo cáo tháng tổng hợp lượng khách hàng cho phòng ban Marketing gồm các chỉ số sau: 
- Tổng số lượng Khách hàng có mua hàng từng tháng đặt tên là NumberofActiveCustomer 
- Tổng số lượng Khách hàng mới mua lần đầu trong tháng đó đặt tên là NumberofNewCustomer  
- Tổng số lượng Khách hàng quay lại trong tháng đó đặt tên là NumberofReturnCustomer 
*/  
-- Your code here 
USE AdventureWorksDW2020
SELECT TOP(5)*
FROM FactInternetSales

-- Opt 1: Using 2 sets (current cus and past cus on period T)--
-- Set 1: Create set of active cus on T
;WITH Current_Cus AS(
SELECT Distinct
	Year(OrderDate) AS OrderYear
	, Month(OrderDate) AS OrderMonth
	, CustomerKey 
FROM FactInternetSales
)
-- Set 2: 
, Past_Cus AS(
SELECT *
FROM Current_Cus CC
WHERE EXISTS(
		SELECT 1
		FROM FactInternetSales FIS
		WHERE CC.CustomerKey = FIS.CustomerKey
		AND FIS.OrderDate < DATEFROMPARTS (CC.OrderYear, CC.OrderMonth, 1)

))
-- Calculate
SELECT
	C. OrderYear
	, C.OrderMonth
	, Count(*) AS NumberofActiveCustomer
	, Count(P.CustomerKey) AS NumberofReturnCustomer 
	, Count(*) -  Count(P.CustomerKey) AS NumberofNewCustomer 
FROM Current_Cus C
LEFT JOIN Past_Cus P
ON C.OrderYear = P.OrderYear
AND C.OrderMonth = P.OrderMonth
AND C.CustomerKey = P.CustomerKey
GROUP BY C.OrderYear, C.OrderMonth
ORDER BY C.OrderYear

-- Opt 2--
; WITH Monthly_cus AS(
SELECT
	Year(OrderDate) AS OrderYear
	, Month(OrderDate) AS OrderMonth
	, COUNT( DIstinct CustomerKey) AS NumberofActiveCustomer
FROM FactInternetSales
GROUP BY Year(OrderDate), Month(OrderDate)
)

, Cus_FirstDate AS(
SELECT 
	CustomerKey
	, MIN(OrderDate) AS FirstPurchaseDate
FROM FactInternetSales
GROUP BY CustomerKey
)

, Monthly_NewCus AS(
SELECT
	Year(FirstPurchaseDate) AS OrderYear
	, Month(FirstPurchaseDate) AS OrderMonth
	, Count(CustomerKey) AS NumberofNewCustomer
FROM Cus_FirstDate
GROUP BY Year(FirstPurchaseDate), Month(FirstPurchaseDate)
)

SELECT
	MC.OrderYear
	, MC. OrderMonth
	, MC.NumberofActiveCustomer
	, MNC.NumberofNewCustomer 
	, MC.NumberofActiveCustomer - MNC.NumberofNewCustomer AS NumberofReturnCustomer
FROM Monthly_cus AS MC
LEFT JOIN Monthly_NewCus AS MNC 
ON MC.OrderYear = MNC. OrderYear
AND MC.OrderMonth = MNC. OrderMonth
ORDER BY OrderYear



/*Ex5:  

Sử dụng bộ AdventureWorksDW2020, bảng FactResellerSales, DimEmployee  
Tính toán báo cáo cho phòng Nhân sự cho ra top 5 nhân viên có doanh thu cao nhất trong hệ thống từng tháng 
Hiển thị EmployeeKey, EmployeeFullName (combine FirstName, MiddleName, LastName), tổng doanh thu tháng của họ  
kèm ParentEmployeeKey đặt tên là ManagerKey và ManagerFullName  
*/  
-- Your code here 
USE AdventureWorksDW2020
SELECT TOP(5) *
FROM DimEmployee

-- Ranking employee based on total rev
; WITH RankTab AS(
SELECT
	Year(OrderDate) AS OrderYear
	, Month(OrderDate) AS OrderMonth
	, EmployeeKey
	, SUM(SalesAmount) AS TotalRev
	, DENSE_RANK() OVER(partition by Year(OrderDate), Month(OrderDate) ORDER BY SUM(SalesAmount) DESC) AS Rank_Rev
FROM FactResellerSales
GROUP BY Year(OrderDate), Month(OrderDate), Employeekey
)
-- Fill in the manager who manages top-ranked employee using self join 
SELECT
	RT.*
	, CONCAT_WS(' ', child.FirstName, child.LastName, child.MiddleName) AS EmployeeName
	, child.ParentEmployeeKey AS ManagerKey
	, CONCAT_WS(' ', parent.FirstName, parent.LastName, parent.MiddleName) AS ManagerName
FROM RankTab AS RT
LEFT JOIN DimEmployee AS child ON RT. EmployeeKey = child.EmployeeKey
LEFT JOIN DimEmployee AS parent ON child.ParentEmployeeKey = parent.EmployeeKey
WHERE Rank_Rev <= 5
ORDER BY OrderYear, OrderMonth, Rank_Rev
 


/* Đọc thêm về Recursive CTE, có thể tham khảo link sau: [https://sqlservertutorial.net/sql-server-basics/sql-server-recursive-cte/] 
và chạy phần ví dụ phía bên dưới để hiểu hơn 

Example: Using AdventureWorksDW2020, table DimEmployee 

Query the Hierarchical Level for the employee whose EmployeeKey = 4. */ 

USE AdventureWorksDW2020; 

WITH EmpCTE AS 

    ( 

SELECT EmployeeKey 

, FirstName 

, ParentEmployeeKey 

FROM dbo.DimEmployee 

WHERE EmployeeKey = 4 -- Give EmplopyeeKey you want to check all Hierarchical Level  

        UNION ALL 

        SELECT Employees.Employeekey 

        , Employees.FirstName 

        , Employees.ParentEmployeeKey 

        FROM dbo.DimEmployee as Employees 

        JOIN EmpCTE  

        on Employees.Employeekey = EmpCTE.ParentEmployeeKey 

    )  

 

SELECT childEmp.EmployeeKey 

        , childEmp.FirstName 

        , childEmp.ParentEmployeeKey 

        , ISNULL(parentEmp.FirstName, 'No boss') as ManagerName 

FROM EmpCTE as childEmp 

LEFT JOIN DimEmployee as parentEmp 

ON childEmp.ParentEmployeeKey = parentEmp.EmployeeKey 

