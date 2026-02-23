{{ config(alias='WD_JOURNAL_ENTRY_LINE_WORKTAG') }}

WITH stage_data AS (
    SELECT
        JOURNAL_ENTRY_ID,
        JOURNAL_ENTRY_LINE_INDEX,    
        WORKTAG_ID,
        _FIVETRAN_DELETED,
        _FIVETRAN_SYNCED
    FROM {{ ref('wd_journal_entry_line_worktag_vw') }}
)

SELECT
    JOURNAL_ENTRY_ID,
    JOURNAL_ENTRY_LINE_INDEX,
    WORKTAG_ID,
    _FIVETRAN_DELETED,
    _FIVETRAN_SYNCED
FROM stage_data
