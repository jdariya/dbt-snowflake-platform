{{ config(alias='SALESFORCE_ACCOUNT') }}
 
WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('SALESFORCE', 'ACCOUNT')}}
)
 
SELECT * FROM stage_data