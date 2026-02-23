{{ config(alias='RC_MESSAGE_TO') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'MESSAGE_TO')}}
)

SELECT * FROM stage_data
