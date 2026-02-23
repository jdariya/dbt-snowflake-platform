{{config(materialized='table')}}
SELECT 
    ID,
	GUID,
	COMPANY_CODE,
	ACTION_USER_CODE,
	OLD_ASSIGNEE_USER_CODE,
	NEW_ASSIGNEE_USER_CODE,
	ACTION_DATETIME,
	IS_COMMENT_CHANGES,
	OLD_FLAGS,
	NEW_FLAGS
FROM {{ref('rtp_ft_follow_history_condensed')}}
WHERE op IN ('i', 'u')