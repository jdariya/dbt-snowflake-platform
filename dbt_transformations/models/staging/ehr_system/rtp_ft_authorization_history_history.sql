WITH ehr_system_copy_history as ( --grabbing details from the ehr_system_copy_history table in order to get the FILE_LAST_MODIFIED date (will be used to determine order of operations)
  SELECT 
  TABLE_NAME,
  MAX(FILE_LAST_MODIFIED) as last_modified,
  BATCH_ID 
  FROM {{source('EHR_SYSTEM', "EHR_SYSTEM_COPY_HISTORY")}}
  GROUP BY TABLE_NAME, BATCH_ID
), -- the raw files are delivered in parts (001,002, etc.) so this CTE is grabbing the latest modified date for each batch & table combination
   -- otherwise, there would be duplicates for each table & batch combination ie. one for each part

base AS ( --joining raw ehr_system data with ehr_system_copy_history on batch_id
  SELECT 
    t.*,
    ehr_system_copy_history.last_modified,
    MAX(CASE WHEN "OP" = 'd' THEN last_modified END) OVER (PARTITION BY guid, action_datetime, row_number) AS max_delete_date,  -- PARTITION BY functions create a window function that calculates the logic over each unique instance of an ID
    MAX(last_modified) OVER (PARTITION BY guid, action_datetime, row_number) AS max_date,
    MIN(last_modified) OVER (PARTITION BY guid, action_datetime, row_number) as min_date,
    COUNT(CASE WHEN "OP" = 'd' THEN 1 END) OVER (PARTITION BY guid, action_datetime, row_number) AS delete_count,
    CASE 
        WHEN "OP" = 'i' AND last_modified > min_date THEN 'u'
        ELSE OP
    END AS operation,
    CASE 
        WHEN delete_count > 0 THEN TRUE
        ELSE FALSE
    END AS deleted,
    CASE
        WHEN max_delete_date IS NOT NULL THEN max_delete_date
        WHEN max_delete_date IS NULL AND max_date > last_modified THEN max_date
        ELSE NULL
    END AS deactive_dt,
    CASE WHEN deactive_dt IS NULL THEN TRUE ELSE FALSE END AS active
  FROM {{ source('EHR_SYSTEM', "RTP_FT_AUTHORIZATION_HISTORY") }} t
  LEFT JOIN ehr_system_copy_history ON ehr_system_copy_history.TABLE_NAME = 'RTP_FT_AUTHORIZATION_HISTORY' AND ehr_system_copy_history.batch_id = t.batch_id 
)

SELECT * FROM base