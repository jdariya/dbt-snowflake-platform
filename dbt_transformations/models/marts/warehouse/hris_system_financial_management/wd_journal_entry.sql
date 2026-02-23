{{ config(alias='WD_JOURNAL_ENTRY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_journal_entry_vw') }}
)

SELECT 
    *
FROM
    stage_data
