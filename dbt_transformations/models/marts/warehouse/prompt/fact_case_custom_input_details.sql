{{config(materialized='table')}}
SELECT 
    TABLE_RUN_TIMESTAMP,
	CUSTOM_CASE_INPUT_GROUP_KEY,
	CASE_REASONS,
	CUSTOM_CASE_INPUT_DETAIL_KEY,
	CLINIC_TYPE,
    CUSTOM_CASE_INPUT_DETAIL_KEY AS ID
FROM {{ ref('fact_case_custom_input_details_condensed') }}
