Print 'Welcome in SQL Server' -- here meesage only
Print 5 + 20
GO
Print GetDate()
--Select 'Welcome in SQL Server' -- here this will printed in table form

Use Northwind

-- single line comment
/*
Multi-Line 
Comment 
*/

--Select @@VERSION

--Select 'Select First Time'

--(Query From Table) Select  From Table
--ex:
--Select FirstName from Employees
--Select * from Employees

-- Expression (Full Name)
-- Alias : it is a name for a column or a table which is used to give a temporary name to a column or a table 
--Select FirstName , LastName , FirstName + ' '+LastName As FullName From Employees 

Select 8 From Employees -- here 8 is Expression so it will return 8 9 times
