
{{ config(
    alias='PEC_CLINIC_HOUR_OPERATION_VW'
)}}

WITH PEC_CLINIC_INFORMATION_VW AS (
SELECT 
    COST_CODE,
    REPLACE(t.value, '"', '') AS DAY,
       CASE DAY
           WHEN 'Monday' THEN 2
           WHEN 'Tuesday' THEN 3
           WHEN 'Wednesday' THEN 4
           WHEN 'Thursday' THEN 5
           WHEN 'Friday' THEN 6
           WHEN 'Saturday' THEN 7
           WHEN 'Sunday' THEN 1
           END AS DAY_CODE,
    CASE WHEN (SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1) = '' 
    OR SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1) = '"' 
    OR SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1) IS NULL) THEN NULL
        WHEN SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1) LIKE '%Saturday%' THEN 
            CASE 
                WHEN TO_CHAR(TRY_TO_TIMESTAMP(REGEXP_REPLACE(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1), ' \(.*\)', ''), 'HH12am'), 'HH24') = '00' THEN '24:00'
                ELSE TO_CHAR( TRY_TO_TIMESTAMP(REGEXP_REPLACE(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1), ' \(.*\)', ''), 'HH12am'), 
                'HH24:MI')
            END
        WHEN LENGTH(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1)) > 4 THEN 
        TO_CHAR(TRY_TO_TIMESTAMP(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1), 'HH12:MI am'), 'HH24:MI')
        ELSE 
        TO_CHAR(TRY_TO_TIMESTAMP(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',1), 'HH12 am'), 'HH24:MI')
    END AS OPEN, 
    CASE WHEN (SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2) = '' 
    OR SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2) = '"' 
    OR SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2) IS NULL) THEN NULL
        WHEN SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2) LIKE '%Saturday%' OR
        SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2) LIKE '%appt%'THEN  
            CASE 
                WHEN TO_CHAR(TRY_TO_TIMESTAMP(REGEXP_REPLACE(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2), ' \(.*\)', ''), 'HH12am'), 'HH24') = '00' THEN '24:00'
                ELSE TO_CHAR( TRY_TO_TIMESTAMP(REGEXP_REPLACE(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2), ' \(.*\)', ''), 'HH12am'), 
                'HH24:MI')
            END
        WHEN LENGTH(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2)) > 4 THEN 
        TO_CHAR(TRY_TO_TIMESTAMP(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2), 'HH12:MI am'), 'HH24:MI')
        ELSE 
        TO_CHAR(TRY_TO_TIMESTAMP(SPLIT_PART(SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index], '-',2), 'HH12 am'), 'HH24:MI')
    END AS CLOSE,       
    CASE WHEN OPEN IS NOT NULL THEN 1 ELSE 0 END AS OPEN_FLAG,
    CASE WHEN SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index] like '%some%' 
        OR SPLIT(OPEN_HOURS_OF_OPERATION, '\n')[index] like '%appt%' THEN 1 ELSE 0 END AS ODD_HOURS_FLAG
    FROM 
        {{ ref('clinic_information') }} t2,
        LATERAL FLATTEN(INPUT => SPLIT(OPEN_DAYS_OF_OPERATION, '\n')) t
            
)

SELECT * FROM PEC_CLINIC_INFORMATION_VW