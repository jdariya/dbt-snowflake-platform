{{ config(alias='WD_WORKTAG') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worktag_vw') }}
)

SELECT 
    *
FROM
    stage_data
