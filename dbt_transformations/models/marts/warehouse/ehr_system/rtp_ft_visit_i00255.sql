{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    SKIPPED_PROCEDURE_REASON_CODE,
    EXEMPT_FROM_PEDI_CAT_REASON,
    IS_EXEMPT_FROM_PEDI_CAT,
    AGENT_ROLLFORWARD_DATETIME
FROM {{ref('rtp_ft_visit_i00255_condensed')}}
WHERE op IN ('i', 'u')