{{config(materialized='table')}}
SELECT 
    TABLE_RUN_TIMESTAMP,
    TASK_FOLLOWER_USER_KEY,
    TASK_FOLLOWER_USER_GROUP_KEY,
    TASK_FOLLOWER_USER_KEY AS ID
FROM {{ ref('bridge_task_followers_condensed') }}