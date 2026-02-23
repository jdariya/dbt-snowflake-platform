{{ config(alias='SP_SOPHOS_TRAINING')}}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('sp_sophos_training_vw') }}
)

SELECT 
    *
FROM
    stage_data