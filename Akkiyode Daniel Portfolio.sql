USE `adventure works`;

-- 1. What are all products and their subcategory + category names?
SELECT 
    p.Name AS ProductName,
    ps.Name AS SubcategoryName,
    pc.Name AS CategoryName
FROM production_product p
INNER JOIN production_productsubcategory ps 
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
INNER JOIN production_productcategory pc 
    ON ps.ProductCategoryID = pc.ProductCategoryID
ORDER BY pc.Name, ps.Name, p.Name;

-- 2. Which product categories generated the most revenue?
SELECT 
    pc.Name AS CategoryName,
    SUM(sod.LineTotal) AS TotalRevenue
FROM production_productcategory pc
INNER JOIN production_productsubcategory ps 
    ON pc.ProductCategoryID = ps.ProductCategoryID
INNER JOIN production_product p 
    ON ps.ProductSubcategoryID = p.ProductSubcategoryID
INNER JOIN sales_salesorderdetail sod 
    ON p.ProductID = sod.ProductID
GROUP BY pc.Name
ORDER BY TotalRevenue DESC;

-- 3. Who are the top 5 individual customers by total spending?
SELECT
    CONCAT_WS(' ', pp.FirstName, pp.MiddleName, pp.LastName) AS CustomerFullName,
    SUM(soh.TotalDue) AS TotalSpending
FROM person_person pp
INNER JOIN sales_customer c 
    ON pp.BusinessEntityID = c.PersonID
INNER JOIN sales_salesorderheader soh 
    ON c.CustomerID = soh.CustomerID
GROUP BY pp.FirstName, pp.MiddleName, pp.LastName
ORDER BY TotalSpending DESC
LIMIT 5;

-- 4. Which products have never been ordered by any customer?
SELECT p.Name AS ProductName
FROM production_product p
LEFT JOIN sales_salesorderdetail sod 
    ON p.ProductID = sod.ProductID
WHERE sod.ProductID IS NULL
ORDER BY p.Name;

-- 5. Which orders were larger than the average order value?
SELECT 
    soh.SalesOrderID,
    soh.OrderDate,
    soh.TotalDue
FROM sales_salesorderheader soh
WHERE soh.TotalDue > (
    SELECT AVG(TotalDue) 
    FROM sales_salesorderheader
)
ORDER BY soh.TotalDue DESC;

-- 6. Which products cost more than the average price in their own subcategory?
SELECT 
    ps.Name AS SubcategoryName,
    p.Name AS ProductName,
    p.ListPrice
FROM production_product p
INNER JOIN production_productsubcategory ps 
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
WHERE p.ListPrice > (
    SELECT AVG(p2.ListPrice)
    FROM production_product p2
    WHERE p2.ProductSubcategoryID = p.ProductSubcategoryID
)
ORDER BY ps.Name, p.ListPrice DESC;

-- 7. Which sales territories performed above the company-wide average territory revenue?
SELECT 
    st.Name AS TerritoryName,
    SUM(soh.TotalDue) AS TotalSales
FROM sales_salesterritory st
INNER JOIN sales_salesorderheader soh 
    ON st.TerritoryID = soh.TerritoryID
GROUP BY st.Name
HAVING SUM(soh.TotalDue) > (
    SELECT AVG(TerritoryTotal)
    FROM (
        SELECT SUM(TotalDue) AS TerritoryTotal
        FROM sales_salesorderheader
        GROUP BY TerritoryID
    ) AS AvgTerritory
)
ORDER BY TotalSales DESC;

-- 8. Which customers ordered the "Adjustable Race" product more than once?
SELECT
    CONCAT_WS(' ', pp.FirstName, pp.LastName) AS CustomerName,
    COUNT(sod.SalesOrderDetailID) AS OrderCount
FROM person_person pp
INNER JOIN sales_customer c 
    ON pp.BusinessEntityID = c.PersonID
INNER JOIN sales_salesorderheader soh 
    ON c.CustomerID = soh.CustomerID
INNER JOIN sales_salesorderdetail sod 
    ON soh.SalesOrderID = sod.SalesOrderID
WHERE sod.ProductID = (
    SELECT ProductID
    FROM production_product
    WHERE Name = 'Adjustable Race'
)
GROUP BY pp.FirstName, pp.LastName
HAVING COUNT(sod.SalesOrderDetailID) > 1
ORDER BY OrderCount DESC;

-- 9. Which products were sold to customers in the Southwest territory?
SELECT DISTINCT
    p.Name AS ProductName
FROM production_product p
INNER JOIN sales_salesorderdetail sod 
    ON p.ProductID = sod.ProductID
INNER JOIN sales_salesorderheader soh 
    ON sod.SalesOrderID = soh.SalesOrderID
WHERE soh.TerritoryID IN (
    SELECT TerritoryID
    FROM sales_salesterritory
    WHERE Name = 'Southwest'
)
ORDER BY p.Name;

-- 10. Which customers have placed at least one order over $10,000?
SELECT 
    CONCAT_WS(' ', pp.FirstName, pp.LastName) AS CustomerName
FROM person_person pp
INNER JOIN sales_customer c 
    ON pp.BusinessEntityID = c.PersonID
WHERE EXISTS (
    SELECT 1
    FROM sales_salesorderheader soh
    WHERE soh.CustomerID = c.CustomerID
      AND soh.TotalDue > 10000
)
ORDER BY CustomerName;

-- 11. For every order, show the order total and the company-wide average order value.
SELECT 
    soh.SalesOrderID,
    soh.TotalDue,
    (
        SELECT AVG(TotalDue)
        FROM sales_salesorderheader
    ) AS CompanyAverageOrderValue
FROM sales_salesorderheader soh
ORDER BY soh.TotalDue DESC;

-- 12. Show every order line with product name and the customer’s sales territory.
SELECT 
    soh.SalesOrderID,
    sod.OrderQty,
    p.Name AS ProductName,
    st.Name AS TerritoryName
FROM sales_salesorderheader soh
INNER JOIN sales_salesorderdetail sod 
    ON soh.SalesOrderID = sod.SalesOrderID
INNER JOIN production_product p 
    ON sod.ProductID = p.ProductID
INNER JOIN sales_salesterritory st 
    ON soh.TerritoryID = st.TerritoryID
ORDER BY soh.SalesOrderID, sod.SalesOrderDetailID;

-- 13. Which products are priced higher than the average list price across the entire catalog?
SELECT 
    p.Name AS ProductName,
    p.ListPrice
FROM production_product p
WHERE p.ListPrice > (
    SELECT AVG(ListPrice)
    FROM production_product
)
ORDER BY p.ListPrice DESC;

-- 14. For each product subcategory, what is the single most expensive product?
SELECT 
    ps.Name AS SubcategoryName,
    p.Name AS ProductName,
    p.ListPrice
FROM production_product p
INNER JOIN production_productsubcategory ps 
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
WHERE p.ListPrice = (
    SELECT MAX(p2.ListPrice)
    FROM production_product p2
    WHERE p2.ProductSubcategoryID = p.ProductSubcategoryID
)
ORDER BY ps.Name;

-- 15. Which product categories generated more revenue than the average category revenue?
SELECT 
    pc.Name AS CategoryName,
    SUM(sod.LineTotal) AS TotalRevenue
FROM production_productcategory pc
INNER JOIN production_productsubcategory ps 
    ON pc.ProductCategoryID = ps.ProductCategoryID
INNER JOIN production_product p 
    ON ps.ProductSubcategoryID = p.ProductSubcategoryID
INNER JOIN sales_salesorderdetail sod 
    ON p.ProductID = sod.ProductID
GROUP BY pc.Name
HAVING SUM(sod.LineTotal) > (
    SELECT AVG(CategoryRevenue)
    FROM (
        SELECT SUM(sod2.LineTotal) AS CategoryRevenue
        FROM production_productcategory pc2
        INNER JOIN production_productsubcategory ps2 
            ON pc2.ProductCategoryID = ps2.ProductCategoryID
        INNER JOIN production_product p2 
            ON ps2.ProductSubcategoryID = p2.ProductSubcategoryID
        INNER JOIN sales_salesorderdetail sod2 
            ON p2.ProductID = sod2.ProductID
        GROUP BY pc2.ProductCategoryID
    ) AS CategoryAvgs
)
ORDER BY TotalRevenue DESC;