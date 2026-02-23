{{ config(alias='WD_ADDRESS_SUBREGION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ADDRESS_SUBREGION')}}
)

SELECT * FROM stage_data
