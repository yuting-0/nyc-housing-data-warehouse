
{{ config(materialized='table') }}
WITH violation_classes AS (
    SELECT DISTINCT
        class
    FROM {{ ref('stg_hpd') }}
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY class
    ) AS violation_class_dim_id,
    *
FROM violation_classes
