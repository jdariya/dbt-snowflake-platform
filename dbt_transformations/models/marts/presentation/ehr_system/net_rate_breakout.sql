WITH school_list AS (
    SELECT DISTINCT
        loc.code AS loc_code
    FROM
        {{ ref('rtp_dm_location') }} AS loc
    LEFT JOIN
        {{ ref('rtp_dm_custom_table_value') }} AS cust
    ON
        cust.custom_table_code = 'GLREG' AND cust.code = loc.code
    WHERE
        UPPER(loc.name) LIKE '%SCHOOL%'
        OR UPPER(loc.name) LIKE '%ACADEMY%'
        OR NVL(UPPER(cust.filter), '') = 'SCHOOL'
),
 
per_visit_data AS (
    SELECT
        lr.orig_ticket_index,
        MAX(lr.patient_number) AS pat_num,
        MAX(lr.case_code) AS case_code,
        MIN(lr.service_date) AS dos,
        SUM(lr.payment_amt) AS pmts,
        MAX(loc.code) AS loc_code,
        MAX(loc.name) AS loc_name,
        MAX(loca.territory) AS territory,
        MAX(loca.region) AS region,
        MAX(
            CASE
                WHEN loca.is_advanced_behavior_analysis = TRUE THEN 'ABA'
                WHEN loca.is_early_intervention = TRUE THEN 'EI'
                WHEN sl.loc_code IS NOT NULL THEN 'Schools'
                WHEN UPPER(loca.territory) = UPPER('Pediatrics') THEN 'Peds'
                ELSE 'Ortho'
            END
        ) AS line_of_business
    FROM
        {{ ref('ledger_src') }} AS lr
    JOIN
        {{ ref('rtp_dm_location_i00255') }} AS loca
    ON
        loca.code = lr.location_code
    JOIN
        {{ ref('rtp_dm_location') }} AS loc
    ON
        loc.code = loca.code
    LEFT JOIN
        school_list AS sl
    ON
        sl.loc_code = lr.location_code
    WHERE
        lr.service_date BETWEEN DATEADD(MONTH, -6, DATE_TRUNC(MONTH, CURRENT_DATE())) AND DATEADD(DAY, -1, DATE_TRUNC(MONTH, CURRENT_DATE()))
    GROUP BY
        lr.orig_ticket_index
    HAVING
        SUM(lr.fully_adjudicated) = COUNT(lr.fully_adjudicated)
),
 
final_data AS (
    SELECT
        DATE_TRUNC(MONTH, pvd.dos) AS service_month,
        pvd.line_of_business AS line_of_business,
        ROUND(AVG(pvd.pmts), 2) AS avg_net_rate
    FROM
        per_visit_data AS pvd
    GROUP BY
        DATE_TRUNC(MONTH, pvd.dos), pvd.line_of_business
)
 
SELECT
    *
FROM
    final_data
ORDER BY
    service_month, line_of_business