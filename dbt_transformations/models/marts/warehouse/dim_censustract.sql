{{ config(alias='DIM_CENSUSTRACT', materialized='table') }}

WITH tracts AS (
    SELECT DISTINCT
        -- Normalize FIPS codes
        LPAD(TO_VARCHAR(statefp), 2, '0')  AS statefp,
        LPAD(TO_VARCHAR(countyfp), 3, '0') AS countyfp,
        LPAD(TO_VARCHAR(tractce), 6, '0')  AS tractce,

        -- Standard 11-digit Census Tract GEOID
        LPAD(TO_VARCHAR(statefp), 2, '0')
        || LPAD(TO_VARCHAR(countyfp), 3, '0')
        || LPAD(TO_VARCHAR(tractce), 6, '0') AS tract_level_geoid,
        statename,
        countyname
    FROM {{ ref('census_mapping_lookup_vw') }}
),
cbsa AS (
    SELECT DISTINCT
        LPAD(TO_VARCHAR(fipsstatecode), 2, '0')  AS statefp,
        LPAD(TO_VARCHAR(fipscountycode), 3, '0') AS countyfp,
        cbsacode,
        cbsatitle
    FROM {{ ref('cbsa_to_census_mapping_vw') }}
)
SELECT
    t.tract_level_geoid,
    t.statefp,
    t.countyfp,
    t.tractce,
    t.statename,
    t.countyname,
    -- CBSA attributes (NULL if county not in a CBSA)
    c.cbsacode,
    c.cbsatitle
FROM tracts t
LEFT JOIN cbsa c
  ON t.statefp  = c.statefp
 AND t.countyfp = c.countyfp