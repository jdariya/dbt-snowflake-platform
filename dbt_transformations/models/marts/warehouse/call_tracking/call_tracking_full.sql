{{ config(alias='CALL_TRACKINGMETRICS_FULL') }}



WITH transform_data AS (
    SELECT  
    t2.CALL_ID,
    IFF(REGEXP_LIKE(t2.CALLER_NUMBER_FORMAT, '\\([0-9]{3}\\) [0-9]{3}-[0-9]{4}'), t2.CALLER_NUMBER_FORMAT, t2.CALLER_NUMBER_BARE) AS CALLER_NUMBER,
    t2.SOURCE as Tracking_Source,
    CASE WHEN t2.DURATION IN ('null', 'nan') THEN NULL ELSE t2.DURATION END AS DURATION,
    CASE WHEN t2.RING_TIME IN ('null', 'nan') THEN NULL ELSE t2.RING_TIME END AS RING_TIME, 
    CASE WHEN t2.TALK_TIME IN ('null', 'nan') THEN NULL ELSE t2.TALK_TIME END AS TALK_TIME,
    t2.STATE_X as state,
    t2."DAY" as day_of_week,
    TRY_CAST(TO_CHAR(CONVERT_TIMEZONE('America/New_York', TO_TIMESTAMP_TZ(t2.called_at, 'YYYY-MM-DD HH12:MI AM TZH:TZM')),'YYYY-MM-DD HH12:MI') as DATE) as contact_date,
    TO_TIME(TO_CHAR(CONVERT_TIMEZONE('America/New_York', TO_TIMESTAMP_TZ(t2.called_at, 'YYYY-MM-DD HH12:MI AM TZH:TZM')),'YYYY-MM-DD HH12:MI'), 'YYYY-MM-DD HH24:MI') as contact_time,
    -- ROW_NUMBER() OVER (PARTITION BY t1.CALLER_NUMBER ORDER BY TO_TIMESTAMP(called_at)) as date_row_num, 
    CASE WHEN t2.MEDIUM IN ('null', 'nan') THEN NULL ELSE t2.MEDIUM END AS MEDIUM
    FROM
    {{ ref('call_tracking_vw') }} t2
)

SELECT * FROM transform_data


