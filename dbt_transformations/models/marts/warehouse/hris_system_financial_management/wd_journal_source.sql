{{ config(alias='WD_JOURNAL_SOURCE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_journal_source_vw') }}
)

SELECT 
    *
FROM
    stage_data
