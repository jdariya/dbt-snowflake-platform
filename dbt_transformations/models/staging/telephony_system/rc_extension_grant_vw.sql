{{ config(alias='RC_EXTENSION_GRANT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'EXTENSION_GRANT')}}
)

SELECT * FROM stage_data
