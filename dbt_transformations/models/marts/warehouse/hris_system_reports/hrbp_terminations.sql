{{ config(alias='HRBP_TERMINATIONS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ ref('hrbp_terminations_vw') }}
)

SELECT * FROM stage_data
