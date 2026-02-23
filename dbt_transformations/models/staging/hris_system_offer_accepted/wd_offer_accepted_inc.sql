
{{
    config(
        materialized='incremental',
        unique_key= '_FIVETRAN_ID',
        alias='WD_OFFER_ACCEPTED_INC'
    )
}}

WITH max_date AS (
    SELECT MAX(_FIVETRAN_SYNCED) AS max_date
    {% if is_incremental() %}
    FROM {{ this }}
    {% else %}
    FROM {{ source('HRIS_SYSTEM_OFFER_ACCEPTED', 'OFFER_ACCEPTED') }}
    {% endif %}
),

new_data AS (
    SELECT *
    FROM {{ source('HRIS_SYSTEM_OFFER_ACCEPTED', 'OFFER_ACCEPTED') }}
    {% if is_incremental() %}
    WHERE _FIVETRAN_SYNCED > (SELECT max_date FROM max_date)
    {% endif %}
)


SELECT b.*
FROM new_data b
{% if is_incremental() %}
LEFT JOIN {{ this }} existing_records
ON b._FIVETRAN_ID = existing_records._FIVETRAN_ID
WHERE existing_records._FIVETRAN_ID IS NULL
{% endif %}

