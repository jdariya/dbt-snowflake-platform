{{ config(alias='SALESFORCE_CONTACT') }}
 
WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('SALESFORCE', 'CONTACT')}}
)
 
SELECT * FROM stage_data