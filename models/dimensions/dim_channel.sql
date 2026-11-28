
{{ config(materialized='table') }}

WITH channels AS (
    SELECT DISTINCT
        open_data_channel_type,
        CASE
            WHEN open_data_channel_type IN ('ONLINE', 'MOBILE')
                THEN 'Digital'
            WHEN open_data_channel_type = 'PHONE'
                THEN 'Phone'
            ELSE 'Other'
        END AS channel_group

    FROM {{ ref('stg_311') }}

)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY open_data_channel_type
    ) AS channel_dim_id,
    *
FROM channels
