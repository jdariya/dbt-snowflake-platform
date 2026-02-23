{{ config(alias='PRODUCTIVITY_TARGETS') }}

WITH stage_data AS (
    SELECT 
    PRODUCTIVITY_TARGETS_FILE,
    "ACCOUNT NAME" as  Account_Name,
    "ACCOUNT CODE" as Account_Code,
    "LEVEL NAME" as Level_Code,
    CAST(SUBSTRING(_Date, 1, 2) AS INTEGER) AS Month,
    CAST(RIGHT(_Date, 4) AS INTEGER) AS Year,
    PRODUCTIVITY_TARGET_VALUE
    FROM
    {{source('PLANNING_SYSTEM', "PRODUCTIVITY_TARGETS")}}
)

SELECT * FROM stage_data