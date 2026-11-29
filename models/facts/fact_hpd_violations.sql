
{{ config(materialized='table') }}
SELECT
    d.date_dim_id AS fk_date,
    l.location_dim_id AS fk_location,
    v.violation_dim_id AS fk_violation,
    c.violation_class_dim_id AS fk_violation_class,
    s.hpd_status_dim_id AS fk_hpd_status,
    COUNT(*) AS violation_count
FROM {{ ref('stg_hpd') }} AS stg
LEFT JOIN {{ ref('dim_date') }} AS d
    ON stg.inspection_date = d.full_date
LEFT JOIN {{ ref('dim_location') }} AS l
    ON stg.bbl = l.bbl
LEFT JOIN {{ ref('dim_violation') }} AS v
    ON COALESCE(stg.novdescription, '') = COALESCE(v.novdescription, '')
    AND COALESCE(stg.rentimpairing, '') = COALESCE(v.rentimpairing, '')
LEFT JOIN {{ ref('dim_violation_class') }} AS c
    ON stg.class = c.class
LEFT JOIN {{ ref('dim_hpd_status') }} AS s
    ON stg.currentstatus = s.currentstatus
    AND stg.violationstatus = s.violationstatus
GROUP BY
    fk_date,
    fk_location,
    fk_violation,
    fk_violation_class,
    fk_hpd_status