IF OBJECT_ID('dbo.dim_station', 'E') IS NOT NULL
    DROP EXTERNAL TABLE dbo.dim_station;

CREATE EXTERNAL TABLE dbo.dim_station
WITH (
    LOCATION = 'star_schema/dim_station/',
    DATA_SOURCE = [rushilproject1_rushilproject1_dfs_core_windows_net],
    FILE_FORMAT = [SynapseDelimitedTextFormat]
)
AS
SELECT
    REPLACE(TRIM(station_id), '"','') AS station_id,
    REPLACE(TRIM(name), '"','') AS station_name,
    TRY_CAST(REPLACE(TRIM(latitude), '"','') AS FLOAT) AS latitude,
    TRY_CAST(REPLACE(TRIM(longitude), '"','') AS FLOAT) AS longitude
FROM dbo.stage_station
WHERE station_id <> 'station_id';
GO

SELECT TOP 100 * FROM dbo.dim_station;