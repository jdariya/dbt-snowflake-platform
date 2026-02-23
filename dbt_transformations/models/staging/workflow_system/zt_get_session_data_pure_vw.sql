{{ config(alias='ZT_GET_SESSION_DATA_PURE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('WORKFLOW_SYSTEM', 'GET_SESSION_DATA_PURE')}}
)

SELECT * FROM stage_data