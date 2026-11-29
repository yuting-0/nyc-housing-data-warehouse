
{{ config(materialized='table') }}
WITH locations AS (
    SELECT
        bbl,
        buildingid AS building_id,
        SAFE_CAST(boroid AS INT64) AS boroid,
        boro AS borough,
        housenumber AS house_number,
        streetname,
        zip AS postcode,
        SAFE_CAST(block AS INT64) AS block,
        SAFE_CAST(lot AS INT64) AS lot,
        CAST(communityboard AS STRING) AS communityboard,
        censustract AS census_tract
    FROM {{ ref('stg_hpd') }}
    UNION DISTINCT
    SELECT
        bbl,
        NULL AS building_id,
        SAFE_CAST(SUBSTR(bbl, 1, 1) AS INT64) AS boroid,
        borough,
        SPLIT(incident_address, ' ')[SAFE_OFFSET(0)] AS house_number,
        street_name AS streetname,
        incident_zip AS postcode,
        SAFE_CAST(SUBSTR(bbl, 2, 5) AS INT64) AS block,
        SAFE_CAST(SUBSTR(bbl, 7, 4) AS INT64) AS lot,
        community_board AS communityboard,
        NULL AS census_tract
    FROM {{ ref('stg_311') }}
)

SELECT
    CAST(bbl AS INT64) AS location_dim_id,
    *
FROM locations
WHERE bbl IS NOT NULL
    AND LENGTH(bbl) = 10
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY bbl
) = 1