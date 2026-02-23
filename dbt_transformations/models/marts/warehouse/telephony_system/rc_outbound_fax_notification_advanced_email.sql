{{ config(alias='RC_OUTBOUND_FAX_NOTIFICATION_ADVANCED_EMAIL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_outbound_fax_notification_advanced_email_vw') }}
)

SELECT 
    *
FROM
    stage_data
