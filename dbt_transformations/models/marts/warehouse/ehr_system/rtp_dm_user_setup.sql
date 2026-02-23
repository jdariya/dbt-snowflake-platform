{{config(materialized='table')}}
SELECT 
    ID,
	USER_CODE,
	LOCATION_CODE,
	EMPLOYEE_GUID
FROM {{ref('rtp_dm_user_setup_condensed')}}
WHERE op IN ('i', 'u')