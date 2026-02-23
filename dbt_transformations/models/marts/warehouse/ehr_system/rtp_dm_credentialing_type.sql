{{config(materialized='table')}}
SELECT 
    CREATED_BY,
	FILTER,
	IS_HIDDEN,
	ID,
	CODE,
	NAME
FROM {{ref('rtp_dm_credentialing_type_condensed')}}
WHERE op IN ('i', 'u')