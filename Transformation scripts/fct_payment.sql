IF OBJECT_ID('dbo.fct_payment', 'E') IS NOT NULL
    DROP EXTERNAL TABLE dbo.fct_payment;

CREATE EXTERNAL TABLE dbo.fct_payment
WITH (
    LOCATION = 'star_schema/fct_payment/',
    DATA_SOURCE = [rushilproject1_rushilproject1_dfs_core_windows_net],
    FILE_FORMAT = [SynapseDelimitedTextFormat]
)
AS
SELECT
    TRY_CAST(payment_id AS INT) AS payment_id,
    TRY_CAST(REPLACE(account_number, '"','') AS INT) AS rider_id,
    TRY_CAST(amount AS DECIMAL(10,2)) AS payment_amount,
    CONVERT(INT, FORMAT(TRY_CAST([date] AS DATE), 'yyyyMMdd')) AS payment_date_key,
    TRY_CAST([date] AS DATE) AS payment_date
FROM dbo.stage_payment
WHERE payment_id <> 'payment_id';
GO

SELECT TOP 100 * FROM dbo.fct_payment
GO