IF OBJECT_ID('dbo.dim_date', 'E') IS NOT NULL
    DROP EXTERNAL TABLE dbo.dim_date;

CREATE EXTERNAL TABLE dbo.dim_date
WITH (
    LOCATION = 'star_schema/dim_date/',
    DATA_SOURCE = [rushilproject1_rushilproject1_dfs_core_windows_net],
    FILE_FORMAT = [SynapseDelimitedTextFormat]
)
AS
WITH Num AS (
    SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
    FROM sys.all_objects
),
Dates AS (
    SELECT DATEADD(day, n, '2010-01-01') AS [Date]
    FROM Num
    WHERE n < DATEDIFF(day, '2010-01-01', '2050-12-31')
)
SELECT
    CONVERT(INT, FORMAT([Date], 'yyyyMMdd')) AS date_key,
    [Date] AS full_date,
    DAY([Date]) AS day,
    MONTH([Date]) AS month,
    DATENAME(MONTH, [Date]) AS month_name,
    DATEPART(quarter, [Date]) AS quarter,
    YEAR([Date]) AS year,
    CASE WHEN DAY([Date]) = 1 THEN 1 ELSE 0 END AS is_first_day_of_month,
    DATENAME(weekday, [Date]) AS day_of_week
FROM Dates;
GO

SELECT TOP 100 * from dbo.dim_date;