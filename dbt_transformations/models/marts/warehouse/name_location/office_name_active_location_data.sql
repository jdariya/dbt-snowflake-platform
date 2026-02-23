{{ config(alias='OFFICIAL_NAME_ACTIVE_LOCATION') }}

WITH transform_data AS (
    SELECT
        *
    FROM
    {{ ref('office_name_active_location_data_vw')}}
)

SELECT * FROM transform_data