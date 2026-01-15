IF OBJECT_ID('dbo.dim_rider', 'E') IS NOT NULL
    DROP EXTERNAL TABLE dbo.dim_rider;

CREATE EXTERNAL TABLE dbo.dim_rider
WITH (
    LOCATION = 'star_schema/dim_rider/',
    DATA_SOURCE = [rushilproject1_rushilproject1_dfs_core_windows_net],
    FILE_FORMAT = [SynapseDelimitedTextFormat]
)
AS
SELECT
    TRY_CAST(REPLACE(rider_id,'"','') AS INT) AS rider_id,
    REPLACE(first, '"','') AS first_name,
    REPLACE(last, '"','') AS last_name,
    REPLACE(address, '"','') AS address,
    TRY_CAST(REPLACE(birthday, '"','') AS DATE) AS birthdate,
    CASE WHEN REPLACE(member,'"','') IN ('True','true','1') THEN 1 ELSE 0 END AS is_member,
    CONVERT(INT, FORMAT(TRY_CAST(REPLACE(start_date, '"','') AS DATE), 'yyyyMMdd')) AS account_start_date_key,
    CONVERT(INT, FORMAT(TRY_CAST(REPLACE(end_date, '"','') AS DATE), 'yyyyMMdd')) AS account_end_date_key
FROM dbo.stage_rider
WHERE rider_id <> 'rider_id';

SELECT TOP 100 * FROM dbo.dim_rider;