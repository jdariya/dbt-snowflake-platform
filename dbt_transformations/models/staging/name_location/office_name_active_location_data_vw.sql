{{ config(alias='OFFICIAL_NAME_ACTIVE_LOCATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('NAME_LOCATION', "OFFICIAL_NAME_LOCATION_LISTING_ACTIVE_LOCATION_DATA")}}
)

SELECT * FROM stage_data