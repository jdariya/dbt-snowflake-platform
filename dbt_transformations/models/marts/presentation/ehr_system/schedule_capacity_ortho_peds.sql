{{ config(alias='SCHEDULE_CAPACITY_ORTHO_PEDS') }}

WITH evals AS (
    SELECT
        sched.provider_code,
        sched.location_code,
        sched.datetime::date AS DOS,
        COUNT(DISTINCT sched.guid) AS EvalCount,
        aptyp.limit
    FROM
        {{ ref('rtp_ft_appointment') }} AS sched
        JOIN {{ ref('rtp_dm_appointment_type') }} AS aptyp ON aptyp.code = sched.type_code
        AND aptyp.is_new_patient = TRUE
    WHERE
        sched.is_history_record = FALSE
        AND IFNULL(sched.status_code, '') IN ('I', 'O', '')
        AND NVL(sched.patient_code, '') NOT IN ('000000', '')
        AND sched.type_code NOT IN ('IEBLK', 'AUBLK')
        AND NOT EQUAL_NULL(aptyp.limit,'NV')
    GROUP BY
        sched.provider_code,
        sched.location_code,
        sched.datetime::date,
        aptyp.limit
)

SELECT
    scap.provcode,
    scap.loccode,
    scap.dos,
    SUM(scap.totalscheduledminutes) AS TotalScheduledMinutes,
    SUM(scap.slotminutes) AS TotalAllotedMinutes,
    MAX(
        SELECT
            COUNT(DISTINCT sched.guid)
        FROM
            {{ ref('rtp_ft_appointment') }} AS sched
        WHERE
            sched.provider_code = scap.provcode
            AND sched.location_code = scap.loccode
            AND sched.datetime::date = scap.dos
            AND IFNULL(sched.status_code, '') IN ('I', 'O', '')
            AND sched.is_history_record = FALSE
    ) AS SchedulerVisitCount,
    NVL(MAX(e.EvalCount), 0) AS Evals,
    MAX(
        SELECT
            COUNT(DISTINCT sched.guid)
        FROM
            {{ ref('rtp_ft_appointment') }} AS sched
            LEFT JOIN {{ ref('rtp_dm_appointment_type') }} AS aptyp ON aptyp.code = sched.type_code
        WHERE
            sched.provider_code = scap.provcode
            AND sched.location_code = scap.loccode
            AND sched.datetime::date = scap.dos
            AND IFNULL(sched.status_code, '') IN ('I', 'O', '')
            AND sched.is_history_record = FALSE
            AND sched.patient_code IS NOT NULL
            AND sched.case_number IS NOT NULL
            AND NOT EQUAL_NULL(aptyp.limit,'NV')
    ) AS "Appointments",
    (
        (NVL(MAX(e.EvalCount), 0) * 1) + MAX(
            SELECT
                COUNT(DISTINCT sched.guid)
            FROM
                {{ ref('rtp_ft_appointment') }} AS sched
                LEFT JOIN {{ ref('rtp_dm_appointment_type') }} AS aptyp ON aptyp.code = sched.type_code
            WHERE
                sched.provider_code = scap.provcode
                AND sched.location_code = scap.loccode
                AND sched.datetime::date = scap.dos
                AND IFNULL(sched.status_code, '') IN ('I', 'O', '')
                AND sched.is_history_record = FALSE
                AND sched.patient_code IS NOT NULL
                AND sched.case_number IS NOT NULL
                AND NOT EQUAL_NULL(aptyp.limit,'NV')
        )
    ) AS "New Equation Numerator",
    (NVL(SUM(scap.slotminutes), 0.0) / 60.0) AS "New Equation Raw Denominator",
    CASE
        WHEN MAX(UPPER(ladd.region)) = 'RI/MA' THEN 2
        WHEN MAX(UPPER(ladd.territory)) IN ('MID-ATLANTIC', 'NEW JERSEY', 'NORTHEAST') THEN 2.5
        WHEN MAX(UPPER(ladd.territory)) IN (
            'PEDIATRICS',
            'Midwest - Peds',
            'Northeast - Peds',
            'Southeast - Peds'
        ) THEN null
        ELSE 2.0
    END AS "Denominator Multiplier"
FROM
    {{ ref('schedule_capacity') }} AS scap
    JOIN {{ ref('rtp_dm_location') }} AS loc ON loc.code = scap.loccode
    JOIN {{ ref('rtp_dm_location_i00255') }} AS ladd ON ladd.code = loc.code
    LEFT JOIN evals As e ON e.provider_code = scap.provcode
    AND e.location_code = scap.loccode
    AND e.DOS = scap.dos
WHERE
    ladd.is_early_intervention = FALSE
    AND ladd.is_advanced_behavior_analysis = FALSE
GROUP BY
    scap.provcode,
    scap.loccode,
    scap.dos