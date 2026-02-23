{{ config(alias='WDAP_FTE_TO_USE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ ref('wdap_fte_to_use_vw') }}
)

SELECT * FROM stage_data
