{{ config(alias='MARKET_DEMOGRAPHICS', materialized='table') }}

WITH MARKET_DEMOGRAPHICS AS (
    SELECT 
        *
    FROM        
        {{ ref('market_demographics_vw') }}
)

SELECT * FROM MARKET_DEMOGRAPHICS
