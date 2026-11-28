
{{ config(materialized='table') }}
WITH complaint_statuses AS (
    SELECT DISTINCT
        status,
        CASE
            WHEN status = 'Closed' THEN 'Closed'
            WHEN status IN ('Open', 'Assigned', 'In Progress')
                THEN 'Active'
            ELSE 'Other'
        END AS status_group
    FROM {{ ref('stg_311') }}
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY status
    ) AS complaint_status_dim_id,
    *
FROM complaint_statuses
