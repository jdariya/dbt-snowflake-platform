{{config(materialized='table')}}
SELECT 
    CHARGE_DESCRIPTION,
	ACTIVITY,
	COMMENT,
	MINUTES,
	CHARGE_CODE,
	CPT_CODE,
	ID,
	ROW_NUMBER,
	GUID,
	STATUS,
	PROVIDER,
FROM {{ref('rtp_ft_servicebased_activity_condensed')}}
WHERE op IN ('i', 'u')