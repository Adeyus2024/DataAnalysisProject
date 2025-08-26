/*Question 1: Top 10 customers by revenue and country, cities.

I selected appropriate column titles, while converting record titles to more descriptive titles given in the instruction. 
i used CAST to round up decimal of money appropriately. 
I used JOIN to connect different tables and GROUP BY to arrange the order of presentation of columns in the output.
Next, I used alias to shorten names of reference tables.
The insight derived here help us to know where our top buyers are, so that we can focus more of our marketing efforts there.*/

SELECT TOP (10) (FirstName + ' ' + ISNULL(MiddleName + ' ','') + LastName) AS CustomerName,
			a.CountryRegion AS Country, 
			a.City AS City,
			CAST (ROUND(SUM (OrderQty * UnitPrice), 2) AS money) AS Revenue 
FROM SalesLT.Customer c
JOIN SalesLT.SalesOrderHeader soh on c.CustomerID = soh.CustomerID
JOIN SalesLT.SalesOrderDetail sod on soh.SalesOrderID = sod.SalesOrderID
JOIN SalesLT.CustomerAddress ca on soh.CustomerID = ca.CustomerID
Join SalesLT.Address a on ca.AddressID = a.AddressID
GROUP BY c.FirstName, c.MiddleName, c.LastName, a.CountryRegion, a.City
ORDER BY Revenue DESC;	

/*Question 2: Customer Segmentation by Revenue.

I selected appropriate column fields from Column table and Sales Order table via Sales Order header, while converting record titles to more descriptive titles given in the instruction. 
i used CAST to round up decimal of money appropriately. I used JOIN to connect different tables and GROUP BY to arrange the order of presentation of columns in the output.
Next, I used alias to shorten names of reference tables.
I segmented the customers based on their total order into Least revenue, Low revenue, Medium revenue and High revenue customers. This segmentation helps in deciding on which category of customers to enrol in Loyalty programs.
It also help in deciding which customers to assign discounts, and so on.*/

SELECT c.CustomerID, 
		(FirstName + ' ' + (ISNULL(MiddleName + ' ', '')) + LastName) AS CustomerName,
		CompanyName, 
		CAST (ROUND(SUM (OrderQty * UnitPrice), 2) AS Money) AS Revenue,
CASE 
	WHEN SUM (OrderQty * UnitPrice) < 5000 THEN 'Least'
	WHEN SUM (OrderQty * UnitPrice) < 40000 THEN 'Low'
	WHEN SUM (OrderQty * UnitPrice) < 70000 THEN 'Medium'
	ELSE 'HIGH'
END AS Segment
FROM SalesLT.Customer c
JOIN SalesLT.SalesOrderHeader soh on c.CustomerID = soh.CustomerID
JOIN SalesLT.SalesOrderDetail sod on soh.SalesOrderID = sod.SalesOrderID
GROUP BY c.CustomerID, c.FirstName, c.MiddleName, c.LastName, c.CompanyName
ORDER BY Revenue DESC;


/*Question 3: LastDay Product Category Purchase
I selected appropriate column fields from Column table and Sales Order table via Sales Order header, while converting record titles to more descriptive titles using AS. 
i used CAST to display the most recent order date as DATE only, without the time - stamp. I used JOIN to connect different tables and WHERE to select and display only the most output.
Next, I used alias to shorten names of reference tables. 
This insight help the company to stockpile more of the latest product demanded by customers*/

SELECT DISTINCT c.CustomerID,
	(c.FirstName + ' ' + ISNULL(c.MiddleName + ' ','') + c.LastName) AS CustomerName,
	p.ProductID, 
	p.Name AS ProductName,
	pc.Name AS CategoryName,
	CAST(soh.OrderDate AS DATE) AS OrderDate
FROM SalesLT.Customer c
JOIN SalesLT.SalesOrderHeader soh on c.CustomerID = c.CustomerID
JOIN SalesLT.SalesOrderDetail sod on soh.SalesOrderID = sod.SalesOrderID
JOIN SalesLT.Product p on sod.ProductID = p.ProductID
JOIN SalesLT.ProductCategory pc on p.ProductCategoryID = pc.ProductCategoryID
WHERE soh.OrderDate = (SELECT MAX(OrderDate) FROM SalesLT.SalesOrderHeader)
ORDER BY CustomerID, ProductName;


/*Question 4: Customer Segment View
I created a customer segment view, using the query that I wrote earlier in question 2, by adding a CREATE VIEW in the initial query, and removing ORDER BY command. */

CREATE VIEW CustomerRevenueSegment AS 
	SELECT c.CustomerID, 
			(FirstName + ' ' + (ISNULL(MiddleName + ' ', '')) + LastName) AS CustomerName,
			CompanyName, 
			CAST (ROUND(SUM (OrderQty * UnitPrice), 2) AS Money) AS Revenue,
	CASE 
			WHEN SUM (OrderQty * UnitPrice) < 5000 THEN 'Least'
			WHEN SUM (OrderQty * UnitPrice) < 40000 THEN 'Low'
			WHEN SUM (OrderQty * UnitPrice) < 70000 THEN 'Medium'
			ELSE 'HIGH'
	
END AS Segment
FROM SalesLT.Customer c
JOIN SalesLT.SalesOrderHeader soh on c.CustomerID = soh.CustomerID
JOIN SalesLT.SalesOrderDetail sod on soh.SalesOrderID = sod.SalesOrderID
GROUP BY c.CustomerID, c.FirstName, c.MiddleName, c.LastName, c.CompanyName


/*Question 5: Top Three Products
I used the DECLARE statement here to define a variable that represent the top three revenue by ranking. 
I also used sub-query to get the TotalRevenue and Ranking of the Revenue by descending order.
then continue by selecting all from the specified subquery result and local variable condition.
This insight will help company to easily keep track of top three selling products for proper stockpiling and marketing. */

DECLARE @Top3Product INT = 3;

WITH TotalRevenue AS (
	SELECT	p.ProductID,
			p.Name AS ProductName,
			pc.Name AS ProductCategory,
			(CAST (ROUND(SUM (OrderQty * UnitPrice), 2) AS money)) AS Revenue,
			RANK () OVER (ORDER BY (CAST (ROUND(SUM (OrderQty * UnitPrice), 2) AS money)) DESC) AS Ranking
	FROM	SalesLT.Product p
	JOIN	SalesLT.SalesOrderDetail sod ON p.ProductID = sod.ProductID
	JOIN	SalesLT.ProductCategory pc ON p.ProductCategoryID = pc.ProductCategoryID
	GROUP BY p.ProductID, p.Name, pc.Name
	)

SELECT  * FROM TotalRevenue
WHERE Ranking <= @Top3Product;