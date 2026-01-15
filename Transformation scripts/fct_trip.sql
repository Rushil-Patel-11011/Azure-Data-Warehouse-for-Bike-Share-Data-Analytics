IF OBJECT_ID('dbo.fct_trip', 'E') IS NOT NULL
    DROP EXTERNAL TABLE dbo.fct_trip;

CREATE EXTERNAL TABLE dbo.fct_trip
WITH (
    LOCATION = 'star_schema/fct_trip/',
    DATA_SOURCE = [rushilproject1_rushilproject1_dfs_core_windows_net],
    FILE_FORMAT = [SynapseDelimitedTextFormat]
)
AS
SELECT
    REPLACE(TRIM(trip.ride_id), '"','') AS trip_id,
    TRY_CAST(REPLACE(TRIM(trip.member_id), '"', '') AS INT) AS rider_id,
    REPLACE(TRIM(trip.rideable_type), '"','') AS ride_type,

    -- Start and End DateTimes
    TRY_CAST(REPLACE(TRIM(trip.started_at), '"','') AS DATETIME2) AS trip_start_datetime,
    TRY_CAST(REPLACE(TRIM(trip.ended_at), '"','') AS DATETIME2) AS trip_end_datetime,

    -- Keys for joining with dim_date
    CONVERT(INT, FORMAT(TRY_CAST(REPLACE(TRIM(trip.started_at), '"','') AS DATE), 'yyyyMMdd')) AS trip_start_date_key,
    CONVERT(INT, FORMAT(TRY_CAST(REPLACE(TRIM(trip.ended_at), '"','') AS DATE), 'yyyyMMdd')) AS trip_end_date_key,

    -- Station IDs
    REPLACE(TRIM(trip.start_station_id), '"','') AS start_station_id,
    REPLACE(TRIM(trip.end_station_id), '"','') AS end_station_id,

    -- Trip Duration (minutes)
    DATEDIFF(
        MINUTE,
        TRY_CAST(REPLACE(TRIM(trip.started_at), '"','') AS DATETIME2),
        TRY_CAST(REPLACE(TRIM(trip.ended_at), '"','') AS DATETIME2)
    ) AS trip_duration,

    -- Rider Age at Trip
    DATEDIFF(YEAR, r.birthdate, TRY_CAST(REPLACE(TRIM(trip.started_at), '"','') AS DATE))
      - CASE WHEN FORMAT(r.birthdate, 'MMdd') > FORMAT(TRY_CAST(REPLACE(TRIM(trip.started_at), '"','') AS DATE), 'MMdd') THEN 1 ELSE 0 END
      AS rider_age_at_trip

FROM dbo.stage_trip trip
LEFT JOIN dbo.dim_rider r
    ON TRY_CAST(REPLACE(TRIM(trip.member_id), '"', '') AS INT) = r.rider_id
WHERE 
    TRY_CAST(REPLACE(TRIM(trip.started_at), '"','') AS DATETIME2) IS NOT NULL
    AND TRY_CAST(REPLACE(TRIM(trip.ended_at), '"','') AS DATETIME2) IS NOT NULL;

SELECT TOP 100 * FROM dbo.fct_trip;
