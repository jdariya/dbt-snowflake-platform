{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    NICKNAME,
    WALLET_ID,
    IS_DEFAULT,
    MERCHANT,
    MERCHANT_ID,
    PATIENT_CODE
FROM {{ref('rtp_ft_patient_credit_card_condensed')}}
WHERE op IN ('i', 'u')