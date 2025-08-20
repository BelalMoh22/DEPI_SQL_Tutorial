--Task
--Get the Two  High unitPrice in the OrderDetails table?
























   
--SubQuery 
select distinct top(2)unitprice from [Order Details] order by UnitPrice desc

select max(unitprice) from [Order Details]
union 
select max(unitprice) from [Order Details]
where unitprice < (select max(unitprice) from [Order Details])


select max(unitprice),(select max(unitprice) from [Order Details]
where unitprice < (select max(unitprice) from [Order Details])) from [Order Details] 









-----------------------------------------------------------
--Union 

-- Creating Sample Table
CREATE TABLE A101
(
  ID INT,
  Name  VARCHAR(50),
  Country VARCHAR(50),
  Gender VARCHAR(50),
  Salary SmallMoney
)
GO

-- Inserting Data
INSERT A101
VALUES (1,'Ali','Egypt','Male','1200'),
       (2,'Jon','USA','Male','4500'),
	   (3,'Sara','Egypt','Female','1200'),
	   (4,'Lara','USA','Female','4000'),
	   (5,'Mohamed','UK','Male','5000'),
	   (6,'Katy','UK','Female','2000'),
	   (7,'Samy','Egypt','Male','80000')
GO
-- Display Table
SELECT * FROM A101
GO
-- 1) Grouping by Country & Gender
SELECT Country,
       Gender,
	   SUM(Salary) AS TotalSalary 
FROM A101
GROUP BY Country , Gender
GO
-- 2) Grouping by Country 
SELECT Country,
	   SUM(Salary) AS TotalSalary 
FROM A101
GROUP BY Country 
GO
-- 3) Grouping by Gender
SELECT Gender,
	   SUM(Salary) AS TotalSalary 
FROM A101
GROUP BY  Gender
GO
-- 4)  Total Salary
SELECT SUM(Salary) AS TotalSalary 
FROM A101
GO
---------------------------------------
-- All 4 Result in 1 Report
-- Using UNION ALL
SELECT Country,
       Gender,
	   SUM(Salary) AS TotalSalary 
FROM A101
GROUP BY Country , Gender
UNION ALL
SELECT Country,
       NULL,
	   SUM(Salary) AS TotalSalary 
FROM A101
GROUP BY Country
UNION ALL
SELECT NULL,
       Gender,
	   SUM(Salary) AS TotalSalary 
FROM A101
GROUP BY Gender
UNION ALL
SELECT NULL,
       NULL,
	   SUM(Salary) AS TotalSalary 
FROM A101
GO

-- Same Result With GROUPING SETS
-- better Performance and Readability
SELECT Country,
       Gender,
	   SUM(Salary) AS TotalSalary 
FROM A101
GROUP BY
        GROUPING SETS 
		(
		  (Country,Gender),
		  (Country),
		  (Gender),
		  ())
GO
---------------Cube
SELECT Country,Gender,SUM(Salary) AS TotalSalary 
FROM A101
GROUP BY cube(Country,Gender)
GO
---Group set 
use Northwind
--Rollup
select SUM(quantity),ProductID,OrderID
from [Order Details]
group by rollup( ProductID,OrderID)
-------------------------------------------------------------
--Cube
select SUM(quantity),ProductID,OrderID
from [Order Details]
group by cube( ProductID,OrderID)
-------------------------------------------------------------
--Grouping_ID

select Grouping_ID(ProductID) as p_Group,Grouping_ID(OrderID) as o_Group,SUM(quantity),ProductID,OrderID
from [Order Details]
group by cube( ProductID,OrderID)

------------------------------------------------------------
/*
Module 12 Set Operators 

Lesson 3: Using APPLY
Using the APPLY Operator
The CROSS APPLY Operator
The OUTER APPLY Operator
CROSS APPLY and OUTER APPLY Features

APPLY is a table operator used in the FROM clause
Two forms—CROSS APPLY and OUTER APPLY
Operates on two input tables, referred to as left and right
Right table may be any table expression including 
a derived table or a table-valued function


1-CROSS APPLY
2-OUTER APPLY


SELECT <column_list>
FROM <left_table_source> AS <alias>
[CROSS]|[OUTER] APPLY 
    <right_table_source> AS <alias>;


*/
-----------------------------------------------------------------------
--Lab
Create DataBase CrossApplyDB
go 
use CrossApplyDB
go
Create table Departments (
Id int Primary key identity ,
Name nvarchar(50))
go
insert into Departments values ('IT' ),('Sales'),('HR');
go

Create table Employees (ID int Primary Key identity,
                        Name nvarchar(50),
						Gender Nvarchar(10),
						Salary decimal(9,2),
						DepartementID int Constraint FK_Depart foreign key References Departments (ID));  
go
insert into Employees values ('Ahmed','Male',3000,1),
                             ('retaj','Female',5000,3),
							 ('Mariam','Female',6000,1);
go
select * from Departments
select * from Employees
		  
select e.Name ,e.Salary ,e.Gender ,d.Name
from Departments as d inner join employees as e  
on d.Id = e.DepartementID;

select e.Name ,e.Salary ,e.Gender ,d.Name
from Departments as d left outer join employees as e  
on d.Id = e.DepartementID;

--Cross Apply , Outer Apply 
go
-- TVF 
Create function Fn_show (@id int) 
returns Table
as 
return (select * from employees where DepartementID = @id) 
go
select * from fn_show (1)
go
-------------------------
--Join between Function And table 
--Join
select e.Name ,e.Salary ,e.Gender ,d.Name
from Departments as d inner join fn_show(d.ID) as e  
on d.Id = e.DepartementID;

--Cross Apply  = Inner Join
select e.Name ,e.Salary ,e.Gender ,d.Name
from Departments as d Cross apply fn_show(d.ID) as e 
--on d.Id = e.DepartementID; 


--Outer Apply = Left outer join 
select e.Name ,e.Salary ,e.Gender ,d.Name
from Departments as d left outer join employees as e  
on d.Id = e.DepartementID;


select e.Name ,e.Salary ,e.Gender ,d.Name
from Departments as d outer apply fn_show(d.ID) as e 


-------------------------------------------------------------------------
--The CROSS APPLY Operator
SELECT o.orderid, o.orderdate,od.productid, od.unitprice, od.Quantity 
FROM  Orders AS o
CROSS APPLY (SELECT ProductID, unitprice, Quantity 
FROM [Order Details] AS so 
WHERE so.orderid = o.orderid
) AS od;


go
Create function funtest(@ID int)
returns table 
as 
return (SELECT ProductID, unitprice, Quantity 
FROM [Order Details] AS so 
WHERE so.orderid = @ID)
go


SELECT o.orderid, o.orderdate,od.productid, od.unitprice, od.Quantity 
FROM  Orders AS o
Outer APPLY (select * from funtest(10284)
) AS od;


--OUTER APPLY applies the right table source to each row in the left table source
--All rows from the left table source are returned—values from the right table source are returned where they exist, otherwise NULL is returned
--Most LEFT OUTER JOIN statements can be rewritten as OUTER APPLY statements


SELECT DISTINCT s.country AS supplier_country, 
c.country as customer_country
FROM Suppliers AS s
OUTER APPLY (SELECT country FROM Customers AS cu
WHERE cu.country = s.country
) AS c
ORDER BY supplier_country;
/*================================= Module 13 =====================================================

  -- Lessons :-
  --------------

               1) Creating Windows with OVER.
			   2) Exploring Window Functions.

---------------------------------------------------------------------------------------------------

-- Lesson 1) Creating Windows with OVER :-
------------------------------------------

A) SQL Windowing
-----------------
	            - Windows extend T-SQL's set-based approach.
				- Windows allow you to specify an order as part of a calculation, 
				          without regard to order of input or final output order
			    - Windows allow partitioning and framing of rows to support functions.
				- Window functions can simplify queries that need to find running totals, moving averages, or gaps in data.
--------------------------------------------------------------------------------------
B) Using OVER () 
-----------------
	           - OVER defines a window, or set, of rows to be used by a window function, including any ordering.
			   - With a partition clause, OVER clause restricts the set of rows to those with the same values in the partitioning elements.
			   - By itself, OVER() is unrestricted and includes all rows.
			   - Multiple OVER clauses can be used in a single query, each with its own partitioning and ordering, if needed.
	Syntax :-
	----------
	OVER ( [ <PARTITION BY clause> ] 
	       [ <ORDER BY clause> ] 
	       [ <ROWS or RANGE clause> ] 
	     ) 
------------------------------------------------------------------------------------
C) Partitioning Windows
-------------------------
		       - Partitioning limits a set to rows with same value in the partitioning column.
			   - Use PARTITION BY in the OVER() clause
               - Without a PARTITION BY clause defined, OVER() creates a single partition of all rows
*/
-- PARTITION BY Example :-
SELECT ProductID,
       OrderID ,
       Quantity,
	   SUM(Quantity) OVER ( PARTITION BY ProductID ) AS Total_Quantity_For_Product
FROM  [Order Details]
GO
/*----------------------------------------------------------------------------------
D) Ordering and Framing :-
-----------------------------
    - Window framing allows you to set start and end boundaries within a window partition.
	- UNBOUNDED means go all the way to boundary in direction specified by PRECEDING or FOLLOWING (start or end).
	- CURRENT ROW indicates start or end at current row in partition.
	- ROWS BETWEEN allows you to define a range of rows between two points.
	- Window ordering provides a context to the frame :- 
	        A) Sorting by an attribute enables meaningful position of a boundary
            B) Without ordering, "start at first row" is not useful because a set has no order
*/
SELECT ProductID,
       OrderID,
	   Quantity,   
	   SUM(Quantity) OVER (PARTITION BY ProductID ORDER BY Quantity ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RunningQty 
FROM [Order Details]
GO
---------------------------------------------------------------------------------------------------
/*
-- Lesson 2) Exploring Window Functions :-
-------------------------------------------
           - A window function is a function applied to a window, or set, of rows.
		   - Window functions include aggregate, ranking, distribution, and offset functions
		   - Window functions depend on set created by OVER()
-- Window Aggregate Functions
*/
SELECT   ProductID,
         Quantity,
		 SUM(Quantity) OVER (PARTITION BY ProductID) AS "Total Quantity For Product",
        AVG(Quantity) OVER (PARTITION BY ProductID) AS "Average Quantity For Product"   
FROM   [Order Details]

-- Window Ranking Function
-- With Over 
SELECT   ProductID,
         UnitPrice,
         ROW_NUMBER() OVER (ORDER BY UnitPrice) AS "Row Number",
	     RANK() OVER (ORDER BY UnitPrice) AS Rank,
	     DENSE_RANK() OVER (ORDER BY UnitPrice) AS "Dense Rank"
FROM   Products

-- Window Ranking Functions
-- With OVER AND Partition BY
SELECT   ProductID,
         UnitPrice,
		 ROW_NUMBER() OVER (ORDER BY ProductID) AS "Row Number",
         ROW_NUMBER() OVER (PARTITION BY ProductID ORDER BY ProductID) AS "Row Number Partition"   
FROM   [Order Details]
--============================== Module 13 ==========================================================
/*
================================== Module 14 ===============================================

-- lessons :-
--------------
       
	      -1 Writing Queries with PIVOT and UNPIVOT. 
          -2 Working with Grouping Sets.

---------------------------------------------------------------------------------------------

-- Lesson 1) PIVOT & UNPIVOT :- 
---------------------------------

  -- PIVOT :-
  ------------
           - Pivoting data is rotating data from a rows-based orientation to a columns-based orientation.
		   
		   - Pivoting includes three phases :-
                       1) Grouping    :- Determines from FROM clause which element gets a row in the result set 
                       2) Spreading   :- Provides the distinct values to be pivoted across
                       3) Aggregation :- Performs an aggregation function (such as SUM,Count,etc..)

  -- UNPIVOT :-
  -------------
			- Unpivoting data is the logical reverse of pivoting data
			- Instead of turning rows into columns, unpivot turns columns into rows.
			- This is a technique useful in taking data that has already been pivoted.

			- Unpivoting includes three elements :-
                          1) Source columns to be unpivoted
                          2) Name to be assigned to new values column
                          3) Name to be assigned to names columns

			- Unpivoting does not restore the original data. 
			- Detail-level data was lost during the aggregation process in the original pivot.
			- UNPIVOT has no ability to allocate values to return to original detail values. 
*/
--Ex1:
--pivot table
--===========
-- Creating Test Table
 CREATE TABLE Product(Cust VARCHAR(25), Product VARCHAR(20), QTY INT)
 GO
 -- Inserting Data into Table
 INSERT INTO Product(Cust, Product, QTY)
 VALUES('KATE','VEG',2)
 INSERT INTO Product(Cust, Product, QTY)
 VALUES('KATE','SODA',6)
 INSERT INTO Product(Cust, Product, QTY)
 VALUES('KATE','MILK',1)
 INSERT INTO Product(Cust, Product, QTY)
 VALUES('KATE','BEER',12)
 INSERT INTO Product(Cust, Product, QTY)
 VALUES('FRED','MILK',3)
 INSERT INTO Product(Cust, Product, QTY)
 VALUES('FRED','BEER',24)
 INSERT INTO Product(Cust, Product, QTY)
 VALUES('KATE','VEG',3)
 GO
 
select *
from Product
PIVOT (SUM(QTY) FOR CUST IN (FRED, KATE)) AS pvt
 ORDER BY PRODUCT
-------------------------------------------------------------
select *
from Product
PIVOT (SUM(QTY) FOR PRODUCT IN (VEG, SODA, MILK, BEER, CHIPS)) AS pvt
 ORDER BY CUST
-------------------------------------------------------------
select *
from Product
PIVOT (SUM(QTY) FOR PRODUCT IN (VEG, SODA, MILK, BEER, CHIPS)) AS pvt
 
 UNPIVOT
 (QTY FOR PRODUCT IN (VEG, SODA, MILK, BEER, CHIPS)
 ) AS Unpvt
--------------------------------------------------------------

use tempdb
go
create table t1 (CustomerName Nvarchar(10),
                 ProductName nvarchar(10),
				 Price decimal(9,2));

insert into t1 values ('Ahmed','TShirt',200),
('yasser','TShirt',100),('Ahmed','Shoes',300),
('yasser','Latop',4000),('Ahmed','PC',3200),
('aya','TShirt',300),('aya','latop',5200)

select * from t1

select customerName ,Tshirt , Latop
from (select customerName,ProductName,price from t1) as d
pivot
(
sum(price) for productname in(Tshirt , Latop) 
)as piv

Use Northwind 

select * from orders


select c.CategoryName,od.Quantity,year(o.OrderDate) as OrderYear into p1
from [Order Details] as od inner join Products as p 
on od.ProductID = p.ProductID inner join Categories as c 
on p.CategoryID = c.CategoryID inner join Orders as o 
on od.OrderID =o.OrderID

select * from p1

select Categoryname ,[1996],[1997],[1998] into p2
from (select Categoryname,quantity ,orderYear from p1)as d
pivot (sum(quantity) for orderYear in ([1996],[1997],[1998]) ) as pvt
order by Categoryname

select * from p2

select Categoryname,qty,orderyear
from p2
unpivot (qty for orderyear in ([1996],[1997],[1998])) as u


-----------------------------------------------------------------------

-- Example 1) Pivot
-- For Each Employee ( Count Orders For Each Year )
WITH CTE
AS 
(SELECT EmployeeID,
               OrderID,
			   YEAR(OrderDate) AS OrderYear
        FROM Orders) 
SELECT EmployeeID , [1996], [1997],[1998]
FROM   CTE
PIVOT(Count(OrderID) FOR OrderYear
      IN ([1996], [1997],[1998]) )AS PIVOTT
ORDER BY EmployeeID


-- Lets Make Result From Example 1 Physical Table
-- Using SELECT xx xx xx Into 
WITH CTE
AS (SELECT EmployeeID,
               OrderID,
			   YEAR(OrderDate) AS OrderYear
        FROM Orders) 
SELECT EmployeeID , [1996], [1997],[1998]
INTO TBL1001
FROM   CTE
PIVOT(Count(OrderID) FOR OrderYear
      IN ([1996], [1997],[1998]) )AS PIVOTT
ORDER BY EmployeeID
GO

-- Show New TABLE
SELECT *
FROM TBL1001

-- Using UNPIVOT
SELECT EmployeeID,
       OrderYear,
	   TotalOrders
FROM   TBL1001
UNPIVOT ( TotalOrders  
          FOR OrderYear
		  IN ([1996], [1997],[1998])
		  ) AS UP
Order BY OrderYear,EmployeeID
GO
--================================ Module 14 =================================================

--Module 15 Executing Stored Procedure 
--HOL