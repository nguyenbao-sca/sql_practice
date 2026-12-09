 

-- Task 1 
/* Ex1:  
Using AdventureWorksDW2020, table FactInternetSales 
Calculate either 
TotalRevenue (using SalesAmount column) by EnglishProductName, EnglishProductSubcategoryName, EnglishCategoryName and Grand Revenue */ 
-- Your code here 
USE AdventureWorksDW2020

SELECT
	DP.EnglishProductName
	, DS.EnglishProductSubcategoryName
	, DC.EnglishProductCategoryName
	, FIS.SalesAmount
INTO #SalesTab
FROM FactInternetSales AS FIS
LEFT JOIN DimProduct AS DP ON FIS.ProductKey = DP.ProductKey
LEFT JOIN DimProductSubcategory AS DS ON DS.ProductSubcategoryKey = DP.ProductSubcategoryKey
LEFT JOIN DimProductCategory DC ON DC.ProductCategoryKey = DS.ProductCategoryKey


--Opt1: Using Grouping sets
SELECT
	EnglishProductName
	, EnglishProductSubcategoryName
	, EnglishProductCategoryName
	, SUM(SalesAmount) AS TotalRev
FROM #SalesTab
GROUP BY
GROUPING SETS(
(EnglishProductName, EnglishProductSubcategoryName, EnglishProductCategoryName)
, (EnglishProductSubcategoryName, EnglishProductCategoryName)
, (EnglishProductCategoryName)
,()
)
ORDER BY GROUPING_ID(EnglishProductName, EnglishProductSubcategoryName ,EnglishProductCategoryName)

--Opt 2: Using ROLL UP( cấp cao -> cấp thấp)
SELECT 
	EnglishProductCategoryName
	, EnglishProductSubcategoryName
	, EnglishProductName
	, SUM(SalesAmount) AS TotalRev
FROM #SalesTab
GROUP BY 
ROLLUP(EnglishProductCategoryName, EnglishProductSubcategoryName, EnglishProductName)
ORDER BY GROUPING_ID (EnglishProductName, EnglishProductSubcategoryName, EnglishProductCategoryName)
  

/*Ex2:  
Using AdventureWorksDW2020, table dbo.DimEmployee 
Pivot the number of Employee in DepartmentName: Production, Engineering and Sales for each Gender. 
Then assign result to temp table named #PivotEmp 
*/
-- Your code here 

USE AdventureWorksDW2020

SELECT 
	Gender
	, Production
	, Engineering
	, Sales
INTO #PivotEmp
FROM(
	SELECT
		EmployeeKey
		, Gender
		, DepartmentName 
	FROM DimEmployee
	) AS ST
PIVOT(
COUNT(EmployeeKey)
FOR DepartmentName IN (Production, Engineering, Sales)
) AS PVT
 

-- Ex3: Write query to unpivot table #PivotEmp  
-- Your code here 
SELECT 
	Gender
	, Title
	, NoEmployee
FROM #PivotEmp
UNPIVOT(NoEmployee FOR Title IN (Production, Engineering, Sales) ) AS UPVT

 
-- Task 2. Đọc bổ sung kiến thức về Set operators \
-- (Tham khảo: https://datapot.vn/tim-hieu-ve-toan-tu-tap-hop-set-operators-trong-sql/) và thực hành các bài tập bên dưới 

/* Ex4.  

Sử dung  AdventureWorksDW2020, bảng DimGeography, DimCustomer, DimReseller 
Lấy danh sách các địa điểm (gồm thông tin City, EnglishCountryRegionName) 
mà có đồng thời ít nhất một Khách hàng và một Reseller của công ty đang cư trú */ 
-- Your code here 
USE AdventureWorksDW2020

SELECT
	City
	, EnglishCountryRegionName
FROM DimGeography AS DG
LEFT JOIN DimCustomer AS DC ON DG.GeographyKey = DC.GeographyKey
INTERSECT
SELECT
	City
	, EnglishCountryRegionName
FROM DimGeography AS DG
LEFT JOIN DimReseller AS DR ON DG. GeographyKey = DR. GeographyKey


/* Ex5. Từ danh sách City và EnglishCountryRegionName, của bài 4, tính toán thêm các chỉ số tương ứng từng nơi:  
- Số lượng khách hàng lẻ đặt tên NumberofCustomer 
- Số lượng Reseller đặt tên là NumberofReseller */ 
-- Your code here 
