{{config(materialized='table')}}
SELECT 
	CHARGE_GUID,
	BILLBAR_GUID,
	ID,
	COMPANY_CODE
FROM {{ref('rtp_lk_charge_billbar_condensed')}}
WHERE op IN ('i', 'u')