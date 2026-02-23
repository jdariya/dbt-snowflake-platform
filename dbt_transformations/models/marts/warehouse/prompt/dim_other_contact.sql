{{config(materialized='table')}}
SELECT
    FULL_NAME,
    TABLE_RUN_TIMESTAMP,
    COMPANY_NAME,
    LAST_NAME,
    OTHER_CONTACT_KEY,
    FIRST_NAME,
    JOB_TITLE,
    OTHER_CONTACT_ID,
    OTHER_CONTACT_KEY AS ID
FROM {{ ref('dim_other_contact_condensed') }}