
{{ config(materialized='view') }}

SELECT
    * EXCEPT(bbl, zip, boro, class),

    CAST(bbl AS STRING) AS bbl,
    CAST(zip AS STRING) AS zip,
    UPPER(TRIM(boro)) AS boro,
    UPPER(TRIM(class)) AS class,

    DATE(SAFE_CAST(inspectiondate AS TIMESTAMP)) AS inspection_date

FROM {{ source('housing_raw', 'raw_hpd') }}

WHERE violationid IS NOT NULL

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY violationid
    ORDER BY currentstatusdate DESC
) = 1