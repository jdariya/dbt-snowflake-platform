{{ config(alias='calendar_data', materialized='table') }}

WITH transform_data AS (
    SELECT  
        *
    FROM
    SHARED_CALENDARS_FOR_FINANCE_AND_ANALYTICS.PUBLIC.v_calendar_dim 
)

SELECT *
    ,DATEADD(year, 1, date_at) AS SAMEDAYNEXTYEAR
     FROM transform_data