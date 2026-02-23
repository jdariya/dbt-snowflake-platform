{{config(materialized='table')}}
SELECT 
    TABLE_RUN_TIMESTAMP,
    OTHER_CONTACT_GROUP_KEY,
    OTHER_CONTACT_KEY,
    OTHER_CONTACT_KEY AS ID
FROM {{ ref('bridge_other_contact_condensed') }}