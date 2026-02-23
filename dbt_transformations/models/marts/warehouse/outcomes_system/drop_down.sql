{{ config(alias='OUTCOMES_SYSTEM_DROP_DOWN') }}

WITH transform_data AS (
    SELECT  
        ID,
        GROUPNAME,
        TXT,
        VALUE,
        SORT,
        DESCRIPTION,
        ACTIVE
    FROM
    {{ ref('drop_down_vw') }}
)

SELECT * FROM transform_data
