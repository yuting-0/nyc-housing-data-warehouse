
{{ config(materialized='table') }}

WITH agencies AS (
    SELECT DISTINCT
        agency,
        agency_name,
        'City Agency' AS agency_type

    FROM {{ ref('stg_311') }}

)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY agency, agency_name
    ) AS agency_dim_id,
    *
FROM agencies
