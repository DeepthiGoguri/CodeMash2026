/******** Demo7: Explaining Error States ********/
source - https://learn.microsoft.com/en-us/sql/relational-databases/performance/best-practice-with-the-query-store?view=sql-server-ver16#error-state
readonly_reason
When the desired_state_desc is READ_WRITE and the actual_state_desc is READ_ONLY, 
readonly_reason returns a bit map to indicate why the Query Store is in readonly mode.

1 - database is in read-only mode
2 - database is in single-user mode
4 - database is in emergency mode
8 - database is secondary replica (applies to availability groups and 
Azure SQL Database geo-replication). 
This value can be effectively observed only on readable secondary replicas
*/

--Recovering from the ERROR STATE
--Set QS to read-write mode and check the actual state again.

ALTER DATABASE [StackOverflow2013]
SET QUERY_STORE (OPERATION_MODE = READ_WRITE);
GO

SELECT actual_state_desc, desired_state_desc, current_storage_size_mb,
    max_storage_size_mb, readonly_reason, interval_length_minutes,
    stale_query_threshold_days, size_based_cleanup_mode_desc,
    query_capture_mode_desc
FROM sys.database_query_store_options;

/*
If problem didn't resolve, corruption of Query Store data is persisted on the disk
Starting with SQL Server 2017 (14.x), Query Store can be recovered by 
executing the sys.sp_query_store_consistency_check stored procedure 
within the affected database.


***Query Store must be disabled before you attempt the recovery operation.***/

IF EXISTS (SELECT * FROM sys.database_query_store_options WHERE actual_state=3) 
BEGIN
  BEGIN TRY
    ALTER DATABASE [StackOverflow2013] SET QUERY_STORE = OFF
    Exec [StackOverflow2013].dbo.sp_query_store_consistency_check
    ALTER DATABASE [StackOverflow2013] SET QUERY_STORE = ON
    ALTER DATABASE [StackOverflow2013] SET QUERY_STORE (OPERATION_MODE = READ_WRITE)
  END TRY
 
  BEGIN CATCH 
    SELECT  
      ERROR_NUMBER() AS ErrorNumber  
      ,ERROR_SEVERITY() AS ErrorSeverity  
      ,ERROR_STATE() AS ErrorState  
      ,ERROR_PROCEDURE() AS ErrorProcedure  
      ,ERROR_LINE() AS ErrorLine  
      ,ERROR_MESSAGE() AS ErrorMessage; 
  END CATCH;   
END

/*
For SQL Server 2016 (13.x), you need to clear the data from Query Store as shown.

If the recovery was unsuccessful, you can try clearing Query Store
before you set the read-write mode.
*/

ALTER DATABASE [StackOverflow2013]
SET QUERY_STORE CLEAR;
GO

ALTER DATABASE [StackOverflow2013]
SET QUERY_STORE (OPERATION_MODE = READ_WRITE);
GO

SELECT actual_state_desc, desired_state_desc, current_storage_size_mb,
    max_storage_size_mb, readonly_reason, interval_length_minutes,
    stale_query_threshold_days, size_based_cleanup_mode_desc,
    query_capture_mode_desc
FROM sys.database_query_store_options;






