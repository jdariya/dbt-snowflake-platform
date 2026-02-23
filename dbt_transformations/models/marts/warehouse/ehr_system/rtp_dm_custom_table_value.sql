{{config(
	materialized='table',
	post_hook=[
        "ALTER TABLE {{ this }} SET CHANGE_TRACKING = TRUE"
    ]
)}}

SELECT 
    CODE,
	ID,
	CUSTOM_TABLE_CODE,
	EFFECTIVE_TO_DATE,
	MODIFY_USER_CODE,
	MODIFY_DATETIME,
	DESCRIPTION_3,
	DESCRIPTION_4,
	FILTER,
	EFFECTIVE_FROM_DATE,
	DESCRIPTION_1,
	DESCRIPTION_2
FROM {{ref('rtp_dm_custom_table_value_condensed')}}
WHERE op IN ('i', 'u')