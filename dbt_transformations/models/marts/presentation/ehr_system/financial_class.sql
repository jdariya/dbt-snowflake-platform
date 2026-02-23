{{ config(
    alias='FINANCIAL_CLASS',
    materialized='table'
)}}

SELECT
    name as financial_class,
    CASE
        WHEN id = 1 THEN 'Invoicing/Other/None'
        WHEN id = 2 THEN 'Self Pay'
        WHEN id = 3 THEN 'Commercial (Other)'
        WHEN id = 4 THEN 'Medicare'
        WHEN id = 5 THEN 'Medicaid'
        WHEN id = 6 THEN 'Work Comp'
        WHEN id = 12 THEN 'Invoicing/Other/None'
        WHEN id = 13 THEN 'Auto & Personal Liability'
        WHEN id = 17 THEN 'Medicare Advantage'
        WHEN id = 21 THEN 'UHC'
        WHEN id = 22 THEN 'Invoicing/Other/None'
        WHEN id = 24 THEN 'Aetna'
        WHEN id = 25 THEN 'Cigna'
        WHEN id = 26 THEN 'Invoicing/Other/None'
        WHEN id = 27 THEN 'VA/Tricare/Champus'
        WHEN id = 28 THEN 'Blue Cross Blue Shield'
        WHEN id = 29 THEN 'Medicaid Advantage'
        WHEN id = 30 THEN 'Attorney'
        WHEN id = 31 THEN 'Invoicing/Other/None'
        WHEN id = 32 THEN 'Invoicing/Other/None'
        WHEN id = 33 THEN 'EI State Program'
        WHEN id = 34 THEN 'Alternative Funding'
        WHEN id = 35 THEN 'ABA'
        WHEN id = 36 THEN 'VA/Tricare/Champus'
        WHEN id = 37 THEN 'School Contracts'
        WHEN id = 38 THEN 'School Contracts'
        WHEN id = 39 THEN 'Industrial Services'
    END AS financial_class_group
FROM {{ ref('rtp_dm_financial_class') }}