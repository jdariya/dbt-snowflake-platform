{{config(materialized='table')}}
SELECT 
    EVENT_ID,
	EVENT_TYPE,
	TABLE_RUN_TIMESTAMP,
	CREATED_BY_USER_KEY,
	VISIT_ID,
	EVENT_TIMESTAMP,
	PATIENT_KEY,
	CONTENT,
	PATIENT_FULL_NAME,
	CASE_ID,
	EVENT_ID AS ID
FROM {{ ref('fact_notes_comments_condensed') }}
