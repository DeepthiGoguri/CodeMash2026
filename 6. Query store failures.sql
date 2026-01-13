/* Demo 6: Query store failures */
/*
USE WideWorldImportersDW
GO
DROP INDEX [OderQuantity] ON [Fact].[Order]
GO
*/
/*clear the Query store */
ALTER DATABASE WideWorldImportersDW

SET QUERY_STORE CLEAR;

/* Clean the procedure cache */
ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE

/*Execute the Stored procedure to Force the plan*/

USE WideWorldImportersDW
GO
EXEC dbo.StockInfo 360;

/*Force the plan. Change the Query_id and Plan_id accordingly*/

EXEC sp_query_store_force_plan @query_id = 1
	,@plan_id = 1;

/* Creating the supporting index */
USE [WideWorldImportersDW]
GO

CREATE NONCLUSTERED INDEX OderQuantity ON [Fact].[Order] ([Quantity]) INCLUDE (
	[Order Key]
	,[Stock Item Key]
	)
GO

/* Rerun the stored procedure */
USE WideWorldImportersDW
GO

EXEC dbo.StockInfo 360;

/* force the plan */
/* Dropping, altering the objects used in the forced plan can cause failures */
/* Drop the index */
USE [WideWorldImportersDW]
GO

DROP INDEX OderQuantity ON [Fact].[Order]

/* Rerun the sp */
USE WideWorldImportersDW
GO

EXEC dbo.StockInfo 360;

/* Check for the failures in Query store (Queries with Forced Plans) */
/*create the index again */
USE [WideWorldImportersDW]
GO

CREATE NONCLUSTERED INDEX OderQuantity ON [Fact].[Order] ([Quantity]) INCLUDE (
	[Order Key]
	,[Stock Item Key]
	)
GO

/* Rerun the sp */
USE WideWorldImportersDW
GO

EXEC dbo.StockInfo 360;

/* Changing the key columns in index */
USE [WideWorldImportersDW]
GO

CREATE INDEX OderQuantity ON [Fact].[Order] (
	[Quantity]
	,[Order Key]
	)
	WITH (DROP_EXISTING = ON);

/* Rerun the sp */
USE WideWorldImportersDW
GO

EXEC dbo.StockInfo 360;
GO

/* Check for the failures in Query store (Queries with Forced Plans) or 
use the catalog views to monitor failures */