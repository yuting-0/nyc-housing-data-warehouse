
{{ config(materialized='table') }}

WITH all_dates AS (
    SELECT complaint_date AS full_date
    FROM {{ ref('stg_311') }}
    UNION DISTINCT
    SELECT inspection_date AS full_date
    FROM {{ ref('stg_hpd') }}
)
SELECT
    CAST(FORMAT_DATE('%Y%m%d', full_date) AS INT64) AS date_dim_id,
    full_date,
    EXTRACT(DAY FROM full_date) AS day,
    EXTRACT(DAYOFWEEK FROM full_date) AS day_of_week,
    FORMAT_DATE('%A', full_date) AS day_name,
    EXTRACT(WEEK FROM full_date) AS week_of_year,
    EXTRACT(DAYOFWEEK FROM full_date) IN (1, 7) AS is_weekend,
    EXTRACT(MONTH FROM full_date) AS month,
    FORMAT_DATE('%B', full_date) AS month_name,
    EXTRACT(QUARTER FROM full_date) AS quarter,
    EXTRACT(YEAR FROM full_date) AS year,
    FORMAT_DATE('%Y-%m', full_date) AS year_month

FROM UNNEST((
    SELECT GENERATE_DATE_ARRAY(MIN(full_date), MAX(full_date))
    FROM all_dates
)) AS full_date
