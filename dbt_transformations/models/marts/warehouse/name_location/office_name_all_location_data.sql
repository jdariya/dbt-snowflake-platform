{{ config(alias='OFFICIAL_NAME_ALL_LOCATION') }}

WITH transform_data AS (
    SELECT
        *
    FROM
    {{ ref('office_name_all_location_data_vw')}}
)

SELECT * FROM transform_data