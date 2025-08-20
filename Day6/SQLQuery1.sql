/*
Module 15 
Executing Stored Procedures
------------------------------

				Querying Data with Stored Procedures
				Passing Parameters to Stored Procedures
				Creating Simple Stored Procedures
				Working with Dynamic SQL


Lesson 1: Querying Data with Stored Procedures
-----------------------------------------------
			Examining Stored Procedures
			Executing Stored Procedures


Examining Stored Procedures
	- Stored procedures are collections of T-SQL statements stored in a database
	- Procedures can return results, manipulate data, and perform administrative actions on the server
	- With other objects, procedures can provide a trusted application programming interface to a database, insulating applications from database structure changes
			* Use views, functions, and procedures to return data
			* Use procedures to modify and add new data
			* Alter procedure definition in one place, rather than update application code

Executing Stored Procedures
      -Invoke a stored procedure using EXECUTE or EXEC
      -Call procedure with two-part name
      -Pass parameters in @name=value form, using appropriate data type

	  Syntax :
		Create Procedure SP_Name
		Optional Parameters
		AS
		begin
			code..
		end

*/

--SP Can be AS DML (Insert , Update , Delete , Select) or DDL (Create , Alter , Delete)
-- Function can be only Select 
-- parameters in SP CAN BE (IN, OUT) but in Function can be in only
Use Northwind

GO
-- Create Stored Procedure without Parameters
Create Procedure Sp_ShowEmployee
AS
begin
		-- Code
		Select * from Employees
end
GO

--Executing Stored Procudere
Execute Sp_ShowEmployee

-- Create Stored Procedure with Parameters
GO	
Create Procedure Sp_ShowEmployeeByID
@id int -- INT
AS
begin
		-- Code
		Select * from Employees Where EmployeeID = @id
end
GO
Execute Sp_ShowEmployeeByID 5

GO	
Create Procedure Sp_ShowEmployeeWithName
@letter nvarchar(50), 
@RowCounter int out  -- Return a Value
AS
begin
		-- Code
		Select * from Employees Where FirstName like '%'+@letter+'%'
		Set @RowCounter = @@ROWCOUNT
end
GO

Declare @result int
Exec Sp_ShowEmployeeWithName 'm', @result out
Select @result

Exec sp_help 'Sp_ShowEmployeeWithName'
Exec sp_helptext 'Sp_ShowEmployeeWithName' -- here open the script that written to this sp 

Declare @x nvarchar(50)
set @x = 'Select * from Customers'
Exec Sp_ExecuteSQL @x

GO
Create Proc Sp_DynamicSQL
@database nvarchar(50),
@table nvarchar(50),
@Cols nvarchar(50),
@Cond nvarchar(50)
AS
begin 
   Declare @x nvarchar(500)
   Set @x = 'USE '+@database+ ' Select '+@Cols+' from '+@table+ ' Where '+ @Cond
   Exec Sp_ExecuteSQL @x
end 
GO

exec Sp_DynamicSQL 'Northwind','Customers','[CustomerID],[CompanyName],[Country]','Country = ''USA'''
exec Sp_DynamicSQL 'Northwind','Employees','[employeeID],[FirstName],[Country]','Country = ''UK'''

--Programming with T-SQL
--======================== 
/*
Controlling Program Flow

 --=======================================================================================================
 --Lesson 2: Controlling Program Flow
 --=================================

								--Understanding T-SQL Control-of-Flow Language
								--Working with IF?ELSE
								--Working with WHILE
*/
/*
--Understanding T-SQL Control-of-Flow Language
-----------------------------------------------
   SQL Server provides additional language elements that control the flow of execution of T-SQL statements
        - Used in batches, stored procedures, and multistatement functions

   Control-of-flow elements allow statements to be performed in a specified order or not at all
       - The default is for statements to execute sequentially

   Includes IF?ELSE, BEGIN?END, WHILE, RETURN, and others
*/
--=====
-- IF
--===== 
--True
--------

if 1=1
begin 
    print 'welcome in SQL'
end 
-------------------------------------------------------------------
/*
IF?ELSE uses a predicate to determine the flow of the code
The code in the IF block is executed if the predicate evaluates to TRUE 
The code in the ELSE block is executed if the predicate evaluates to FALSE or UNKNOWN
Very useful when combined with the EXISTS operator
*/
--IF ... Else
if 1=2
begin 
    print 'Hello in SQL'
end 
else
begin 
    print 'Finish  SQL Course'
end
 
----------------------------------
IF OBJECT_ID('dbo.t1') IS NULL
	PRINT 'Object does not exist';
ELSE
	select * from t1;
GO

--Meta Data Query 
select * from sys.dm_os_sys_info 
-- IF..Else Example :-
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES  WHERE TABLE_NAME = 'Employees')
   BEGIN 
         PRINT 'There is a Table'
		 select * from employees
   END 
ELSE
   BEGIN  
         PRINT 'Not Found' 
   END
GO

--Working with WHILE
----------------------
-- WHILE enables code to execute in a loop
-- Statements in the WHILE block repeat as the predicate evaluates to TRUE
-- The loop ends when the predicate evaluates to FALSE or UNKNOWN
-- Execution can be altered by BREAK or CONTINUE
 -----------------------------
 --Loop While 
 Declare @x int = 1
 While (@X<=10)
 begin 
    Print concat('Welcome in SQL ',@x )
	set @x+=1 
 end 
 ----------------------------------------
 --break
 -------
 Declare @Number int = 1
 While (@Number<=10)
 begin 
    Print concat('Welcome in SQL ',@Number )
	set @Number= @Number+1 

	if(@number >5)
	  begin
	    break;
	  end
 end 
 GO
 -----------------------------------------------------
 --CONTINUE
 ------------
 Declare @Number int = 1
 While (@Number<=10)
 begin 
    Print concat('Welcome in SQL ',@Number )
	set @Number= @Number+1 

	if(@Number >= 5)
	  begin
	    continue;
	  end
 end
 
 --------------------------------------------------------
 -- WHILE Example :-
DECLARE @empid AS INT = 1,
        @lname AS NVARCHAR(20)
WHILE  @empid <=5    
       BEGIN  
	        SELECT @lname = lastname 
			FROM Employees   
			WHERE EmployeeID = @empid  
			Select @lname  
			SET @empid += 1    
		END
GO 
/*
 Implementing Error Handling
-----------------------------------


-- lessons :-
--------------
       
	    1- Using TRY / CATCH Blocks.
		2- Working with Error Information.


---------------------------------------------------------------------------------------------

-- Lesson 1) Using TRY / CATCH Blocks :-
--------------------------------------------

   - Try...Catch paradigm it is basically two blocks of code with your stored procedures 
     that lets you execute some code, this is the Try section and if there are errors they are handled in the Catch section. 

   - Structured exception handling allows a centralized response to runtime errors :-
                          A) TRY to run a block of commands and CATCH any errors
						  B) Execution moves to the CATCH block of commands when an error occurs
						  C) No need to check every statement to see if an error occurred
						  D) You decide whether the transaction should be rolled back, errors logged, etc.

   - Not all errors can be caught by TRY / CATCH :- 
                          A) Syntax or compile errors.
						  B) Some name resolution errors.

   - TRY block defined by BEGIN TRY...END TRY statements :-
                          A) Place all code that might raise an error between them
						  B) No code may be placed between END TRY and BEGIN CATCH
						  C) TRY and CATCH blocks may be nested
						  D) CATCH block defined by BEGIN CATCH...END CATCH

   - Execution moves to the CATCH block when catchable errors occur within the TRY block
*/

-- Example
-- SQL SERVER 2000 - 2005
SELECT 1 /0 --perform an operation 
IF @@ERROR<> 0   PRINT 'Error :P hahahah :P'
GO

-- SQL SERVER 2005 - 2016 
-- TRY ---- CATCH 

-- Example 
-- Create Stored Procedure
Create PROC Test1
	@First int, @Second int
AS
	BEGIN TRY	
			--Code
			SELECT @First/@Second
	END TRY
	BEGIN CATCH 
			--Code
			SELECT (@First+@Second) *2
	END CATCH
GO

-- Run it , no error , 'Catch not working'
EXEC TEST1 4,2   -- No Error

-- Run it to get errro ' Catch working '
EXEC TEST1 10,0   -- Error 10/0 Can't happen
---------------------------------------------------------------------------------------------
/*
-- Lesson 2) Working with Error Information  :-
--------------------------------------------

          - SQL Server provides a set of metadata about runtime errors 
		    that may be queried (usually in a CATCH block) to return information about runtime errors.
		
		  - See Images Folder...

		  - SQL Server 2012 provides the new THROW statement.
		  - THROW enables you to include error-handling code in a CATCH block 
		    to raise the original runtime error and pass it to an upper layer,
		    such as a calling procedure or client application. 

		 - In previous versions of SQL Server, 
		   developers and administrators used the RAISERROR function to pass user-defined error messages to procedures and client applications.

		 - Use THROW instead of RAISERROR .
*/

-- Example For Error System Functions
-------------------------------------

select * from sys.messages

BEGIN TRY
    SELECT 1/0
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber
     ,ERROR_SEVERITY() AS ErrorSeverity
     ,ERROR_STATE() AS ErrorState
     ,ERROR_PROCEDURE() AS ErrorProcedure
     ,ERROR_LINE() AS ErrorLine
     ,ERROR_MESSAGE() AS ErrorMessage;
END CATCH
GO

-- Example For THROW :-
-- Anywhere 
------------------------
THROW 50002,  -- this number is message number , USER range of 50000 to 2147483647. , System range 1-49999
'I Can send any message any time :P :P ',1


-- Example For THROW :-
-- With TRY....CATCH :-
------------------------
BEGIN TRY
	SELECT 100/0 AS 'Problem'
END TRY
BEGIN CATCH
	PRINT 'error :P';
	THROW 50022,'Type Anything You Want',16
END CATCH
-------------------------------------------------------------------------------------------------------
/*
Implementing Transactions
-----------------------------
-- lessons :-
--------------
	   1- Transactions and the Database Engine.
	   2- Controlling Transactions.
--------------------------------------------------------------------------------------------
-- Lesson 1) Transactions and the Database Engine  :-
-------------------------------------------------------
       - A transaction is a group of tasks defining a unit of work.
	   - The entire unit must succeed or fail together ? no partial completion is permitted.
       - Individual data modification statements are automatically treated as standalone transactions.
       - User transactions can be managed with T-SQL commands: BEGIN/ COMMIT/ROLLBACK TRANSACTION.
	   - SQL Server uses locking mechanisms and the transaction log to support transactions.
	   - Transaction commands identify blocks of code that must succeed or fail together,
	         and provide points where database engine can roll back, or undo, operations.
---------------------------------------------------------------------------------------------
-- Lesson 2) Controlling Transactions  :-
-------------------------------------------
    - BEGIN TRANSACTION :-
	----------------------
	        - BEGIN TRANSACTION marks the starting point of an explicit, user-defined transaction.
			- Transactions last until :-
			               A) COMMIT statement is issued.
			               B) ROLLBACK is manually issued. 
						   C) The connection is broken and the system issues a ROLLBACK.
			- In your T-SQL code: Mark the start of the transaction's work.
	- COMMIT TRANSACTION :-
	-----------------------
	        - COMMIT ensures all of the transaction's modifications are made a permanent part of the database.
			- COMMIT frees resources, such as locks, used by the transaction
			- In your T-SQL code: If a transaction is successful, commit it.
	- ROLLBACK TRANSACTION :-
	-------------------------
	        - A ROLLBACK statement undoes all modifications made in the transaction ,
			  by reverting the data to the state it was in at the beginning of the transaction .
			- ROLLBACK frees resources, such as locks, held by the transaction.
			- Before rolling back, you can test the state of the transaction with the XACT_STATE function.
			- In your T-SQL code: If an error occurs, ROLLBACK to the point of the BEGIN TRANSACTION statement.
	- Using XACT_ABORT :- 
	-----------------------
	        - SQL Server does not automatically roll back transactions when errors occur.
			- To roll back, either use ROLLBACK statements in error-handling logic or enable XACT_ABORT.
			- XACT_ABORT specifies whether SQL Server automatically rolls back the current transaction when a runtime error occurs.
			- SET XACT_ABORT OFF is the default setting.
			- Change XACT_ABORT value with the SET command :- " SET XACT_ABORT ON "
----------------------------------------------------------------------------------------------------------------------------------
/*
-- Understanding of Transactions and Locks
-- ---------------------------------------
-- Review On Transactions:
-- ----------------------
-1- Transactions allow you to define a unit of activity that will be considered 
    atomic :all or nothing.
-2- Transactions are known as ACID (Atomicity, Consistency, Isolation, and Durability).
    * Atomicity ( One Failed All Failed )
    * Consistency ( Data must be in a good form )
    * Isolation (Transaction must be isolated from others ) 
    * Durability (Transaction must be permanent in DB )
-3- Note : Whenever you submit a change to the database, SQL Server first checks 
           whether the pages that need to be affected already reside in cache.
           If they do, the pages are modified in cache. 
           If they don't, they're first loaded from disk into the cache and modified
           there. 
     -SQL Server records the changes in the database's transaction log. 
     Once in a while, a process called checkpoint flushes changed pages 
     ("dirty pages") from cache to the data portion of the database on disk.
-- Every transaction is recorded on DB log to  later recovery (Demonstration)
   Committed   --Rollforward ,written to DB
   Uncommitted --Rollback
-- Locking is used to prevent users from reading data  
   that is in the process of being modified
-- Locking is automatic.
-- Without locking, the database may become logically  incorrect, 
   updates may be lost, and queries against the data may produce 
   unexpected results.
-- SQL server automatically manages locking on the database or its objects OR -
   You Can use locking hints, 
   you use special statements to configure the rules for setting and    
   releasing locks. However, using locking hints is not recommended. 
-- Two main types of lock:
		Read locks ? Allow others to read but not write
		Write locks ? Stop others from reading or writing
-- Locks prevent update conflicts
*/
-- Managing Transactions:
-- Types of transactions
-- ---------------------
-- Autocommit Transactions (Default)
-- ---------------------------------
-- Every statement is committed or rolled back 
   --when it has completed
--If it completes successfully : it is committed
--If it fails : it is rolled back
-------------------------------------------------------------------
*/
Create Proc Sp_Insert
As 
begin 
     begin try 
	          begin tran
			 --Insert table 1 ..
			 --Insert Table 2.
			 Select 'Welcome in Transaction'
			  commit
     End Try 
	 begin Catch
	         Rollback
			 print Error_Message()
	 End Catch

END 
-------------------------------------------------------------
-------------------------vip ex for Transaction ------------------------------
go
create database TranstestDB
go 
use TranstestDB
go 
create table names (ID int identity (1,1), name nvarchar(50),
                    city nvarchar(20),job nvarchar(20));
go 
create table Salary (SalaryID int identity(1,1),nameID int ,
                      Salary decimal (18,2), Bouns decimal (18,2),
					   dis decimal (18,2),net decimal (18,2))
------------------------------------------------
-- procerdue to insert into two Tables 
go
create proc SP_insert_With_Identity
--- table name
@name nvarchar (50),
@City nvarchar (20),
@job nvarchar (20),
---table salary 
@salary decimal (18,2)
as 
declare @nameID int
declare @bouns decimal (18,2) = @salary * 0.10
declare @dis decimal (18,2)   = @salary * 0.05
declare @net decimal (18,2)   = @salary +@bouns - @dis

insert into names values (@name , @city , @job)
set @nameId = (select SCOPE_IDENTITY())
insert into salary values (@nameID,@salary,@bouns,@dis,@net)

go 
exec SP_insert_With_Identity 'yasser','Cairo','Develper',2000

select * from names
select * from salary 
-----------------------------------------------------------
--With Transaction 
-- Do All Or Not All 
--error
------------------------------------------------------------
go
create proc SP_Make_Erro
--- table name
@name nvarchar (50),
@City nvarchar (20),
@job nvarchar (20),
@salary decimal (18,2)
as 
insert into names values (@name , @city , @job)
---table salary 
declare @nameID int
declare @bouns decimal (18,2) = @salary * 'yah'
declare @dis decimal (18,2)   = @salary * 0.05
declare @net decimal (18,2)   = @salary +@bouns - @dis
set @nameId = (select SCOPE_IDENTITY())
insert into salary values (@nameID,@salary,@bouns,@dis,@net)
go 

exec SP_Make_Erro 'yasser','Cairo','Deve',2000
select * from names
select * from salary 
-- here if i use the transaction in this example so yasser will not enter any table of the names or salary 

-----------------------------------------------
-- To Soliving this problem 
go
Create proc SP_Make_Tranc
--- table name
@name nvarchar (50),
@City nvarchar (20),
@job nvarchar (20),
@salary decimal (18,2)
as 
begin try 
	begin transaction --|tarnsaction
		insert into names values (@name , @city , @job)
		---table salary 
		declare @nameID int
		declare @bouns decimal (18,2) = @salary *.1
		declare @dis decimal (18,2)   = @salary * 0.05
		declare @net decimal (18,2)   = @salary +@bouns - @dis
		set @nameId = (select SCOPE_IDENTITY())
		insert into salary values (@nameID,@salary,@bouns,@dis,@net)
	commit transaction
end try
begin catch 
	rollback transaction 
	print error_message()
end catch 
go 
exec SP_Make_Tranc 'Mohamed','Cairo','Deve',2000
select * from names
select * from salary 
-------------------------------------------------------------------------------------------------
