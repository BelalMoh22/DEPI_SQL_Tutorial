--Module 10
									--Using Subqueries
--======================================================================================
--using Sub Query 
--simple subquery
-- 1.Writing Basic Subqueries
--------------------------------
--Note Select * FROM table , view , TVF , Join

--Inner Query
Use Northwind
Select *  , -- outer Query
(Select CONCAT(FirstName , ' ',LastName) From Employees Where EmployeeID = o.EmployeeID) --Correlated : Cannot Execute Alone
From Orders AS o
Where EmployeeID = (Select EmployeeID From Employees where FirstName='Nancy')--Inner Query -- Self-Contained : Can Execute alone

/*
-- each query that you have written has been a single self-contained statement. 
SQL Server also provides the 
ability to nest one query within another in other words, to form subqueries. In a subquery, the results of 
the inner query (subquery) are returned to the outer query. 
-- A subquery is a query that is nested inside a SELECT, INSERT, UPDATE, 
   or DELETE statement, or inside another subquery that can be used 
   anywhere an expression is allowed.
  
-- Why to Use Subqueries?
   - To break down a complex query into a series of logical steps
   - To answer a query that relies on the results of another query

-- Why to Use Joins Rather Than Subqueries?
   - SQL Server executes joins faster than subqueries


 -- Subqueries can be self-contained or correlated
       1-Self-contained subqueries have no dependency on outer query -> can run alone 
       2-Correlated subqueries depend on values from outer query -> cannot run alone
*/

-- Using Subquery as Expression
-- ----------------------------
------------------------------------------------------------

Select * from Customers

Select * from Orders 
Where CustomerID  in (Select CustomerID from Customers where Country = 'Mexico')


-------------- same ex; by inner join-------------------
SELECT c.CustomerID, o.orderid , o.OrderDate , C.CompanyName
FROM Customers AS c JOIN Orders AS o
ON c.CustomerID = o.CustomerID
WHERE c.country = 'Mexico'
-------------------------------------------------------------
--================================================================				    
					--Module 11
					--Using Table Expressions
/*
					Using Views
					Using Inline TVFs
					Using Derived Tables
--Lesson 1: Using Views
		Writing Queries That Return Results from Views
		Creating Simple Views
		Demonstration: Using Views

Views may be referenced in a SELECT statement just like a table
Views are named table expressions with definitions stored in a database
Like derived tables and CTEs, queries that use views can provide encapsulation and simplification
From an administrative perspective, views can provide a security layer to a database
*/
--=================================================================
--Creating Simple Views
-------------------------
--Views are saved queries created in a database by administrators and developers
--Views are defined with a single SELECT statement
--ORDER BY is not permitted in a view definition without the use of TOP, OFFSET/FETCH, or FOR XML
--To sort the output, use ORDER BY in the outer query
--View creation supports additional options beyond the scope of this class

--Create View
GO
Create View VWShowEmpployees
AS
Select FirstName , LastName ,Title , HireDate  from Employees
GO
-- Alter View
Alter View VWShowEmpployees
AS
Select FirstName , LastName ,Title , HireDate, City  from Employees
GO
Select * From VWShowEmpployees
------------------------------------------------------------------------------
-- Scalar Function -> return One Value
-- Table Value Function (TVF) -> return table

-- Create Function
--1.Scalar Function
GO
Create Function FN_sum(@number1 int , @number2 int)
returns int
AS
	Begin
		return @number1 + @number2
	End
GO

Declare @x int = 5
Declare @y int = 10
Select dbo.FN_sum(@x , @y)

--1.TVF Function
GO
Create Function FN_ShowOrdersByEmployee(@employeeid int)
returns table
AS
	return select * from Orders where EmployeeID=@employeeid
GO
Select * from FN_ShowOrdersByEmployee(1)
---------------------------------------------------------------------------
--Derived Table 
Select * from 
(Select CustomerId , Country From Customers Where Country = 'Mexico') AS CountryCust
------------------------------------------------------------------------------------------
--Set Operator
Select Country From Suppliers

Select Country From Customers
-- two tables
 --Union
Select Country,city From Suppliers
Union -- remove redunant data and arrange ascending
Select Country,city From Customers -- here it will arrange with the first data (Country)
--one table

--union all
Select Country From Suppliers
UNION ALL --here with redandunt data and don't arrange the table
Select Country From Customers

/*- INTERSECT :- 
	- Returns only distinct rows that appear in both result sets.
	- Order in which sets are not matters.
*/
-- Get Distinct Country in both Employees & Customers
Select Country From Customers
Intersect
Select Country From Employees

/*
- EXCEPT  :-
		- Returns only distinct rows that appear in the left set but not the right.
		- Order in which sets are specified matters.
*/
-- Get Distinct Country in Customers and Not in Employees
Select Country From Customers
Except
Select Country From Employees
---------------------------------------------------------------------------------
Select count(*) , country
From Employees
Group by Country

Select * , COUNT(*) Over()
from Orders 
/*
 Module 13
 Using Window Ranking, Offset, and Aggregate Functions
--------------------------------------------------------
 Lessons :-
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
			    - Windows allow partitioning and framing of rows support functions.
				- Window functions can simplify queries that need to find running totals, moving averages, or gaps in data.
--------------------------------------------------------------------------------------
B) Using OVER () 
-----------------
	           - OVER defines a window, or set, of rows to be used by a window function, including any ordering.
			   - With a partition clause, OVER clause restricts the set of rows to those with the same values in the partitioning elements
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
Select  * , Count(*) Over( Order by OrderID) from Orders 

Select * from [Order Details]


Select ProductId , Unitprice , Quantity ,Sum(quantity) As SumQuantity
From [Order Details]
Group by ProductId , Unitprice , Quantity --logically wrong
--as
Select ProductId , Unitprice , Quantity ,
Sum(quantity)Over(Partition By ProductId Order by Quantity) 
AS Total_Quantity_For_Product
From [Order Details]
GO

-- Window Ranking Function
-- With Over
Select * from Products

Select FirstName , LastName , Row_Number()Over(Order by FirstName) From Employees
--RowNumber() Must be with Over clause and the over must be with Order by

SELECT   ProductID,UnitPrice,
         ROW_NUMBER() OVER (ORDER BY UnitPrice ) AS "Row Number"
FROM   Products -- Arrange and gave a rownumber and if they are same don't take the same number


SELECT   ProductID,UnitPrice,
	     RANK() OVER (ORDER BY UnitPrice) AS Rank
FROM   Products 
-- Arrange and gave the rank and if they are same take the same number and ignore the number that after it as this example


SELECT   ProductID,UnitPrice,
	     DENSE_RANK() OVER (ORDER BY UnitPrice ) AS "Dense Rank"
FROM   Products -- Arrange and gave the rank and if they are same take the same number and don't ignore the number that after it as this example

SELECT   ProductID,UnitPrice,
         ROW_NUMBER() OVER (ORDER BY UnitPrice) AS "Row Number",
	     RANK() OVER (ORDER BY UnitPrice) AS Rank,
	     DENSE_RANK() OVER (ORDER BY UnitPrice) AS "Dense Rank"
FROM   Products

-- Window Ranking Functions
-- With OVER AND Partition BY
SELECT   ProductID, UnitPrice,
		 ROW_NUMBER() OVER (ORDER BY ProductID) AS "Row Number",
         ROW_NUMBER() OVER (PARTITION BY ProductID ORDER BY ProductID) AS "Row Number Partition"   
FROM   [Order Details]
---------------------------------------------------------------------------------------------------------------
/*Module 14 
--Pivoting 
-----------------------------
---- lessons :-
----------------
--	      -1 Writing Queries with PIVOT 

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
-- Example1 
-------------
use Northwind

create table t1 (CustomerName Nvarchar(10),
                 ProductName nvarchar(10),
				 Price decimal(9,2));

insert into t1 values ('Ahmed','TShirt',200),
('yasser','TShirt',100),('Ahmed','Shoes',300),
('yasser','Latop',4000),('Ahmed','PC',3200),
('aya','TShirt',300),('aya','latop',5200)

insert into t1 values ('Ahmed','TShirt',800)

select * from t1

Select CustomerName , TShirt , Shoes , Laptop , Pc 
from (Select CustomerName , ProductName , Price from t1) AS source --Driven Table
Pivot(sum(price) for ProductName in(TShirt , Shoes,Laptop , Pc ))AS TPivot
-----------------------------------------------------------------------------------
-- Example2
---------------
Select OrderId,EmployeeID , year(OrderDate) AS orderYear into E1 from Orders

Select * from E1

Select  Orderyear,[1],[2],[3],[4],[5],[6],[7],[8], [9]
From(Select OrderId,EmployeeID , OrderYear From E1) AS source
Pivot(Count(OrderID) For EmployeeID in([1],[2],[3],[4],[5],[6],[7],[8], [9])) AS Tpivot

-- Example3
---------------
Use Northwind 
select * from orders
select c.CategoryName,od.Quantity,year(o.OrderDate) as OrderYear into p1
from [Order Details] as od inner join Products as p 
on od.ProductID = p.ProductID inner join Categories as c 
on p.CategoryID = c.CategoryID inner join Orders as o 
on od.OrderID =o.OrderID

select * from p1
Select CategoryName, [1996],[1997],[1998]
from (Select CategoryName, Quantity ,OrderYear from P1) AS Source
pivot (Sum(quantity) For OrderYear in ([1996],[1997],[1998]))as P

-- unpivot
select Categoryname ,[1996],[1997],[1998] into p2
from (select Categoryname,quantity ,orderYear from p1)as d
pivot (sum(quantity) for orderYear in ([1996],[1997],[1998]) ) as pvt
order by Categoryname

select * from p2

select Categoryname,qty,orderyear
from p2
unpivot (qty for orderyear in ([1996],[1997],[1998])) as u
-------------------------------------------------------------------------------------------
Select * From Orders -- 830 Rows

Select Top(2)  EmployeeID ,count(*) AS Counter ,-- 5 --top() --7
(Select FirstName From Employees where EmployeeID=O.EmployeeID ) As EmployeeName
From Orders AS O --1
Where EmployeeID >3 --2
Group by EmployeeID --3
Having count(*) > 70 --4
Order By Counter  --6 
--=
Select Top(2) o.EmployeeID ,E.FirstName AS EmployeeName , count(*) AS Counter   --5    Top --7
From Orders As O Join Employees As E             --1
ON E.EmployeeID = O.EmployeeID
where o.EmployeeID >3          --2
Group By o.EmployeeID ,E.FirstName          --3
Having count(*) >70          --4
Order By Counter  Desc       --6  
---------------------------------------------------------------------------------------------