{{ config(alias='RC_MESSAGE_ATTACHMENT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'MESSAGE_ATTACHMENT')}}
)

SELECT * FROM stage_data
