{{ config(alias='SP_SOPHOS_TRAINING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('SOPHOS', 'SOPHOS_TRAINING')}}
)

SELECT * FROM stage_data