{{config(materialized='table')}}

WITH insertAndUpdatedRecords AS (
SELECT 
    ID,
    CODE,
    STATEMENT_NAME,
    BILLING_NAME,
    BILLING_ADDRESS,
    BILLING_CITY,
    BILLING_STATE_CODE,
    BILLING_ZIP,
    BILLING_PHONE, 
    OP
FROM {{ref('rtp_dm_location_setup_condensed')}}
WHERE op IN ('i', 'u')
),

checkDuplicates AS (
SELECT 
    ID,
    CODE,
    STATEMENT_NAME,
    BILLING_NAME,
    BILLING_ADDRESS,
    BILLING_CITY,
    BILLING_STATE_CODE,
    BILLING_ZIP,
    BILLING_PHONE,
    ROW_NUMBER() OVER (
            PARTITION BY CODE, STATEMENT_NAME, BILLING_NAME, OP
            ORDER BY ID
        ) AS rn
FROM insertAndUpdatedRecords
)

SELECT  
    ID,
    CODE,
    STATEMENT_NAME,
    BILLING_NAME,
    BILLING_ADDRESS,
    BILLING_CITY,
    BILLING_STATE_CODE,
    BILLING_ZIP,
    BILLING_PHONE,
FROM checkDuplicates
WHERE rn = 1

