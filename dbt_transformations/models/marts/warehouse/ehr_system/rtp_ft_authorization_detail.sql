{{config(materialized='table')}}
SELECT 
	ROW_NUMBER,
	CPT_GROUP_CODE,
	REMAINING,
	CHARGE_DESCRIPTION,
	CPT_RANGE_START_CODE,
	CPT_RANGE_END_CODE,
	ID,
	GUID,
	USED,
	IS_EXEMPT,
	DIAGNOSIS_CODE,
	TYPE,
	VALUE
FROM {{ref('rtp_ft_authorization_detail_condensed')}}
WHERE op IN ('i', 'u')