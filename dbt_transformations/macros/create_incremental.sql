-- Incremental models are a dbt feature that allows transformation to only be applied to 'new' data
{% macro create_incremental(source_env, table_name, unique_key_param) %} 

{{
    config(
        materialized='incremental',
        unique_key= unique_key_param,
        on_schema_change="sync_all_columns"
    )
}}

-- Fetch rerun batch from environment variable
{% set rerun_batches = var('rerun_batches', 'NONE') %}

-- Convert "none" or empty string to actual None
{% if rerun_batches == "NONE" or rerun_batches | string | trim == "" %}
    {% set rerun_batches = none %}
{% endif %}

-- Step 1: Remove old records if reprocessing a batch
{% if is_incremental() and rerun_batches is not none %}
    {{ log("Reprocessing batch " ~ rerun_batches ~ " in incremental mode", info=True) }}
    {% set delete_sql %}
    DELETE FROM {{ this }} WHERE batch_id >= {{ rerun_batches }};
    {% endset %}
    {{ log("Executing: " ~ delete_sql, info=True) }}
    {% do run_query(delete_sql) %}
{% endif %}

-- Step 2: Check for duplicate primary keys in relevant batches
{% if is_incremental() %}
    {% if rerun_batches is not none %}
    -- Specific use case to handle null patient IDs in rtp_dm_patient ATC 2025-07-07
        {% if table_name == 'RTP_DM_PATIENT' %}
        -- Case 1: Rerun mode - Check only rerun batches
        {{ log("RTP_DM_PATIENT null patient IDs ignored", info=True) }}
            {% set duplicate_check_query %}
                SELECT batch_id, {{ unique_key_param }}
                FROM {{ source(source_env, table_name) }}
                WHERE TO_NUMBER(batch_id) >= {{ rerun_batches }}
                AND {{ unique_key_param }} is not null
                GROUP BY batch_id, {{ unique_key_param }}
                HAVING COUNT(*) > 1
            {% endset %}
        {% else %}
            {% set duplicate_check_query %}
                SELECT batch_id, {{ unique_key_param }}
                FROM {{ source(source_env, table_name) }}
                WHERE TO_NUMBER(batch_id) >= {{ rerun_batches }}
                GROUP BY batch_id, {{ unique_key_param }}
                HAVING COUNT(*) > 1
            {% endset %}
        {% endif %}
    {% else %}
        -- Specific use case to handle null patient IDs in rtp_dm_patient ATC 2025-07-07
        {% if table_name == 'RTP_DM_PATIENT' %}
            -- Case 2: Standard incremental load - Check only new batches
            {{ log("Running standard incremental load (no re-run batch set)", info=True) }}
            {{ log("RTP_DM_PATIENT null patient IDs ignored", info=True) }}
            {% set duplicate_check_query %}
                SELECT batch_id, {{ unique_key_param }}
                FROM {{ source(source_env, table_name) }}
                WHERE TO_NUMBER(batch_id) > (SELECT COALESCE(MAX(TO_NUMBER(batch_id)), 0) FROM {{ this }})
                AND {{ unique_key_param }} is not null
                GROUP BY batch_id, {{ unique_key_param }}
                HAVING COUNT(*) > 1
            {% endset %}
        {% else %}
            {{ log("Running standard incremental load (no re-run batch set)", info=True) }}
            {% set duplicate_check_query %}
                SELECT batch_id, {{ unique_key_param }}
                FROM {{ source(source_env, table_name) }}
                WHERE TO_NUMBER(batch_id) > (SELECT COALESCE(MAX(TO_NUMBER(batch_id)), 0) FROM {{ this }})
                AND {{ unique_key_param }} is not null
                GROUP BY batch_id, {{ unique_key_param }}
                HAVING COUNT(*) > 1
            {% endset %}
        {% endif %}
    {% endif %}

    {% set duplicate_results = run_query(duplicate_check_query).rows %}

    {% if duplicate_results | length > 0 %}
        {% for row in duplicate_results %}
            {{ log("ERROR: Duplicate primary key found in batch " ~ row[0] ~ " for key " ~ row[1], info=True) }}
        {% endfor %}
        {{ exceptions.raise_compiler_error("Duplicate primary keys detected. Fix before proceeding.") }}
    {% endif %}
{% endif %}

WITH source_data AS (
    SELECT * FROM {{ source(source_env, table_name) }}

    {% if is_incremental() %}
    WHERE
        (
            -- Standard incremental load (only new batches)
            TO_NUMBER(batch_id) > (SELECT COALESCE(MAX(TO_NUMBER(batch_id)), 0) FROM {{ this }})

            -- Ensure batches from `rerun_batches` onward are processed
            {% if rerun_batches is not none %}
            OR TO_NUMBER(batch_id) >= {{ rerun_batches }}
            {% endif %}
        )
        -- Specific use case to handle null patient IDs in rtp_dm_patient ATC 2025-07-07
        {% if table_name == 'RTP_DM_PATIENT' %}
            AND {{ unique_key_param }} is not null
        {% endif %}
    {% endif %}
),

latest_records AS (
    SELECT 
        sd.*, 
        ROW_NUMBER() OVER (
            PARTITION BY {{ unique_key_param }} 
            ORDER BY TO_NUMBER(sd.batch_id) DESC
        ) AS row_num
    FROM source_data sd
),

final_data AS (
    SELECT * 
    FROM latest_records
    WHERE row_num = 1 -- Only keep the latest record for each unique key
    ORDER BY TO_NUMBER(batch_id) ASC -- Process batches in ascending order
)

SELECT -- this logic turns all text 'nulls' into snowflake-readable nulls
        {% for columnI in adapter.get_columns_in_relation(source(source_env, table_name)) %}
            {% if columnI.data_type in ['VARCHAR', 'STRING'] %}
                NULLIF({{columnI.name}},'null') AS {{columnI.name}}
            {% else %}
                {{ columnI.name }} AS {{columnI.name}}
            {% endif %}
            {% if not loop.last %},{% endif %}
        {% endfor %}
FROM final_data

{% endmacro %}