
{{ config(materialized='table') }}
WITH hpd_statuses AS (
    SELECT DISTINCT
        currentstatus,
        violationstatus
    FROM {{ ref('stg_hpd') }}
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY currentstatus, violationstatus
    ) AS hpd_status_dim_id,
    *
FROM hpd_statuses
