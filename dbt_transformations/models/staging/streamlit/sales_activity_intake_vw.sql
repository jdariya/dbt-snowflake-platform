{{ config(alias='SALES_ACTIVITY_INTAKE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ source('STREAMLIT', 'SALES_ACTIVITY_INTAKE') }}
)

SELECT * FROM stage_data
