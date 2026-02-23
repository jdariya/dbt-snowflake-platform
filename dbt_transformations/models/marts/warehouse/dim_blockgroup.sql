{{ config(alias='DIM_BLOCKGROUP', materialized='table') }}

SELECT
    LPAD(TO_VARCHAR(GEOID), 12, '0') AS block_group_level_geoid,
    LPAD(TO_VARCHAR(STATEFP), 2, '0')
      || LPAD(TO_VARCHAR(COUNTYFP), 3, '0')
      || LPAD(TO_VARCHAR(TRACTCE), 6, '0') AS tract_level_geoid,
    LPAD(TO_VARCHAR(STATEFP), 2, '0')  AS statefp,
    LPAD(TO_VARCHAR(COUNTYFP), 3, '0') AS countyfp,
    LPAD(TO_VARCHAR(TRACTCE), 6, '0')  AS tractce,
    LPAD(TO_VARCHAR(BLKGRPCE), 1, '0') AS blkgrpce,
    STATENAME,
    COUNTYNAME,
    FULL_LABEL,
    NAMELSAD,
    USPS,
    CENTROID_LAT,
    CENTROID_LON
FROM {{ ref('census_mapping_lookup_vw') }}
