{{ config(alias='WD_PERSON_DISABILITY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSON_DISABILITY')}}
)

SELECT * FROM stage_data
