{{ config(alias='COST_CENTER') }}
WITH Adaptive AS (
    SELECT
        PLANNING_SYSTEM_LEVEL_CODE,
        LEVEL_NAME
    FROM
        {{ref('planning_system_budget')}}
    GROUP BY
    PLANNING_SYSTEM_LEVEL_CODE,
    LEVEL_NAME
),

Appointment AS (
    SELECT
        LOCATION_CODE,
        MIN(DATETIME::DATE) AS org_start_date
    FROM
        {{ref('rtp_ft_appointment')}} AS apt
    WHERE apt.is_history_record = 'FALSE'
    AND apt.STATUS_CODE IN ('I','O')
    GROUP BY
    LOCATION_CODE
),

Final AS (SELECT
cus.CODE AS RT_LOCATION_ID,
cus.DESCRIPTION_2 as COST_CENTER_CODE,
setup.BILLING_NAME AS BILLING_NAME,
ad.LEVEL_NAME AS PAYROLL_NAME,
loc.TAX_ID AS LOCATION_TAX_ID,
loc.NPI AS LOCATION_NPI,
CASE
    WHEN TO_TIMESTAMP(ioo.GOLIVE_DATE) < CURRENT_DATE() AND TO_TIMESTAMP(loc.EFFECTIVE_TO_DATE) >= CURRENT_DATE()
         OR (TO_TIMESTAMP(ioo.GOLIVE_DATE) < CURRENT_DATE() AND loc.EFFECTIVE_TO_DATE IS NULL) THEN 1
    ELSE 0
END AS ACTIVE_FLAG,
apt.ORG_START_DATE,
ioo.GOLIVE_DATE AS ORG_OPEN_DATE,
loc.EFFECTIVE_TO_DATE AS ORG_END_DATE

FROM {{ref('rtp_dm_custom_table_value')}} AS cus
LEFT JOIN 
    {{ ref('rtp_dm_location') }} AS loc ON cus.CODE = loc.CODE
LEFT JOIN
    {{ ref('rtp_dm_location_setup') }} AS setup ON cus.CODE = setup.CODE 
LEFT JOIN 
    Adaptive AS ad ON cus.DESCRIPTION_2 = ad.PLANNING_SYSTEM_LEVEL_CODE
LEFT JOIN 
    {{ ref('rtp_dm_location_i00255') }} AS ioo ON cus.code = ioo.code
LEFT JOIN
    Appointment AS apt ON cus.CODE = apt.LOCATION_CODE
WHERE cus.CUSTOM_TABLE_CODE = 'GLLOC')

SELECT * FROM Final