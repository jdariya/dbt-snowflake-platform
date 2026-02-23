SELECT 
    TO_DATE(rsched.datetime) AS Appointment_Date,
    TO_TIME(rsched.datetime) AS Appointment_Time,
    rsched.patient_code AS Patient_Number,
    rsched.guid as Appointment_GUID,
    DATEDIFF(day, TO_DATE(ftcase.create_datetime), TO_DATE(rcase.first_evaluation_date)) as Date_Difference,
    CASE
        WHEN TO_DATE(rsched.datetime) = TO_DATE(rcase.first_evaluation_date) 
            AND rsched.status_code IN ('I', 'O') 
            AND rsched.is_history_record = 0
            AND DATEDIFF(day, TO_DATE(ftcase.create_datetime), TO_DATE(rcase.first_evaluation_date)) >= 0
        THEN 
            IFNULL(SUM(CASE 
                          WHEN EXTRACT(DAYOFWEEK FROM cal.DATE_AT) BETWEEN 1 AND 5 THEN 1 
                          ELSE 0 
                     END) - 1, 0)
        ELSE NULL
    END AS "IE Lag",
    CASE 
        WHEN TO_DATE(rsched.datetime) = TO_DATE(rcase.first_evaluation_date)
            AND rsched.status_code IN ('I', 'O') 
            AND rsched.is_history_record = 0
            AND DATEDIFF(day, TO_DATE(ftcase.create_datetime), TO_DATE(rcase.first_evaluation_date)) >= 0
            AND IFNULL(SUM(CASE 
                               WHEN EXTRACT(DAYOFWEEK FROM cal.DATE_AT) BETWEEN 1 AND 5 THEN 1 
                               ELSE 0 
                          END) - 2, 0) <= 2
        THEN 1 ELSE NULL 
    END AS "IE Lag < 48hrs Flag",
    CASE
        WHEN TO_DATE(rsched.datetime) = TO_DATE(rcase.first_evaluation_date) 
            AND rsched.status_code in ('I', 'O')
            AND rsched.is_history_record = 0
            AND datediff(day, TO_DATE(ftcase.create_datetime), TO_DATE(rcase.first_evaluation_date)) >=0
            AND IFNULL(SUM(CASE 
                               WHEN EXTRACT(DAYOFWEEK FROM cal.DATE_AT) BETWEEN 1 AND 5 THEN 1 
                               ELSE 0 
                          END) - 1, 0) >=0
        THEN 1 ELSE NULL 
    END AS "% IE Lag < 48hrs Denominator"
FROM
    {{ ref('rtp_ft_appointment') }} rsched
LEFT JOIN 
    {{ ref('case_data') }} rcase ON rcase.patient_code = rsched.patient_code AND rcase.number = rsched.case_number
LEFT JOIN 
    {{ref('rtp_ft_case') }} ftcase ON rsched.patient_code = ftcase.patient_code AND ftcase.number = rsched.case_number
LEFT JOIN 
    {{ref('calendar_dim') }} cal ON cal.DATE_AT BETWEEN TO_DATE(ftcase.create_datetime) AND TO_DATE(rcase.first_evaluation_date)
left join 
    {{ref('rtp_ft_appointment_cancel') }} appcancel on appcancel.guid = rsched.guid
    
where TO_DATE(rsched.datetime) >= DATEADD(YEAR, -2, DATE_TRUNC('YEAR', CURRENT_DATE())) 
and TO_DATE(rsched.datetime) = TO_DATE(rcase.first_evaluation_date) 
and (rsched.status_code IN ('I','O') AND rsched.is_history_record = FALSE)
GROUP BY
    rsched.guid,
    rsched.datetime,
    rsched.patient_code,
    rsched.status_code,
    rsched.is_history_record,
    rcase.first_evaluation_date,
    ftcase.create_datetime
