{{ config(alias='GA_LABEL') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('GOOGLE_ADS', 'LABEL')}}
)

SELECT * FROM stage_data
