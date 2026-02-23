SELECT *
FROM (
SELECT SPLIT_PART(wdoa.job_requisition,' ',1) AS JobReqNum,
    jr.recruiting_start_date AS StartDt,
    wdoa.date_background_initiated as AcceptDt,
    DATEDIFF(DAY,MIN(jr.recruiting_start_date),MIN(wdoa.date_background_initiated)) AS TimeToFill,
    DATEDIFF(DAY,LEAST_IGNORE_NULLS(MIN(jr.recruiting_start_date),MIN(wdoa.date_background_initiated),MIN(wdoa._fivetran_synced::date)),
        IFNULL(MAX(wdoa.start_date_from_hire_event_if_applicable_),MAX(wdoa.proposed_start_date_from_offer)))
    - DATEDIFF(WEEK,LEAST_IGNORE_NULLS(MIN(jr.recruiting_start_date),MIN(wdoa.date_background_initiated),MIN(wdoa._fivetran_synced::date)),
        IFNULL(MAX(wdoa.start_date_from_hire_event_if_applicable_),MAX(wdoa.proposed_start_date_from_offer))) * 2
    - (CASE DAYOFWEEK(LEAST_IGNORE_NULLS(MIN(jr.recruiting_start_date),MIN(wdoa.date_background_initiated),MIN(wdoa._fivetran_synced::date))) WHEN 0 THEN 1 ELSE 0 END) 
    + (CASE DAYOFWEEK(IFNULL(MAX(wdoa.start_date_from_hire_event_if_applicable_),MAX(wdoa.proposed_start_date_from_offer))) WHEN 6 THEN 1 ELSE 0 END) AS TimeToFillBD,
    MAX(SPLIT_PART(ilc.cost_center,' ',1)) AS PrimaryLocationCode,
    MAX(ilc.territory) AS Territory,
    MAX(ilc.region) AS Region,
    MAX(ilc.rt_loc_id) AS RaintreeLocCode,
    MAX(ilc.org_report_name) AS ClinicName,
    MAX(wdoa.job_profile) AS JobProfile,
FROM {{ ref('wd_offer_accepted') }} AS wdoa
JOIN {{ ref('wd_job_requisition') }} AS jr ON jr.job_requisition_code = SPLIT_PART(wdoa.job_requisition,' ',1)
LEFT JOIN {{ ref('org_location_crosswalk') }} AS ilc ON ilc.cost_center = SPLIT_PART(wdoa.primary_location,' ',1)
WHERE wdoa._fivetran_deleted = FALSE
GROUP BY SPLIT_PART(wdoa.job_requisition,' ',1), wdoa.date_background_initiated, jr.recruiting_start_date
) As main
ORDER BY main.jobreqnum, main.startdt