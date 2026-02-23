{{ config(alias='SP_PHISHING_TRAINING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('SOPHOS', 'PHISHING_TRAINING')}}
)

SELECT * FROM stage_data