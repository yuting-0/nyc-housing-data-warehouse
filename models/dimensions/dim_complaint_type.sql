
{{ config(materialized='table') }}
WITH complaint_types AS (

    SELECT DISTINCT
        complaint_type,
        descriptor,
        resolution_description

    FROM {{ ref('stg_311') }}

)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY complaint_type, descriptor, resolution_description
    ) AS complaint_type_dim_id,
    *
FROM complaint_types
