--Querying Multiple Tables
---------------------------
--================================================
--Types of Relationships
--a. One-One Relationship    (1-1 Relationship)
--b. One-Many Relationship   (1-M Relationship)
--c. Many-Many Relationship  (M-M Relationship)
--================================================
/*
Querying Multiple Tables :-
-----------------------------------------
    -- Lessons :- 
	----------------
	        1- Understanding Joins .
			2- Querying with Inner Joins.
			3- Querying with Outer Joins.
			4- Querying with Cross Joins and Self-Joins.

Querying Multiple Tables
 Inner Join --> retrive all values Execpt Null values
 Outer Join  --> retrive all values and Null values
   - Left Out Join --> retrive all values and Null values but just in the left table
   - Right Out Join  --> retrive all values and Null values but just in the right table
   - Full Out Join --> retrive all values and Null values in the left and right table
Cross Join  --> Multiply two tables by Cartisian Product
Self - Join 
*/
-- Join 
--EX Join 
----------------------------------------
--Code To Create 2 table
Create database Module4DB
go
USE Module4DB
GO

CREATE TABLE Departments(
	ID int Primary Key IDENTITY ,
	Name nvarchar(50) NULL)


CREATE TABLE Employees(
	ID int primary Key IDENTITY,
	Name nvarchar(50) Not NULL,
	salary decimal(9, 2) NULL,
	Job nvarchar(50) NULL,
	departmentID int NULL) --FK

GO
SET IDENTITY_INSERT [dbo].[Departments] ON 
GO
INSERT [dbo].[Departments] ([ID], [Name]) VALUES (1, N'sales')
GO
INSERT [dbo].[Departments] ([ID], [Name]) VALUES (2, N'IT')
GO
INSERT [dbo].[Departments] ([ID], [Name]) VALUES (3, N'HR')
GO
INSERT [dbo].[Departments] ([ID], [Name]) VALUES (4, N'Training')
GO
SET IDENTITY_INSERT [dbo].[Departments] OFF
GO
SET IDENTITY_INSERT [dbo].[employees] ON 

GO
INSERT employees ([ID], [Name], [salary], [Job], [departmentID]) VALUES (1, N'ahmed Ali', CAST(4000.00 AS Decimal(9, 2)), N'DBA', 2)
GO	   
INSERT employees ([ID], [Name], [salary], [Job], [departmentID]) VALUES (2, N'retaj', CAST(5000.00 AS Decimal(9, 2)), N'Developer', 4)
GO	   
INSERT employees ([ID], [Name], [salary], [Job], [departmentID]) VALUES (3, N'Mohammed', CAST(6000.00 AS Decimal(9, 2)), N'HR', 3)
GO	   
INSERT employees ([ID], [Name], [salary], [Job], [departmentID]) VALUES (4, N'Maraim', CAST(1000.00 AS Decimal(9, 2)), N'developer', NULL)
GO
SET IDENTITY_INSERT [dbo].[employees] OFF
GO
----------------------------------------------------------------------------- 
select * from departments
select * from employees

-- Syntax For Inner Join --> JOIN =INNER JOIN
Select e.ID , e.Name ,d.Name AS [Department Name], e.Job , e.salary from Employees as E Join Departments As d
ON d.ID = e.departmentID

--Syntax For Left Outer Join --> Left join = Left outer join
Select e.ID , e.Name ,d.Name AS [Department Name], e.Job , e.salary from Employees as E Left Outer Join Departments As d
ON d.ID = e.departmentID

--Syntax For Right Outer Join --> Right join = Right outer join
Select e.ID , e.Name ,d.Name AS [Department Name], e.Job , e.salary from Employees as E Right Outer Join Departments As d
ON d.ID = e.departmentID

--Syntax For Full Outer Join --> full join = full outer join
Select e.ID , e.Name ,d.Name AS [Department Name], e.Job , e.salary from Employees as E full Join Departments As d
ON d.ID = e.departmentID
-------------------------------------------------------------------------------------------------------------------
--Cross Join --> rows of Table1 * rows of Table2 (first*first , first* second and so on ...)
Select e.ID , e.Name ,d.Name AS [Department Name], e.Job , e.salary from Employees 
as E Cross Join Departments As d
-- or
Select e.ID , e.Name ,d.Name AS [Department Name], e.Job , e.salary from Employees 
as E , Departments As d

--Equi Join == Cross join but by Condition
Select e.ID , e.Name , D.Name AS [DepartmentName] ,salary , Job
from Employees AS E  , Departments AS D
Where d.ID =e.departmentID      

 
-- Call Another Database Without Changing the Original Database
Select E1.FirstName, E2.HireDate 
from Northwind..Employees As E1 Cross Join Northwind..Employees AS E2
Where E1.EmployeeID !=E2.EmployeeID AND E1.HireDate = E2.HireDate

Use Northwind
GO
Select FirstName , ReportsTo From Employees

--Self Join --> Between Table And Itself
Select E.FirstName , E.ReportsTo, Manager.FirstName AS [Manager Name] 
From Employees As E join Employees AS Manager
On Manager.EmployeeID = E.ReportsTo

Select E.FirstName , E.ReportsTo, isnull(Manager.FirstName, 'CEO') AS [Manager Name] 
From Employees As E Left join Employees AS Manager
On Manager.EmployeeID = E.ReportsTo 

--SubQuery And JOIN  
Select * ,
(Select Employees.FirstName From Employees Where EmployeeID = O.EmployeeID)  
From Orders As o

--Nested Join --> Join Between Five Tables
Select O.OrderID , O.OrderDate , O.EmployeeID , E.FirstName , O.CustomerID 
, C.CompanyName ,OD.ProductID , OD.Quantity ,p.ProductName
From Orders AS O Join Employees AS E  --First Join 
ON E.EmployeeID = O.EmployeeID JOIN Customers AS c --SECOND JOIN
On C.CustomerID = O.CustomerID  Join [Order Details] AS OD --THIRD JOIN
ON o.OrderID = OD.OrderID Join Products as P  --Fourth Join
ON p.ProductID = od.ProductID

-- Without Coding --> 1.Right click and Choose Design Query in Editor

SELECT        Employees.FirstName, Orders.OrderID, Orders.OrderDate, Orders.EmployeeID AS EID, [Order Details].Quantity, [Order Details].UnitPrice, [Order Details].ProductID, Products.ProductName
FROM            Employees INNER JOIN
                         Orders ON Employees.EmployeeID = Orders.EmployeeID INNER JOIN
                         [Order Details] ON Orders.OrderID = [Order Details].OrderID INNER JOIN
                         Products ON [Order Details].ProductID = Products.ProductID
WHERE        (Orders.EmployeeID > 5)
ORDER BY EID
--------------------------------------------------------------------------------------------------------------
/*
*) Adding Data to Tables
-----------------------------
		Using INSERT to Add Data
		Using INSERT with Data Providers
		Using SELECT INTO
*/		
--Using SELECT INTO
/*
*)The new table is based on query column structure
     - Uses column names, data types, and null settings
     - Does not copy constraints or indexes
*/
--DDL & DML

select * from Employees Where EmployeeID >3

-- Select Rows From Employees And Create Table Called NewEmployee and insert rows in it 
Select *  Into NewEmployee from  Employees Where EmployeeID >3

Select * From NewEmployee
--------------------------------------------------------------------------------------------------
--Using MERGE to Modify Data
--==============================
/*
MERGE modifies data based on a condition
When the source matches the target
When the source has no match in the target
When the target has no match in the source


MERGE TOP (10) 
INTO	Store 		AS Destination
USING	StoreBackup 	AS StagingTable
	ON(Destination.Key = StagingTable.Key)

WHEN NOT MATCHED THEN
	INSERT (C1,..)
	VALUES (Source.C1,..)
WHEN MATCHED THEN 
	UPDATE SET Destination.C1 = StagingTable.C1,..;
*/

Create table MonthTrans
(
 id int , Name nvarchar(50),total decimal(9,2), Gtotal decimal(9,2)
)
go
Create table DayTrans
(
 id int , Name nvarchar(50),total decimal(9,2)
)

insert into MonthTrans values (1,'retaj',2000 ,5000),
(2,'Osama',1000 ,4000),(3,'Mariam',200 ,1000)
select *from MonthTrans 


insert into DayTrans values (1,'retaj',250),
(2,'Osama',100),(4,'sayed',100),(5,'ahemd',500)

-- Merge Two Tables 
merge into monthtrans as Mt --Target
using daytrans as DT
on mt.id = dt.id
When Matched then 
	Update Set mt.total = mt.total +dt.total
When not Matched by Target then 
	insert (id,name,total)values (dt.id , dt.name , dt.total); --merge statment must end with semi-colon
delete from DayTrans

select * from monthtrans
select * from Daytrans
-------------------------------------------------------------------------------------------------------
 /*
-- Module 9) Grouping and Aggregating Data :-
---------------------------------------------
   -- Lessons :-
      ---------
	                     2)- Group By Clause.
						 3)- Having Clause.
----------------------------------------------------------------------------------------------------------------------
*/
/*
-- Lesson 2) Group By Clause :-
--------------------------------------
       - GROUP BY creates groups for output rows, according to unique combination of values specified in the GROUP BY clause.
	   - GROUP BY calculates a summary value for aggregate functions in subsequent phases.
	   - All columns in SELECT, HAVING, and ORDER BY must appear in GROUP BY clause or be inputs to aggregate expressions.
	   - Aggregate functions are commonly used in SELECT clause, summarize per group.
	   - Aggregate functions may refer to any columns, not just those in GROUP BY clause.
*/
Select * from Employees

Select count(*) from Employees

--Group by
Select count(*) , Country 
From Employees
Group by Country

Select count(*) as Counter, City --5
From Employees --1
Where Country ='USA'--2
Group by City --3
Having Count(*) <5   --4
Order by Counter --6
/*
-- Lesson 3) Having Clause :-
-------------------------------------
      - HAVING clause provides a search condition that each group must satisfy.
	  - HAVING clause is processed after GROUP BY.
	  - WHERE  :- filters rows before groups created
      - HAVING :- filters groups Controls which groups are passed to next logical phase.
*/