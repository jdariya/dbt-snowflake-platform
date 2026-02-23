{{ config(alias='OFFICIAL_NAME_INACTIVE_LOCATION') }}

WITH transform_data AS (
    SELECT
        *
    FROM
    {{ ref('office_name_inactive_location_data_vw')}}
)

SELECT * FROM transform_data