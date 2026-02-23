{% macro create_active_table(source_env, base_table_name) %}

{% set base_table_name = base_table_name %}

WITH ehr_system_copy_history as ( --grabbing details from the ehr_system_copy_history table in order to get the FILE_LAST_MODIFIED date (will be used to determine order of operations)
  SELECT 
  TABLE_NAME,
  MAX(FILE_LAST_MODIFIED) as last_modified,
  BATCH_ID 
  FROM {{source(source_env, "EHR_SYSTEM_COPY_HISTORY")}}
  GROUP BY TABLE_NAME, BATCH_ID
), -- the raw files are delivered in parts (001,002, etc.) so this CTE is grabbing the latest modified date for each batch & table combination
   -- otherwise, there would be duplicates for each table & batch combination ie. one for each part

base AS ( 
  SELECT 
  t.*,
  COUNT(CASE WHEN t.OP = 'd' THEN 1 END) OVER (PARTITION BY t.ID) AS delete_count,
  ROW_NUMBER() OVER (PARTITION BY t.ID ORDER BY h.last_modified DESC) AS row_num
  FROM {{source(source_env, base_table_name)}} t
  LEFT JOIN ehr_system_copy_history h ON h.TABLE_NAME = '{{base_table_name}}' AND h.batch_id = t.batch_id
  WHERE t.OP in ('i', 'u')
) -- only select max I or U date when there isnt a D

SELECT * FROM base
WHERE delete_count = 0
AND row_num = 1
{% endmacro %}