{{config(materialized='table')}}
SELECT 
    ACTION_TYPE,
	DATETIME,
	DETAILS_COMMENT_GUID,
	PARENT_GUID,
	USER_CODE,
	TYPE,
	ACTION_AFTER,
	ACTION_BEFORE,
	ID,
	GUID
FROM {{ref('rtp_ft_credentialing_tracking_condensed')}}
WHERE op IN ('i', 'u')