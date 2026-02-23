{{config(materialized='table')}}

SELECT 
    ID,
    GUID,
    COMPANY_CODE,
    DIAGNOSIS_6_CODE,
    DIAGNOSIS_9_CODE,
    DIAGNOSIS_7_CODE,
    DIAGNOSIS_2_CODE,
    DIAGNOSIS_4_CODE,
    DIAGNOSIS_8_CODE,
    DIAGNOSIS_1_CODE,
    DIAGNOSIS_5_CODE,
    DIAGNOSIS_3_CODE,
    DIAGNOSIS_10_CODE,
    DIAGNOSIS_12_CODE,
    DIAGNOSIS_11_CODE
FROM {{ref('rtp_ft_ledger_charge_diagnosis_condensed')}}
WHERE op IN ('i', 'u')