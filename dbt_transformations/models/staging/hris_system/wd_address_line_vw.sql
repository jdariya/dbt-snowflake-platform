{{ config(alias='WD_ADDRESS_LINE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ADDRESS_LINE')}}
)

SELECT * FROM stage_data
