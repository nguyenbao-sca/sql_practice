--task 1: % Growth YoY
/* Using Database AdventureWorksFull , table Sales.SalesOrderHeader
Write a query that'll calculate :
• Total Revenue of each Month (from SubTotal column -  mỗi dòng là 1 hóa đơn)
• % Growth of Total Revenue compared with same Month last year (YoY) 
*/

Use AdventureWorksFull

WITH Temp_Sale AS(
SELECT 
	YEAR(OrderDate) AS Year
	, MONTH(OrderDate) AS Month
	, SUM(SubTotal) AS Revenue
FROM Sales.SalesOrderHeader
GROUP BY MONTH(OrderDate), Year(OrderDate)
)

SELECT
	CurrentYear.Year
	, CurrentYear.Month
	, CurrentYear.Revenue AS CurRev
	, LastYear.Revenue AS LastRev
	, FORMAT((CurrentYear.Revenue-LastYear.Revenue)/(LastYear.Revenue), 'P') AS '%Growth'
FROM Temp_Sale AS CurrentYear
LEFT JOIN Temp_Sale AS LastYear 
ON CurrentYear.Year -1 = LastYear.Year
AND CurrentYear.Month = LastYear.Month 
ORDER BY Year, Month


 
--Task 2:
/* Using AdventureWorksDW2019, tables FactResellerSales , DimReseller , DimGeography,
calculate the total revenue (ResellerSalesAmount ) and the number of orders
(NumbeofOrders) for each year and each BussinessType . Calculate this for Resellers
from the City "London" and with a CarrierTrackingNumber that starts with 1 letters,
ends with 1 digits, and has the 7th character as either "C" or "F. "
 
- FactResellerSales (mỗi 1 dòng là 1 sản phẩm được mua trong 1 hóa đơn)==> ProductKey + SaleOrderNumber */
-- Assignment -- 
Use AdventureWorksDW2019

SELECT 
	Year(FRS.OrderDate) AS OrderYear
	, DR.BusinessType
	, SUM(FRS.SalesAmount) AS Revenue
	, Count (Distinct FRS.SalesOrderNumber) AS NumberOrders 
FROM FactResellerSales AS FRS
LEFT JOIN DimReseller AS DR ON FRS.ResellerKey = DR.ResellerKey
LEFT JOIN DimGeography AS DG ON DR.GeographyKey = DG.GeographyKey
WHERE DG.City = 'London'
AND FRS.CarrierTrackingNumber LIKE '[A-Z]%[0-9]'
AND SUBSTRING(FRS.CarrierTrackingNumber, 7,1) IN ('C','F')
GROUP BY Year(FRS.OrderDate), DR.BusinessType
 
 
 

/* Ex3. Sử dụng Database AdventureWorksFull, bảng Sales.SalesOrderHeader 
Xác định danh sách các Khách hàng mua hàng từ 2 đơn trở lên.  
Kết quả trả về gồm các thông tin sau:  
CustomerID 
NumberofOrders */ 

--Your code here 
USE AdventureWorksFull

SELECT 
	CustomerID
	, Count(*) AS NumberofOrders
FROM Sales.SalesOrderHeader 
GROUP BY CustomerID
HAVING COUNT(*) >2

 


/* Ex4. Từ bảng DimProduct, DimSalesTerritory và FactInternetSales, 
Sử du Database AdventureWorksDW2020, từ bảng DimProduct, DimSalesTerritory và FactInternetSales, 
tính tổng doanh thu (đặt tên là InternetTotalSales) 
của từng sản phẩm theo mỗi quốc gia từ bảng DimSalesTerritory. Kết quả trả về gồm có các thông tin sau: 
SalesTerritoryCountry 
ProductKey 
EnglishProductName 
InternetTotalSales 
 */  

--Your code here 
USE AdventureWorksDW2020
 
SELECT 
	DST.SalesTerritoryCountry
	, FIS.ProductKey
	, DP.EnglishProductName
	, SUM(FIS.SalesAmount) AS InternetTotalSales
FROM FactInternetSales AS FIS
LEFT JOIN DimProduct DP ON FIS.ProductKey = DP.ProductKey
LEFT JOIN DimSalesTerritory AS DST ON FIS.SalesTerritoryKey = DST.SalesTerritoryKey
GROUP BY DST.SalesTerritoryCountry
	, FIS.ProductKey
	, DP.EnglishProductName;

 

/* Ex5. Phát triển từ Ex4, tính tỷ trọng % tỷ trọng doanh thu của từng sản phẩm (đặt tên là PercentofTotaInCountry) 
trong Tổng doanh thu của mỗi quốc gia tương ứng 
Kết quả trả về gồm có các thông tin sau: 
SalesTerritoryCountry 
ProductKey 
EnglishProductName 
InternetTotalSales 
PercentofTotaInCountry (định dạng %) 
*/ 
--Your code here 
-- Create one temporary table that tabulate by country
WITH RevbyCountry AS(
SELECT
	DST.SalesTerritoryCountry
	, SUM(FIS.SalesAmount) AS RevenueByCountry
FROM FactInternetSales AS FIS
LEFT JOIN DimSalesTerritory AS DST ON FIS.SalesTerritoryKey = DST.SalesTerritoryKey
GROUP BY SalesTerritoryCountry
)
-- Statistics with Product
, RevbyProduct AS(
SELECT 
	DST.SalesTerritoryCountry
	, FIS.ProductKey
	, DP.EnglishProductName
	, SUM(FIS.SalesAmount) AS InternetTotalSales
FROM FactInternetSales AS FIS
LEFT JOIN DimProduct DP ON FIS.ProductKey = DP.ProductKey
LEFT JOIN DimSalesTerritory AS DST ON FIS.SalesTerritoryKey = DST.SalesTerritoryKey
GROUP BY DST.SalesTerritoryCountry
	, FIS.ProductKey
	, DP.EnglishProductName
)
-- Calculate the weight of revenue by product on Toatal Revenue by Country
SELECT
	RP.* -- thay cho:
	--RP.SalesTerritoryCountry
	--, ProductKey
	--, EnglishProductName
	--, InternetTotalSales
	, FORMAT((InternetTotalSales/RevenueByCountry),'P') AS PercentofTotaInCountry 
FROM RevbyProduct AS RP
LEFT JOIN RevbyCountry AS RC ON RC.SalesTerritoryCountry = RP.SalesTerritoryCountry


-- Opt 2: Window Function --
SELECT
	RP.*
	, FORMAT((InternetTotalSales / RevbyCountry), 'P') AS PercentofTotaInCountry 
FROM (
SELECT 
	DST.SalesTerritoryCountry
	, FIS.ProductKey
	, DP.EnglishProductName
	, SUM(FIS.SalesAmount) AS InternetTotalSales
	, SUm(SUM(FIS.SalesAmount)) OVER( Partition by SalesTerritoryCountry) AS RevbyCountry
FROM FactInternetSales AS FIS
LEFT JOIN DimProduct DP ON FIS.ProductKey = DP.ProductKey
LEFT JOIN DimSalesTerritory AS DST ON FIS.SalesTerritoryKey = DST.SalesTerritoryKey
GROUP BY DST.SalesTerritoryCountry
	, FIS.ProductKey
	, DP.EnglishProductName
) AS RP



/* Ex6. Find returning active customer 
Using Database AdventureWorksFull, table Sales.SalesOrderHeader  
Write a query that'll identify returning active users.  
A returning active user is a user that has made a second purchase within 7 days of any other of their purchases.  
Output a list of CustomerID of these returning active users. 
*/  
-- Your code here 
USE AdventureWorksFull

WITH Cust_Order AS (
SELECT 
	DISTINCT -- remove transations made by the same customer on the same day
	CustomerID
	, OrderDate
FROM Sales.SalesOrderHeader )

SELECT DISTINCT CO.CustomerID
FROM Cust_Order AS CO
INNER JOIN Cust_Order AS Past_CO
ON CO.CustomerID = Past_CO.CustomerID
AND CO.OrderDate >= Past_CO.OrderDate
AND DATEDIFF(DAY,Past_CO.OrderDate, CO.OrderDate) BETWEEN 1 and 7


