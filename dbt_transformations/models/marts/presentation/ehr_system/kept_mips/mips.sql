WITH 
dischargeDate AS(
    SELECT 
        vis.patient_code, 
        vis.case_number, 
        MAX(vis.service_datetime::date) AS DISCHARGE_DATE
    FROM  {{ ref('rtp_ft_visit') }} AS vis
    WHERE UPPER(vis.note_type) LIKE '%DISCHARGE%' AND vis.parent_guid IS NULL
    GROUP BY vis.patient_code, vis.case_number
), 
rtp_ft_appointment AS (
    SELECT
        PATIENT_CODE,
        CASE_NUMBER,
        MAX(CASE WHEN is_history_record = false AND status_code IN ('O', 'I') THEN datetime::date END) AS LATEST_VISIT_DATE,
        SUM(CASE WHEN is_history_record = false AND status_code IN ('I', 'O') THEN 1 ELSE 0 END) AS TOTAL_REAL_VISITS,
        SUM(CASE WHEN is_history_record = false THEN 1 ELSE 0 END) AS TOTAL_SCHEDULED_VISITS,
        MIN(CASE WHEN is_history_record = false AND status_code IS NULL THEN datetime::date END) AS NEXT_VISIT_DATE
    FROM
       {{ ref('rtp_ft_appointment') }}
    WHERE TYPE_CODE <> 'HOLD'
    GROUP BY PATIENT_CODE, CASE_NUMBER
),
main as (
    SELECT
        cas.PATIENT_CODE,
        cas.NUMBER,
        cas.CARE_START_DATE,
        cas.CARE_END_DATE,
        cas.TYPE_CODE,
        T.name AS CASE_TYPE_DESCRIPTION,
        cas.DISCHARGE_REASON_CODE,
        R.NAME AS CASE_REASON_DESCRIPTION,
        IFNULL(vis.BILLING_PROVIDER_CODE,vis.TREATING_PROVIDER_CODE) AS BillingProvByNote,
        APP.LATEST_VISIT_DATE,
        DIS.DISCHARGE_DATE,
        vis.SERVICE_DATETIME AS InitialEvalDOS,
        vis.LOCATION_CODE AS LocationCode,
        REPLACE(loc.LOCATION_TAX_ID,'-','') AS LocTaxID,
        eps.EPISODEID,
        eps.LATESTSTATUSSCORE,
        eps.EARLIESTSTARTDATETIME,
        eps.LATESTENDDATETIME,
        ROW_NUMBER() OVER(PARTITION BY cas.GUID
        ORDER BY eps.EARLIESTSTARTDATETIME ASC) AS EpisodeIter,
        ROW_NUMBER() OVER(PARTITION BY cas.GUID
        ORDER BY vis.SERVICE_DATETIME ASC,
        IFNULL(vis.SIGN_DATETIME ,CAST(GETDATE() AS DATE)) DESC) AS EvalAmendIter
    FROM {{ ref('rtp_ft_case') }}  AS cas
    JOIN {{ ref('rtp_ft_visit') }} AS vis
    ON vis.patient_code = cas.patient_code
        AND vis.CASE_NUMBER = cas.NUMBER
        AND vis.NOTE_TYPE = 'Initial Evaluation'
    JOIN {{ ref('org_location_report_export') }} As loc
    ON loc.LOCATION_CODE =
    vis.LOCATION_CODE AND
        REPLACE(REPLACE(loc.LOCATION_TAX_ID,'-',''),' ','') IN
        ('010686228','030506747','232667866','260034631','263994982','384048882',
        '454796211', '461928446','611871902','800071212','843375508','223647673')
    LEFT JOIN {{ ref('org_outcomes_system_episodes') }} As eps
    ON eps.CASEINDEX = cas.GUID
    AND eps.EARLIESTSTARTDATETIME >= vis.SERVICE_DATETIME AND YEAR(eps.EARLIESTSTARTDATETIME) = YEAR(CURRENT_DATE())-1
    LEFT JOIN dischargeDate DIS ON DIS.PATIENT_CODE = CAS.PATIENT_CODE AND DIS.CASE_NUMBER = CAS.NUMBER
    LEFT JOIN {{ ref('rtp_dm_case_type') }} T ON CAS.TYPE_CODE = T.CODE AND CAS.DISCIPLINE_CODE = T.DISCIPLINE_CODE
    LEFT JOIN {{ ref('rtp_dm_case_reason') }} R ON CAS.REASON_CODE = R.CODE AND CAS.TYPE_CODE = R.TYPE_CODE
    LEFT JOIN rtp_ft_appointment APP ON CAS.PATIENT_CODE = APP.PATIENT_CODE AND CAS.NUMBER=APP.CASE_NUMBER
    WHERE YEAR(vis.SERVICE_DATETIME) = YEAR(CURRENT_DATE())-1 AND
    (YEAR(DIS.DISCHARGE_DATE) = YEAR(CURRENT_DATE())-1 OR YEAR(cas.CARE_END_DATE) = YEAR(CURRENT_DATE())-1) 
)
SELECT
    main.PATIENT_CODE,
    main.NUMBER,
    main.CARE_START_DATE,
    main.CARE_END_DATE,
    main.TYPE_CODE,
    main.CASE_TYPE_DESCRIPTION,
    main.DISCHARGE_REASON_CODE,
    main.CASE_REASON_DESCRIPTION,
    main.BillingProvByNote,
    main.LATEST_VISIT_DATE,
    main.DISCHARGE_DATE,
    CAST(main.InitialEvalDOS as Date) InitialEvalDOS,
    main.LocationCode,
    main.LocTaxID,
    main.EPISODEID,
    main.LATESTSTATUSSCORE,
    main.EARLIESTSTARTDATETIME,
    main.LATESTENDDATETIME
FROM main
WHERE main.EpisodeIter = 1 AND main.EvalAmendIter = 1