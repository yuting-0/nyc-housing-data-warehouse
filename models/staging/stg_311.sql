
{{ config(materialized='view') }}

SELECT
    * EXCEPT(bbl, incident_zip, borough, complaint_type),

    CAST(bbl AS STRING) AS bbl,
    CAST(incident_zip AS STRING) AS incident_zip,
    UPPER(TRIM(borough)) AS borough,
    UPPER(TRIM(complaint_type)) AS complaint_type,

    DATE(SAFE_CAST(created_date AS TIMESTAMP)) AS complaint_date,

    CASE
        WHEN SAFE_CAST(closed_date AS TIMESTAMP) >= SAFE_CAST(created_date AS TIMESTAMP)
        THEN TIMESTAMP_DIFF(
                SAFE_CAST(closed_date AS TIMESTAMP),
                SAFE_CAST(created_date AS TIMESTAMP),
                MINUTE) / 1440.0
        ELSE NULL
    END AS days_to_close

FROM {{ source('housing_raw', 'raw_311') }}

WHERE unique_key IS NOT NULL

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY unique_key
    ORDER BY resolution_action_updated_date DESC,
             closed_date DESC
) = 1
