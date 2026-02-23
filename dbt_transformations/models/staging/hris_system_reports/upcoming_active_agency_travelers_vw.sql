{{ config(alias='UPCOMING_ACTIVE_AGENCY_TRAVELERS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ source('HRIS_SYSTEM_REPORTS', 'UPCOMING_ACTIVE_AGENCY_TRAVELERS') }}
)

SELECT * FROM stage_data
