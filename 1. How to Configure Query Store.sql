/******** Demo1: How to configure Query Store ********/

/* 
Very important to know the Query Store options
How you configure is very important
sys.database_query_store_options
We are using the StackOverflow2013 database for this Demo
*/

/*Enable Query store on database throught T-sql */

ALTER DATABASE [AdventureWorks]
SET QUERY_STORE = ON (OPERATION_MODE = READ_WRITE);

/* set query store options 
Source code: 
https://docs.microsoft.com/en-us/sql/relational-databases/performance/monitoring-performance-by-using-the-query-store?view=sql-server-ver15
https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-database-query-store-options-transact-sql?view=sql-server-ver16
*/

ALTER DATABASE [AdventureWorks]

SET QUERY_STORE(OPERATION_MODE = READ_WRITE, 
CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), 
DATA_FLUSH_INTERVAL_SECONDS = 3000, MAX_STORAGE_SIZE_MB = 500, 
INTERVAL_LENGTH_MINUTES = 15, SIZE_BASED_CLEANUP_MODE = AUTO,
QUERY_CAPTURE_MODE = AUTO, MAX_PLANS_PER_QUERY = 100, 
WAIT_STATS_CAPTURE_MODE = ON);

/*
Defaults 

MAX_STORAGE_SIZE_MB:
100MB prior to SQL Server 2019 (15.x)
1GB starting with SQL Server 2019 (15.x)
Azure SQL DB- 10GB

INTERVAL_LENGTH_MINUTES
Defines size of time window during which collected runtime statistics 
for query plans are aggregated and persisted.
60 min by Default
Use one of the following values: 1, 5, 10, 15, 30, 60, and 1440 minutes.

flush_interval_seconds
The period for regular flushing of Query Store data to disk in seconds. 
Default value is 900 (15 min).

STALE_QUERY_THRESHOLD_DAYS
Retention period of persisted runtime statistics and inactive queries
30min by Default

SIZE_BASED_CLEANUP_MODE
0 = OFF - size-based cleanup aren't automatically activated.
1 = AUTO - size-based cleanup is automatically activated when size on disk 
reaches 90 percent of max_storage_size_mb. This is the default configuration value.

Size-based cleanup removes the least expensive and oldest queries first. 
It stops when approximately 80 percent of max_storage_size_mb is reached.

max_plans_per_query
200 by default.
0 removes the limit

QUERY_CAPTURE_MODE
1 = ALL - all queries are captured. 
This is the default configuration value for SQL Server 2016 (13.x) and later versions.

2 = AUTO - capture relevant queries based on execution count and resource consumption. 
This is the default configuration value for SQL Database.Default from SQL Sevrer 2019.

3 = NONE - stop capturing new queries. 
Query Store continues to collect compile and runtime statistics 
for queries that were captured already. 
Use this configuration cautiously since you might miss capturing important queries.

4 = CUSTOM - Allows more control over the query capture policy using the 
QUERY_CAPTURE_POLICY options. Applies to SQL Server 2019 (15.x) and later versions.

*/

USE [AdventureWorks];
GO

SELECT actual_state_desc, desired_state_desc, current_storage_size_mb,
    max_storage_size_mb, readonly_reason, interval_length_minutes,
    stale_query_threshold_days, size_based_cleanup_mode_desc,
    query_capture_mode_desc
FROM sys.database_query_store_options;



