{{ config(alias='AGENCY_TRAVELERS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ ref('upcoming_active_agency_travelers_vw') }}
    QUALIFY
        ROW_NUMBER() OVER (
            PARTITION BY CONTRACT_START_DATE, CONTINGENT_WORKER_ID 
            ORDER BY _FIVETRAN_SYNCED DESC) = 1
)

SELECT * FROM stage_data
