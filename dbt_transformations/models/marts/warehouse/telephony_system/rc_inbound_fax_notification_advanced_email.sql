{{ config(alias='RC_INBOUND_FAX_NOTIFICATION_ADVANCED_EMAIL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_inbound_fax_notification_advanced_email_vw') }}
)

SELECT 
    *
FROM
    stage_data
