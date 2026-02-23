{{ config(alias='tests_t1148') }}
WITH transform_data AS (
    SELECT 
        id,
        CASE WHEN pn IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE pn END AS pn,
        emr_date,
        CASE WHEN graph IN ('\n', '\N', '\\N', 'NULL', 'null') THEN NULL ELSE graph END AS graph,
        CASE WHEN scaled_1 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE scaled_1 END AS scaled_1,
        CASE WHEN scaled_2 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE scaled_2 END AS scaled_2,
        CASE WHEN scaled_3 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE scaled_3 END AS scaled_3,
        CASE WHEN scaled_4 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE scaled_4 END AS scaled_4,
        CASE WHEN template IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE template END AS template,
        timestamp,
        CASE WHEN myvariabledata IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE myvariabledata END AS myvariabledata,
        CASE WHEN ap_1 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE ap_1 END AS ap_1,
        CASE WHEN ap_2 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE ap_2 END AS ap_2,
        CASE WHEN ap_3 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE ap_3 END AS ap_3,
        CASE WHEN ap_4 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE ap_4 END AS ap_4,
        CASE WHEN assessment_status IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE assessment_status END AS assessment_status,
        CASE WHEN fit_1 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE fit_1 END AS fit_1,
        CASE WHEN fit_2 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE fit_2 END AS fit_2,
        CASE WHEN fit_3 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE fit_3 END AS fit_3,
        CASE WHEN fit_4 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE fit_4 END AS fit_4,
        CASE WHEN items_1 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE items_1 END AS items_1,
        CASE WHEN items_2 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE items_2 END AS items_2,
        CASE WHEN items_3 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE items_3 END AS items_3,
        CASE WHEN items_4 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE items_4 END AS items_4,
        CASE WHEN se_1 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE se_1 END AS se_1,
        CASE WHEN se_2 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE se_2 END AS se_2,
        CASE WHEN se_3 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE se_3 END AS se_3,
        CASE WHEN se_4 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE se_4 END AS se_4,
        CASE WHEN ts_1 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE ts_1 END AS ts_1,
        CASE WHEN ts_2 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE ts_2 END AS ts_2,
        CASE WHEN ts_3 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE ts_3 END AS ts_3,
        CASE WHEN ts_4 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE ts_4 END AS ts_4,
        CASE WHEN type_1 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE type_1 END AS type_1,
        CASE WHEN type_2 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE type_2 END AS type_2,
        CASE WHEN type_3 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE type_3 END AS type_3,
        CASE WHEN type_4 IN ('\n', '\N', '\\N', 'NULL') THEN NULL ELSE type_4 END AS type_4
    FROM
       {{ ref('tests_t1148_vw') }}
)
SELECT 
    *
FROM
    transform_data