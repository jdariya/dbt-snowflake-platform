{% set StartDate = '2024-04-01' %} 


WITH abaEIList AS (
    SELECT DISTINCT cust.code AS location_code
FROM {{ref('rtp_dm_custom_table_value')}} AS cust 
    WHERE cust.custom_table_code = 'GLREG' 
    AND cust.filter IN ('ABA','EI')
)
SELECT 
      
         rsched.datetime::DATE AS appointment_date
        ,rsched.datetime::TIME AS appointment_time
        ,left(rsched.datetime::TIME,2) AS appointment_hour
        ,rsched.type_code AS appointment_type
        ,rsched.patient_code AS patient_number
        ,rsched.provider_code AS provider_code
        ,CONCAT(rprov.last_name,', ',rprov.first_name,'-',rprov.code) AS provider_name_and_code
        ,rsched.location_code AS location_code
        ,cc.cost_center_code as department_code 
        ,CASE WHEN IFNULL(rsched.status_code,' ') IN ('C','I','O','N',' ') AND rsched.is_history_record = FALSE THEN 'APPOINTMENT' ELSE null end as appointment_status


  FROM {{ref('rtp_ft_appointment')}} rsched   
    
    LEFT JOIN  {{ref('calendar_dim')}}                         dd         on dd.date_at = rsched.datetime::DATE
    LEFT JOIN  {{ref('rtp_dm_provider')}}                       rprov      on rprov.code = rsched.provider_code  
    LEFT JOIN  {{ref('case_data')}}            rcase      on rcase.guid = rsched.guid
    LEFT JOIN  abaEIList                             abaEI      ON abaEI.location_code = rsched.location_code
    INNER JOIN {{ref('rtp_dm_location')}}                       loc        on loc.code = rsched.location_code
    LEFT JOIN {{ref('cost_center')}} cc                   ON cc.rt_location_id = loc.code

WHERE 1=1
    AND rsched.datetime BETWEEN '2024-04-01'::date AND DATEADD(DAY, 7 - EXTRACT(DAYOFWEEK FROM DATEADD(WEEK, 4, CURRENT_DATE())) + CASE WHEN EXTRACT(DAYOFWEEK FROM DATEADD(WEEK, 4, CURRENT_DATE())) < 7 THEN 0 ELSE 7 END, DATEADD(WEEK, 4, CURRENT_DATE()))   
    AND 
    (
        (rsched.type_code = 'IEBLK' AND rsched.is_history_record = 0 AND rsched.patient_code IS NULL)
        OR 
        (rsched.type_code IN ('AUBLK', 'AUBL') AND rsched.is_history_record = 0 AND rsched.patient_code IS NOT NULL)
    )
    AND abaEI.location_code IS NULL
    AND appointment_status = 'APPOINTMENT'