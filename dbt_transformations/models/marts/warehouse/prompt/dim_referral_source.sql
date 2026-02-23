{{config(materialized='table')}}
SELECT 
    REFERRAL_SOURCE_KEY,
    TABLE_RUN_TIMESTAMP,
    REFERRAL_SOURCE,
    REFERRAL_SOURCE_KEY AS ID
FROM {{ ref('dim_referral_source_condensed') }}