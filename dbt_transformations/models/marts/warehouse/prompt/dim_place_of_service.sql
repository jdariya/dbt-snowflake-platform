{{config(materialized='table')}}
SELECT 
    PLACE_OF_SERVICE_NAME,
    TABLE_RUN_TIMESTAMP,
    PLACE_OF_SERVICE_CODE,
    PLACE_OF_SERVICE_KEY,
    PLACE_OF_SERVICE_KEY AS ID
FROM {{ ref('dim_place_of_service_condensed') }}