{{ config(alias='SP_PHISHING_TRAINING') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('sp_phishing_training_vw') }}
)

SELECT 
    *
FROM
    stage_data