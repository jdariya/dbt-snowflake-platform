{{ config(alias='visit_insurance') }}

WITH primary_insurance_data AS (
    SELECT
        patient_ins.patient_code,
        patient_ins.case_number,
        patient_ins.insurance_code,
        patient_ins.effective_from_date,
        patient_ins.effective_to_date,
        patient_ins.bill_code,
        patient_ins.guid AS primary_insurance_guid,
        visit.guid,
        ROW_NUMBER() OVER (
            PARTITION BY patient_ins.patient_code, visit.guid
            ORDER BY
                CASE
                    WHEN patient_ins.case_number = visit.case_number THEN 1
                    WHEN (patient_ins.case_number LIKE CONCAT(LEFT(visit.case_number, 2), '%')
                        AND patient_ins.case_number = CONCAT(LEFT(visit.case_number, 2), '000')) THEN 2
                    ELSE 3
                END,
                patient_ins.case_number DESC,
                patient_ins.bill_code,
                patient_ins.effective_from_date ASC
        ) AS rn
    FROM {{ ref('rtp_ft_patient_insurance') }} patient_ins
    JOIN {{ ref('rtp_ft_visit') }} visit
        ON patient_ins.patient_code = visit.patient_code
    WHERE patient_ins.bill_code <> 'P' 
      AND patient_ins.effective_from_date <= visit.service_date
      AND (patient_ins.effective_to_date >= visit.service_date OR patient_ins.effective_to_date IS NULL)
      AND COALESCE(patient_ins.case_number, '') =
          CASE
              WHEN visit.case_number = patient_ins.case_number THEN visit.case_number
              ELSE
                  CASE
                      WHEN (patient_ins.case_number LIKE CONCAT(LEFT(visit.case_number, 2), '%')
                      AND patient_ins.case_number = CONCAT(LEFT(visit.case_number, 2), '000'))
                      THEN CONCAT(LEFT(visit.case_number, 2), '000')
                      ELSE ''
                  END
          END
), 

priIns AS (
    SELECT
        vis.patient_code,
        vis.case_number AS visitCaseCode,
        vis.guid AS visit_guid ,
        vis.service_date ::date AS dos,
        primary_insurance_data.bill_code AS primary_bc,
        primary_insurance_data.insurance_code AS primary_insurance_code,
        primary_insurance_data.effective_from_date AS start_date,
        primary_insurance_data.effective_to_date AS end_date,
        primary_insurance_data.bill_code,
        primary_insurance_data.primary_insurance_guid,
        vis.is_no_visit,
        ins.financial_class_code,
        ROW_NUMBER() OVER(PARTITION BY vis.guid ORDER BY patient_ins.case_number DESC, patient_ins.bill_code ASC, patient_ins.effective_from_date ASC) AS PriInsNum
    FROM {{ ref('rtp_ft_visit') }} vis
    JOIN {{ ref('rtp_lk_visit_payor') }} payor
    ON vis.guid = payor.visit_guid
    JOIN {{ ref('rtp_ft_patient_insurance') }} patient_ins
    ON payor.primary_insurance_guid = patient_ins.guid
    JOIN {{ ref('rtp_dm_insurance') }} ins
    ON patient_ins.insurance_code = ins.code
    LEFT JOIN primary_insurance_data
        ON vis.patient_code = primary_insurance_data.patient_code 
        AND vis.guid = primary_insurance_data.guid
        AND primary_insurance_data.rn = 1
    --WHERE -- removing entire where clause per CEB in bug #2908; erroneously filtering out records + preventing SP from having CURRENT_PRIMARY_INSURANCE_CODE populate ATC 2025-06-06
    --vis.is_amended = FALSE  --and payor.visit_guid ='GIO8XPHFGR3' is_amended filter removed to avoid faning out some valid insurrance records for this model 05/15/2025
    --vis.is_no_visit = FALSE
    --ins.financial_class_code <> 'SP'
    ),

secondary_insruance_data AS (
    SELECT
        pi.patient_code,
        pi.insurance_code,
        pi.case_number,
        pi.guid AS secondary_pat_ins_guid,
        pi.bill_code,
        pi.effective_from_date,
        visit.guid AS visit_guid,
        ROW_NUMBER() OVER (
            PARTITION BY pi.patient_code, visit.guid
            ORDER BY
                CASE
                    WHEN visit.case_number = pi.case_number THEN 1
                    WHEN (pi.case_number LIKE CONCAT(LEFT(visit.case_number, 2), '%')
                          AND pi.case_number = CONCAT(LEFT(visit.case_number, 2), '000')) THEN 2
                    ELSE 3
                END,
                pi.bill_code ASC,
                pi.case_number DESC,
                pi.id,
                pi.effective_from_date ASC
        ) AS rn
    FROM
        {{ ref('rtp_ft_patient_insurance') }} pi
    JOIN
        {{ ref('rtp_ft_visit') }} visit ON pi.patient_code = visit.patient_code
    WHERE
        pi.bill_code NOT IN ('A', 'P')
        AND pi.effective_from_date <= visit.service_date
        AND (pi.effective_to_date >= visit.service_date OR pi.effective_to_date IS NULL)
        AND COALESCE(pi.case_number, '') =
            CASE
                WHEN visit.case_number = pi.case_number THEN visit.case_number
                ELSE
                    CASE
                        WHEN (pi.case_number LIKE CONCAT(LEFT(visit.case_number, 2), '%')
                              AND pi.case_number = CONCAT(LEFT(visit.case_number, 2), '000'))
                        THEN CONCAT(LEFT(visit.case_number, 2), '000')
                        ELSE ''
                    END
            END
),

secIns AS (
    SELECT
        visit.patient_code,
        visit.case_number AS VISIT_CASE_CODE,
        visit.guid AS visit_guid,
        visit.service_date AS service_datetime,
        si.insurance_code AS secondary_insurance_code,
        si.secondary_pat_ins_guid,
        si.bill_code,
        ROW_NUMBER() OVER(PARTITION BY visit.guid ORDER BY visit.case_number  DESC, patient_ins.bill_code ASC, patient_ins.effective_from_date ASC) AS sec_ins_num,
        FROM 
            {{ ref('rtp_ft_visit') }} visit
        JOIN 
            {{ ref('rtp_lk_visit_payor') }} payor ON visit.guid = payor.visit_guid
        JOIN 
            {{ ref('rtp_ft_patient_insurance') }} patient_ins ON payor.primary_insurance_guid = patient_ins.guid
        JOIN 
            {{ ref('rtp_dm_insurance') }} ins ON patient_ins.insurance_code = ins.code
        LEFT JOIN secondary_insruance_data si
            ON visit.patient_code = si.patient_code
            AND visit.guid = si.visit_guid
            AND si.rn = 1
        WHERE 
        --visit.is_amended = False is_amended filter removed to avoid faning out some valid insurrance records for this model 05/15/2025
            --visit.is_no_visit = False -- removing per CEB in bug #2908; erroneously filtering out records 2025-06-04
        ins.financial_class_code != 'SP'
),

visit_insurance AS (
    SELECT
        pri.patient_code, 
        pri.dos AS service_datetime, 
        pri.visit_guid AS visit_guid, 
        pri.visitCaseCode AS visit_case_code, 
        pri.primary_bc AS primary_bill_code, 
        pri.primary_insurance_code AS primary_insurance_code, 
        dmInsurPri.name AS primary_insurance_name,
        pri.primary_insurance_guid AS primary_pat_ins_guid,
        pri.start_date,
        pri.end_date,
        priInsr.case_number AS primary_insurance_case_code,
        dmInsurPri.financial_class_code AS primary_financial_class,
        ROW_NUMBER() OVER(PARTITION BY pri.visit_guid ORDER BY pri.bill_code,
        (CASE WHEN sec.visit_case_code = priInsr.case_number THEN 1   
                    WHEN CONCAT(LEFT(sec.visit_case_code,2),'000') = priInsr.case_number THEN 2   
                    WHEN priInsr.case_number IS NULL THEN 3
                    ELSE 99 END), IFNULL(priInsr.effective_from_date,'1980-01-01')) AS pri_order,  
        CASE 
            WHEN sec.secondary_insurance_code = '00002' THEN NULL 
            ELSE dmInsurSec.name 
        END AS secondary_insurance_name,
        CASE 
            WHEN sec.secondary_insurance_code = '00002' THEN NULL 
            ELSE dmInsurSec.financial_class_code 
        END AS secondary_financial_class,
        sec.sec_ins_num,
        sec.bill_code AS secondary_bill_code,
        sec.secondary_insurance_code
    FROM  
        priIns pri
    LEFT JOIN 
        secIns sec ON pri.patient_code = sec.patient_code and pri.visit_guid = sec.visit_guid
    LEFT JOIN 
        {{ ref('rtp_ft_patient_insurance') }} AS priInsr ON priInsr.patient_code = pri.patient_code  
            AND pri.dos BETWEEN COALESCE(priInsr.effective_from_date,'1980-01-01') AND COALESCE(priInsr.effective_to_date, GETDATE())    
    LEFT JOIN 
        {{ ref('rtp_dm_insurance') }} AS dmInsur ON priInsr.insurance_code = dmInsur.code
    LEFT JOIN 
        {{ ref('rtp_dm_insurance') }} AS dmInsurPri ON pri.primary_insurance_code = dmInsurPri.code
    LEFT JOIN 
        {{ ref('rtp_dm_insurance') }} AS dmInsurSec ON sec.secondary_insurance_code = dmInsurSec.code
)
SELECT
    *
FROM
    visit_insurance
WHERE pri_order = 1