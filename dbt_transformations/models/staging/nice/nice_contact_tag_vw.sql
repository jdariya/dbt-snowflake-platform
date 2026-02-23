{{ config(alias='NICE_CONTACT_TAG') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "CONTACT_TAG")}}
)

SELECT * FROM stage_data