{{ config(
    alias='SCHEDULED_AND_BILLABLE_HOURS_PER_PROVIDER',
    materialized='view'
)}}

SELECT
    Ledger.service_date AS "Service Date",
    Scheduler.location_code AS "Location Code", 
    RTP_DM_PROVIDER.name AS "Provider Name",
    RTP_DM_USER_SETUP.employee_guid AS "ProviderEmployeeID",
    MAX(CASE
        WHEN RTP_DM_PROVIDER.category_code IN ('BCBA', 'BCABA', 'BCBAD', 'QBHP') THEN 'BCBA'
        WHEN RTP_DM_PROVIDER.category_code IN ('BT', 'RBT') THEN 'Technician'
        WHEN Ledger.treating_provider_code LIKE '1%' THEN 'PT'
        WHEN Ledger.treating_provider_code LIKE '2%' THEN 'PTA'
        WHEN Ledger.treating_provider_code LIKE '3%' THEN 'OT'
        WHEN Ledger.treating_provider_code LIKE '4%' THEN 'COTA'
        WHEN Ledger.treating_provider_code LIKE '5%' THEN 'Student'
        WHEN Ledger.treating_provider_code LIKE '6%' THEN 'Speech'
        ELSE 'Other'
    END) AS "Provider Grouping",
    COALESCE(SUM(Scheduler.kept_visits), 0) AS "Kept Visits",
    COALESCE(
        CASE
            WHEN RTP_DM_LOCATION_I00255.is_advanced_behavior_analysis = TRUE
                OR RTP_DM_PROVIDER.category_code IN ('BCBA', 'BCABA', 'BCBAD', 'QBHP', 'BT', 'RBT')
            THEN (SUM(Ledger.billable_units) * 15) / 60
            ELSE 0
        END,
        0
    ) AS "Billable ABA Hours"

FROM (
    SELECT DISTINCT
        lgr.location_code, 
        lgrc.treating_provider_code, 
        lgr.service_date,
        SUM(
              COALESCE(aba.units_97151, 0)
            + COALESCE(aba.units_97153, 0)
            + COALESCE(aba.units_97155, 0)
            + COALESCE(aba.units_NOBIL, 0)
        ) AS billable_units
    FROM {{ ref('rtp_ft_ledger_new') }} lgr
    LEFT JOIN {{ ref('rtp_ft_ledger_charge') }} lgrc ON lgr.ledger_item_guid = lgrc.guid
    LEFT OUTER JOIN {{ ref('rtp_dm_location_i00255') }} rtp_dm_location_i00255 ON lgr.location_code = rtp_dm_location_i00255.code
    LEFT OUTER JOIN {{ ref('rtp_dm_charge') }} rtp_dm_charge ON lgrc.code = rtp_dm_charge.code
    LEFT JOIN {{ ref('aba_ei_excellence_product') }}  aba on aba.ticket_index = lgr.visit_guid

    -- Removed SP exclusion so Speech rows are not dropped
   -- WHERE IFNULL(SUBSTRING(lgr.case_number,1,2),'') != 'SP'
    GROUP BY lgr.location_code, lgrc.treating_provider_code, lgr.service_date
) AS Ledger

LEFT OUTER JOIN {{ ref('rtp_dm_provider') }} RTP_DM_PROVIDER 
    ON Ledger.treating_provider_code = RTP_DM_PROVIDER.code

LEFT OUTER JOIN (
    SELECT DISTINCT
        rtp_ft_appointment.provider_code,
        rtp_ft_appointment.location_code,
        rtp_ft_appointment.datetime::date as date,
        COUNT(DISTINCT CASE
            WHEN rtp_ft_appointment.is_history_record = FALSE 
                AND NVL(RTP_DM_APPOINTMENT_TYPE.limit,'') NOT IN ('NV', 'BLOCK') 
                AND NVL(rtp_ft_appointment.status_code,'') IN ('I', 'O')
            THEN rtp_ft_appointment.guid
        END) AS kept_visits
    FROM {{ ref('rtp_ft_appointment') }} rtp_ft_appointment
    LEFT OUTER JOIN {{ ref('rtp_ft_appointment_cancel') }} RTP_FT_APPOINTMENT_CANCEL 
        ON rtp_ft_appointment.guid = RTP_FT_APPOINTMENT_CANCEL.guid
    LEFT OUTER JOIN {{ ref('rtp_dm_appointment_type') }} RTP_DM_APPOINTMENT_TYPE 
        ON rtp_ft_appointment.type_code = RTP_DM_APPOINTMENT_TYPE.code
    WHERE (RTP_FT_APPOINTMENT_CANCEL.code NOT IN ('CANER') OR RTP_FT_APPOINTMENT_CANCEL.code IS NULL)
    GROUP BY rtp_ft_appointment.provider_code, rtp_ft_appointment.location_code, rtp_ft_appointment.datetime::date
) AS Scheduler
    ON Scheduler.provider_code = Ledger.treating_provider_code
    AND Scheduler.location_code = Ledger.location_code
    AND Scheduler.date = Ledger.service_date

LEFT OUTER JOIN {{ ref('rtp_dm_user_setup') }} RTP_DM_USER_SETUP 
    ON Ledger.treating_provider_code = RTP_DM_USER_SETUP.user_code

LEFT OUTER JOIN {{ ref('rtp_dm_location_i00255') }} RTP_DM_LOCATION_I00255 
    ON Scheduler.location_code = RTP_DM_LOCATION_I00255.code

WHERE
    Ledger.service_date BETWEEN DATE_TRUNC('month', DATEADD(month, -1, CURRENT_DATE()))
                             AND LAST_DAY(DATEADD(month, -1, CURRENT_DATE()))
    -- Filter out EI providers and locations
    AND (RTP_DM_LOCATION_I00255.is_early_intervention = FALSE OR RTP_DM_LOCATION_I00255.is_early_intervention IS NULL)
    -- Removing filter to exclude category codes that begin with EI/EO via kevin ransome requirements
    --AND COALESCE(TRIM(RTP_DM_PROVIDER.category_code), '') NOT ILIKE 'EI%'
    --AND COALESCE(TRIM(RTP_DM_PROVIDER.category_code), '') NOT ILIKE 'EO%'

GROUP BY
    Ledger.service_date,
    Scheduler.location_code,
    RTP_DM_PROVIDER.name,
    RTP_DM_USER_SETUP.employee_guid,
    RTP_DM_LOCATION_I00255.is_advanced_behavior_analysis,
    RTP_DM_PROVIDER.category_code

HAVING 
    COALESCE(SUM(Scheduler.kept_visits), 0) > 0
    OR COALESCE(
        SUM(
            CASE
                WHEN RTP_DM_LOCATION_I00255.is_advanced_behavior_analysis = TRUE
                    OR RTP_DM_PROVIDER.category_code IN ('BCBA', 'BCABA', 'BCBAD', 'QBHP', 'BT', 'RBT')
                THEN Ledger.billable_units 
                ELSE 0
            END
        ),
        0
    ) > 0
    
ORDER BY "Service Date", "Location Code", "Provider Name"