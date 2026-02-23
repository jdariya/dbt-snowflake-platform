
{{ config(
    alias='PEC_SPECIALTIES_VW'
)}}

WITH specialties_stage_data AS (
    SELECT
        *
    FROM
        {{ ref('specialties') }}
)

SELECT * FROM specialties_stage_data
