{{ config(alias='GA_CAMPAIGN_HISTORY') }}

SELECT 

CASE 
        WHEN MAX(MONTH(date)) = 1 THEN 'January'
        WHEN MAX(MONTH(date)) = 2 THEN 'February'
        WHEN MAX(MONTH(date)) = 3 THEN 'March'
        WHEN MAX(MONTH(date)) = 4 THEN 'April'
        WHEN MAX(MONTH(date)) = 5 THEN 'May'
        WHEN MAX(MONTH(date)) = 6 THEN 'June'
        WHEN MAX(MONTH(date)) = 7 THEN 'July'
        WHEN MAX(MONTH(date)) = 8 THEN 'August'
        WHEN MAX(MONTH(date)) = 9 THEN 'September'
        WHEN MAX(MONTH(date)) = 10 THEN 'October'
        WHEN MAX(MONTH(date)) = 11 THEN 'November'
        WHEN MAX(MONTH(date)) = 12 THEN 'December'
        ELSE 'Invalid Month'
    END AS month_of_year,
MIN(stat.date) as date,
his.NAME,
-- CASE WHEN his.CODE is 4 digits then code otherwise null as DEPARTMENT_CODE,
his.DEPARTMENT_CODE,
icw.rt_loc_id as LOCATION_CODE,
SUM(stat.clicks) as clicks,
SUM(stat.IMPRESSIONS) as IMPRESSIONS,
SUM(stat.COST_MICROS) as cost
FROM {{ref('ga_campaign_history_vw')}} his
LEFT JOIN {{ref('ga_campaign_stats_vw')}} stat
ON his.BASE_CAMPAIGN_ID = stat.CAMPAIGN_ID
INNER JOIN {{ref('org_location_crosswalk')}} icw
ON his.DEPARTMENT_CODE = icw.COST_CENTER
GROUP BY his.NAME, his.DEPARTMENT_CODE, icw.rt_loc_id, month(stat.date)
