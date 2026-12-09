

/*Task 1 (RFM Analysis). Using db AdventureWork DW 2020, tab FactInternetSales
Write query that'll query to implement RFM analysis into several segmentation like: 
Loyal, Promising, Big spenders, New cus, Potential churn, Lost */
USE AdventureWorksDW2019
-- Bang FactInternetSales --> Grain: ma don hang + san pham
/* SELECT SalesOrderNumber, ProductKey
FROM FactInternetSales
GROUP BY SalesOrderNumber, ProductKey
HAVING Count(*) >1 */

-- R: Ngay mua hang gan nhat --> OrderDate
-- F: So lan mua hang --> So hoa don
-- M: Tong tien --> SalesAmount

-- Step 1: Extract list of order bu customer
;WITH CustRFM AS(
SELECT 
	CustomerKey
	, DATEDIFF(DAY, MAX(OrderDate), (SELECT MAX(OrderDate) FROM FactInternetSales)) AS R
	, COUNT( DISTINCT SalesOrderNumber) AS F
	, SUM( SalesAmount) AS M
FROM FactInternetSales
GROUP BY CustomerKey
)

-- Step 2: Scoring by Window Functions Ntile()
, RFMscoring AS(
SELECT 
	CustomerKey
	, Ntile(4) OVER( ORDER BY R DESC) AS Rscore
	, Ntile(4) OVER (ORDER BY F) AS Fscore
	, Ntile(4) OVER (ORDER BY M) AS Mscore
FROM CustRFM
)
-- Step 3: Combine 3 criterias into 1 RFM score
, RFMfinal AS(
SELECT 
	CustomerKey
	, Concat(Rscore, Fscore, Mscore) AS RFM
FROM RFMscoring
)
-- Step 4: Classify RFM segment
/*
Lost: mua tu rat lau roi --> diem RFM bat dau dang 1xx
Potential churn: co kha nang roi bo, mua tu rat lau roi --> 2xx
Loyal: mua gan day, tan suat nhieu, gia tri lon --> [3,4][3,4][3,4]
Promising: mua gan day, tan suat nhieu, nhung gia tri don thap --> [3,4][3,4][1,2]
Big spenders: gia tri cao, tan suat thap --> [3,4][1,2][3,4]
New Cus: mua gan day, tan suat thap --> [3,4][1,2][1,2]
*/
, CusSeg AS(
SELECT
	f.*
	, CASE
		WHEN RFM LIKE '1__' THEN 'Lost'
		WHEN RFM LIKE '2__' THEN 'Potential churn'
		WHEN RFM LIKE '[3,4][3,4][3.4]' THEN 'Loyal'
		WHEN RFM LIKE '[3.4][3.4][1.2]' THEN 'Promising'
		WHEN RFM LIKE '[34][12][34]' THEN 'Big spenders'
		WHEN RFM LIKE '[34][12][12]' THEN 'New Cus'
		ELSE 'Unclassify'
	END AS CustSegment
FROM RFMfinal AS f
)

SELECT
    CustSegment
    , COUNT(CustomerKey) AS TotalCustomers
    , FORMAT(1.0* COUNT(CustomerKey)
        / SUM(COUNT(CustomerKey)) OVER(),'P') AS Percentage
FROM CusSeg
GROUP BY CustSegment


--Task 2. Tính toán các yêu cầu sau   

/* Ex2. Từ bảng FactProductInventory, thống kê tổng số lượng hàng tồn kho (UnitBalance) đối với từng sản phẩm tại ngày cuối cùng của mỗi tháng.  
đồng thời tổng hợp lên tất cả sản phẩm trong tháng  
Kết quả trả ra gồm: Month (định dạng MM-yyyy), EndofMonthDate, EnglishProductName, TotalUnitsBalance 
*/ 
USE AdventureWorksDW2020
SELECT TOP(10)*
FROM FactProductInventory
-- Check grain (don nguyen luu tru nho nhat) => Product + Date
-- CHU Y: Neu o cap cao hon thi can GROUP BY or DISTINCT
SELECT ProductKey, Date
FROM FactProductInventory
GROUP BY ProductKey, Date
HAVING COUNT(*) >1

-- Code
-- Step 1: Get the last day of month for each product
WITH Inventory_EOM AS(
SELECT 
	ProductKey
	, FORMAT(Date,'MM-yyyy') AS Month 
	, Date AS EOM
	, UnitsBalance
FROM FactProductInventory
WHERE Date IN ( SELECT MAX(Date)
FROM FactProductInventory
GROUP BY Year(Date), Month(Date)
) 
)

SELECT
	I.Month
	, I.EOM
	, DP. EnglishProductName
	, SUM(I.UnitsBalance) AS TotalUnitsBalance
FROM Inventory_EOM AS I
LEFT JOIN DimProduct DP 
ON I.ProductKey = DP.ProductKey
GROUP BY 
GROUPING SETS(
(I.Month, EOM, DP.EnglishProductName)
, (I.Month, EOM)
)
ORDER BY I.EOM 
, GROUPING_ID(I.Month, EOM, DP.EnglishProductName)


 

/* Ex3. Từ bảng DimEmployee,  
tính tổng thời gian dài nhất mỗi phòng ban không tuyển dụng bất cứ ai (sử dụng cột HireDate)  
*/ 

-- Explore data
SELECT TOp(10)*
FROM DimEmployee
 -- Tổng thời gia dài nhất mỗi phòng ban không tuyển dụng bất cứ ai
  -- B1: Mỗi phòng ban có các đợt tuyển dụng nào
; WITH hirelist AS(
SELECT DISTINCT
	DepartmentName
	, HireDate
FROM DimEmployee
)
  -- B2: Khoảng cách giữa các đợt tuyển dụng
, cal_day AS(
SELECT
	hl.*
	, LAG(HireDate) OVER(partition by hl.DepartmentName ORDER BY HireDate) AS PreviousDay
	, DATEDIFF(DAY, LAG(HireDate) OVER(partition by hl.DepartmentName ORDER BY HireDate), HireDate) AS DateDiff
FROM hirelist AS hl
)
  -- B3: Lấy ra khoảng cách dài nhất của tuengf phòng ban
SELECT
	DepartmentName
	, MAX(DateDiff) AS LongestNoHiring
FROM cal_day
GROUP BY DepartmentName