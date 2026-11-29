
{{ config(materialized='table') }}
SELECT
    d.date_dim_id AS fk_date,
    l.location_dim_id AS fk_location,
    c.complaint_type_dim_id AS fk_complaint_type,
    a.agency_dim_id AS fk_agency,
    ch.channel_dim_id AS fk_channel,
    s.complaint_status_dim_id AS fk_complaint_status,
    COUNT(*) AS complaint_count,
    SUM(stg.days_to_close) AS total_days_to_close,
    COUNT(stg.days_to_close) AS closed_complaint_count
FROM {{ ref('stg_311') }} AS stg
LEFT JOIN {{ ref('dim_date') }} AS d
    ON stg.complaint_date = d.full_date
LEFT JOIN {{ ref('dim_location') }} AS l
    ON stg.bbl = l.bbl
LEFT JOIN {{ ref('dim_complaint_type') }} AS c
    ON stg.complaint_type = c.complaint_type
    AND COALESCE(stg.descriptor, '') = COALESCE(c.descriptor, '')
    AND COALESCE(stg.resolution_description, '') = COALESCE(c.resolution_description, '')
LEFT JOIN {{ ref('dim_agency') }} AS a
    ON stg.agency = a.agency
    AND stg.agency_name = a.agency_name
LEFT JOIN {{ ref('dim_channel') }} AS ch
    ON stg.open_data_channel_type = ch.open_data_channel_type
LEFT JOIN {{ ref('dim_complaint_status') }} AS s
    ON stg.status = s.status
GROUP BY
    fk_date,
    fk_location,
    fk_complaint_type,
    fk_agency,
    fk_channel,
    fk_complaint_status