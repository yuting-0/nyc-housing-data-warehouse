
{{ config(materialized='table') }}
WITH violations AS (
    SELECT DISTINCT
        novdescription,
        rentimpairing
    FROM {{ ref('stg_hpd') }}
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY novdescription, rentimpairing
    ) AS violation_dim_id,
    *
FROM violations
