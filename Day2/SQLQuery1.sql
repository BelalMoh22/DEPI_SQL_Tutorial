-- Every Solution can Have Many Projects and Each Project has Many Scripts

USE Northwind
GO
/*
Intermediate Query Writing and Data Manipulation                                                Done
Exploring SQL Server data types and their usage                                                 Done 
Writing Data Manipulation Language (DML) statements for inserting, updating, and deleting data  Done
Utilizing built-in functions in queries
*/
--------------------------------------------------------------------------------------------------------
/*
SQL :
1) DDL : Data Definition Language -> Create , Alter , Drop , Truncate
2) DML : Data Manipulation Language -> Insert , Update , Delete
3) DQL : Data Query Language -> Select 
4) DCL : Data Control Language -> Grant , Revoke
*/
-----------------------------------------------------------------------------------------------
/*
Database: Collection OF Objects
	Table , View ->VW , Stored Procedure ->SP, Function -> Fun , trigger ->tr
	Prefix   Table (Start With)   (Lkp  lkpCities)  (Tbl TblInvoices)
	-- LKP : it is a table that contains data that is used to look up other data in the database. ???? ??? ???
	-- LKP : Lookup Table
	-- TBL : Table 
	-- TBL : it is a collection of related data held in a structured format within a database.         
	Postfix (End With)  Database DB
*/
----------------------------------------------------------------------------------------------------------
/*
Data Types in SQL:
    1) INT: 1,2,3,4,5,6,7,8,9,0
    2) Decimal(6,2) 1234.56
    3) nvarchar(50) : 'Ahmed' or '????'    
    4) Datetime :  2023-07-11 10:30:00
    5) Bit : 0 , 1
    6) Varchar(100) : 'Ahmed' ??? ????? ?? ???? ??? 100 ????? ??? ??? ???? ??? ?????? ?????? ??? ???
    7) Char(100) : 'Ahmed' ??? ??? ?? ???? ??? ???? ???? ????? ???? ????????? ??? ?????
    8) Tinyint : 0,1,2,3,4,5,6,7,8,9
    9) Smallint : 0,1,2,3,4,5,6,7,8,9
    10) Bigint : 0,1,2,3,4,5,6,7,8,9
    11) Float : 1.23456789
    12) Real : 1.23456789
    13) Double : 1.23456789
-- Maximum for Varchar by Number is 8000
*/

-----------------------------------------------------------------------------------------------------------
                        --DDL (Data Definition language)
--Create Database 
-- Syntax : Create database <DataBaseName>
-- if the Name is End With DB then it is a Database
--Create database SchoolDB

-- Removing Database
--Drop Database SchoolDB

-- Create Table
USE SchoolDB
Create table TBLStudents (StudentID int Primary Key Identity, 
                          Name nvarchar(100) Not Null,
                          Age Tinyint Not Null,
                          Email varchar(100),
                          Mobile varchar(20),
                          Address varchar(500),
                          Marks Decimal(4,1),
                          DateOfBirth Date ) 

-- Delete Table
--Drop table TBLStudents

-- Add Columns to Table
--Alter table TblStudents Add Courses varchar(100)

-- Update anything in(Modify) Column of Table
--Alter table TblStudents Alter column Address nvarchar(300)

-- Delete Column
--Alter table TblStudents Drop column Address
GO
--------------------------------------------------------------------------
                            --DML (Data Manipulation Language)
--1.Insert
Insert into TBLStudents(Name ,Age , Email , Mobile , Marks , DateOfBirth)
Values ('Belal Mohamed' , 21 , 'belal@gmail.com', 01212005985 , 40.5 , '5-2-2004' )

Insert into TBLStudents Values ('Ahmed Mohamed' , 25 , 'ahmed@gmail.com', 01212005676 , 50.5 , '5-4-2014' )

Insert into TBLStudents(Name ,Age, Marks , DateOfBirth)
Values ('Ali Mohamed' , 21 , 60.5 , '5-2-2010' )

--Insert into TBLStudents
--Values (21 , 'belal@gmail.com', 01212005985 , 40.5 , '5-2-2004', 'Belal Mohamed'  ) -- error


-- Insert Bulk
Insert into TBLStudents Values ('Ahmed Mohamed' , 25 , 'ahmed@gmail.com', 01212005676 , 50.5 , '5-4-2014' ),
('Ahmed Mohamed2' , 25 , 'ahmed@gmail.com', 01212005676 , 50.5 , '5-4-2014' ),
('Ahmed Mohamed3' , 25 , 'ahmed@gmail.com', 01212005676 , 50.5 , '5-4-2014' )
------------------------------------------------------------------------------------
-- Update
Update TBLStudents Set Email = 'All@gmail.com' , 
Mobile=0123335566 Where StudentID=3;

Update TBLStudents Set Email = 'All@gmail.com' , 
Mobile=0123335566 Where StudentID=7;

Update TBLStudents Set Mobile = '0' +Mobile

Insert into TBLStudents
values ('Mariam' , 30 , 'mariam@gmail.com' , '01212222203', 70.5 , '3-03-1990')
---------------------------------------------------------------------------------------
-- Delete
Delete From TBLStudents Where StudentID = 10

Delete From TBLStudents -- Doesn't reset Identity -- DML
--??? ???? ?? ???? ???? ???????  ???? ?? ??? ?? ??????? 
-- reset
--???? ??
-- truncate
-- ????? ????? ???? ?? 
GO
truncate table TblStudents --DDL -- reset Identity 
--------------------------------------------------------------------
-- if i want to assign Identity insert
Set IDENTITY_INSERT TBLStudents ON
Insert into TBLStudents (StudentID ,Name ,Age , Email , Mobile , Marks , DateOfBirth)
values (100 , 'Mariam' , 30 , 'mariam@gmail.com' , '01212222203', 70.5 , '3-03-1990')
Set IDENTITY_INSERT TBLStudents OFF

-- How to reset Identity from Number 4 ?
-- to show the last identity in the table
Select IDENT_CURRENT('TblStudents')

-- to show the increment of the table
Select IDENT_INCR('TblStudents')
DBCC CHECKIDENT('TblStudents' , RESEED , 3)

-- Strucure of Table by Create , Drop , Alter , Tuncate
-- Data of Table by Insert , Update , Delete 
-----------------------------------------------------------------------------------
-- DQL (Data Query Language) -> Select
Select * from TBLStudents
Select 1+5 --6
Select '1'+'5' --15
Select '1'+5 --6
Select '1b'+5 --error
Select Null + 5 -- Null

Use Northwind
Select * from Employees
Select FirstName , LastName From Employees
--Filter
--1.Where
Select * from Employees Where EmployeeID=5

Select * from Employees Where FirstName='Nancy'

Select * from Employees Where BirthDate ='1948-12-08 00:00:00.000' --Equal
Select * from Employees Where BirthDate >'1948-12-08 00:00:00.000' -- greater than
Select * from Employees Where BirthDate < '1948-12-08 00:00:00.000' -- less than
Select * from Employees Where BirthDate <= '1948-12-08 00:00:00.000' -- greater than or Equal
Select * from Employees Where BirthDate >= '1948-12-08 00:00:00.000'-- less than or Equal
Select * from Employees Where BirthDate <> '1948-12-08 00:00:00.000' --Not Equal

Select * from Employees Where EmployeeID=1 or  EmployeeID=5 or  EmployeeID=7

-- in
Select * from Employees Where EmployeeID in (1,6,7)

Select * from Employees Where EmployeeID >2 And  EmployeeID <5

Select * from Employees Where EmployeeID >= 2 And  EmployeeID <= 5

-- Between
Select * from Employees Where EmployeeID  Between 2 And 5

-- Like
-- % : less or more Character
Select * from Employees where firstName like 'A%' --start with A
Select * from Employees where firstName like '%E'
Select * from Employees where firstName like '%A%'--  ?? ???? ???? ? ???? ????
                                                  --  ?? ???? ???? ???? ? ???? ??? ????
                                                  -- ?? ?? ???? ? ?? ??? ???

-- _ -> ??? ?? ??? ? ???? ?????
Select * from Employees where firstName like '____' -- ??? ?? ???? ????
Select * from Employees where firstName like 'A____' -- ??? ???? ?? ? ???? ???? ???? ??  A 
Select * from Employees where firstName like 'A___%' --  ??? ???? ?? ? ???? ???? ???? ?? ?? ????   A   

GO

/*
 -- Operators & Predicates :- 
 -----------------------------
1) Comparison :  
----------------  
=  (equals)
>  (Greater Than)
<  (Less Than)
>= (Greater Than or Equal To)
<= (Less Than or Equal To)
<> (Not Equal)
!= (Not Equal To)       -- Not ANSI
!< (Not Less Than)      -- Not ANSI
!> (Not Greater Than)   -- Not ANSI		
------------------------------------------------------------------------------------
2) Arithmetic :
----------------
+  Addition
-  Subtraction
*  Multiplication
/  Division
%  Modulo
-------------------------------------------------------------------------------------
3) Concatenation :
------------------
+  Combines two strings or more into one string 
------------------------------------------------------------------------------------
4) String Comparison :
-----------------------
=    operator :-  tests to see if both strings are exact matches.
LIKE operator :-  uses wildcards to search for near matches.

LIKE WildCards :- 
------------------ 
%           A substitute for zero or more characters.
_           A substitute for a single character.
[charlist]	Sets and ranges of characters to match.
[^charlist] Matches only a character NOT specified within the brackets.

WildCards Examples :-
----------------------
-- 'sm%'    = word beginning with the letters sm .
-- '%sm'    = word ending with the letters sm .
-- 'sm_'    = word beginning with the letters sm and one more letter .
-- '%sm%'   = word containing the letters sm .
-- '[gs]%'  = word beginning with the letters g  or  s .
-- '[g-s]%' = word beginning with the letters in the range between g to s .
-- 's[^m]%' = word beginning with the letter s but the second letter is not m .

Using Wildcard Characters As Literals
---------------------------------------
-You can use the wildcard pattern matching characters as literal characters. 
-To use a wildcard character as a literal character, enclose the wildcard character in brackets. 
-The following table shows several examples of using the LIKE keyword and the [ ] wildcard characters.

Wildcard Characters As Literals Examples
----------------------------------------
--LIKE '5[%]'   --->  5%
--LIKE '[_]n'   --->  _n
--LIKE '[a-cdf]' ---> a, b, c, d, or f
--LIKE '[-acdf]' ---> -, a, c, d, or f
--LIKE '[ [ ]'   ---> [
--LIKE ']'       ---> ]
--LIKE 'abc[_]d%' ---> abc_d and abc_de
--LIKE 'abc[def]' ---> abcd, abce, and abcf
-------------------------------------------------------------------------------------------------------------------------
5) Logical Operator :-
----------------------
- used to combine condition arguments or to reverse the TRUE/FALSE result of an argument.
AND  ) combines arguments so that results are only returned if both arguments are TRUE.
OR   ) returns TRUE if either of the conditions met.
NOT  ) negates or reverses the result of the expression.
ALL, ANY, EXISTS, and SOME ) are other logical operators that are not as common.

- When combining logical operators be aware of the order that they are processed.
All NOT  expressions are processed first,
AND      is processed next  
OR       being the last operator evaluated. 

Note :-
-------
- In a very large table why would do you think the NOT operator might be the least efficient one to use?
- The NOT operator must first determine if the comparison is TRUE or FALSE and then perform 
  additional processing to change the result to the opposite one. On queries with large row sets 
  this can extra processing can affect performance.
- The logical operators are only evaluated after all arithmetic operators have been evaluated.
Retrieving a Range of values
----------------------------
- BETWEEN is used to test a range of expressions in the same way that >= AND <= does. 
- It takes a low and a high value and tests to see if the expression falls within the range.
- Note : Using BETWEEN assumes that the low and high values are included in the range.
--------------------------------------------------------------------------------------------------------------------
*/
----------------------------------------------------------------------

-- Variables
/*
DECLARE @name char(10);
Set @name = 'Ahmed Alisayed'
Select @name 
GO
DECLARE @name varchar(8000); -- Max is 8000
Set @name = 'A'
Select @name 
GO
DECLARE @name varchar(MAX);
Set @name = 'A'
Select @name 
------------------------
--uni Code 
GO
DECLARE @name nchar(10);
Set @name = N'???? ???'
Select @name
GO
DECLARE @name nvarchar(4000);
Set @name = N'???? ???'
Select @name
*/

--DECLARE @name varchar(100);

-- in Uni code
--DECLARE @name nvarchar(100);
--SET @name ='Ahmed Ali';
--SET @name =N'???? ???'; 
--Print @name  
GO
DECLARE @Date DateTime;
Set @Date=GETDATE()
Select @Date

Declare @Age int;
set @Age = 165;
Select @Age
 

Declare @Salary decimal(5,2)
Set @Salary = 123.45
Select @Salary

-- unique Identifier 
--Select NEWID()

--SP_help nvarchar
--SP_help varchar