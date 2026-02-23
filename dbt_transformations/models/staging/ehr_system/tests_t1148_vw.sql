{{ config(alias='tests_t1148') }}
WITH stage_data AS (
    SELECT 
        CAST("_id" AS INTEGER) AS id,
        CAST("_pn" AS VARCHAR) AS pn,
        TRY_TO_DATE("emrdate", 'YYYY-MM-DD') AS emr_date,
        CAST("graph" AS VARCHAR) AS graph,
        CAST("scaled1" AS VARCHAR) AS scaled_1,
        CAST("scaled2" AS VARCHAR) AS scaled_2,
        CAST("scaled3" AS VARCHAR) AS scaled_3,
        CAST("scaled4" AS VARCHAR) AS scaled_4,
        CAST("template" AS VARCHAR) AS template,
        -- CAST(CASE WHEN "_timestamp_" IN ('0000-00-00 00:00:00', '') THEN NULL ELSE "_timestamp_" END AS TIMESTAMP) AS timestamp,
        TRY_TO_TIMESTAMP("_timestamp_", 'YYYY-MM-DD HH:MM:SS') AS timestamp,
        CAST("_myvariabledata" AS VARCHAR) AS myvariabledata,
        CAST("ap1" AS VARCHAR) AS ap_1,
        CAST("ap2" AS VARCHAR) AS ap_2,
        CAST("ap3" AS VARCHAR) AS ap_3,
        CAST("ap4" AS VARCHAR) AS ap_4,
        CAST("assessmentstatus" AS VARCHAR) AS assessment_status,
        CAST("fit1" AS VARCHAR) AS fit_1,
        CAST("fit2" AS VARCHAR) AS fit_2,
        CAST("fit3" AS VARCHAR) AS fit_3,
        CAST("fit4" AS VARCHAR) AS fit_4,
        CAST("items1" AS VARCHAR) AS items_1,
        CAST("items2" AS VARCHAR) AS items_2,
        CAST("items3" AS VARCHAR) AS items_3,
        CAST("items4" AS VARCHAR) AS items_4,
        CAST("se1" AS VARCHAR) AS se_1,
        CAST("se2" AS VARCHAR) AS se_2,
        CAST("se3" AS VARCHAR) AS se_3,
        CAST("se4" AS VARCHAR) AS se_4,
        CAST("ts1" AS VARCHAR) AS ts_1,
        CAST("ts2" AS VARCHAR) AS ts_2,
        CAST("ts3" AS VARCHAR) AS ts_3,
        CAST("ts4" AS VARCHAR) AS ts_4,
        CAST("type1" AS VARCHAR) AS type_1,
        CAST("type2" AS VARCHAR) AS type_2,
        CAST("type3" AS VARCHAR) AS type_3,
        CAST("type4" AS VARCHAR) AS type_4
        FROM {{source('EHR_SYSTEM', "TESTS_T1148")}}
)

SELECT * FROM stage_data