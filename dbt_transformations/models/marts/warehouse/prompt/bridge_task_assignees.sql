{{config(materialized='table')}}
SELECT 
    TASK_ASIGNEE_USER_KEY,
    TABLE_RUN_TIMESTAMP,
    TASK_ASIGNEE_USER_GROUP_KEY,
    TASK_ASIGNEE_USER_KEY AS ID
FROM {{ ref('bridge_task_assignees_condensed') }}