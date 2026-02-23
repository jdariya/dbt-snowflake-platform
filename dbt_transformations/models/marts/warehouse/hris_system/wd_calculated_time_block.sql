WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_calculated_time_block_vw') }}
)

SELECT 
    *
FROM
    stage_data
