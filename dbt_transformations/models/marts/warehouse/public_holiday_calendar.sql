{{ config(alias='public_holiday_calendar', materialized='table') }}

WITH transform_data AS (
    SELECT  
        *
    FROM
    SHARED_GOVERNMENT_ESSENTIALS.CYBERSYN.PUBLIC_HOLIDAY_CALENDAR
)

SELECT * FROM transform_data