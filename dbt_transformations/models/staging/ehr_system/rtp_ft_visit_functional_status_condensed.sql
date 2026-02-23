{{
    config(
        materialized='incremental',
        unique_key= ['ID', 'ROW_NUMBER'],
        on_schema_change="sync"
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
        -- Case 1: Rerun mode - Check only rerun batches
        {% set duplicate_check_query %}
            SELECT batch_id, ID, ROW_NUMBER
            FROM {{source('EHR_SYSTEM', 'RTP_FT_VISIT_FUNCTIONAL_STATUS')}}
            WHERE TO_NUMBER(batch_id) >= {{ rerun_batches }}
            GROUP BY batch_id, ID, ROW_NUMBER
            HAVING COUNT(*) > 1
        {% endset %}
    {% else %}
        -- Case 2: Standard incremental load - Check only new batches
        {{ log("Running standard incremental load (no re-run batch set)", info=True) }}
        {% set duplicate_check_query %}
            SELECT batch_id, ID, ROW_NUMBER
            FROM {{source('EHR_SYSTEM', 'RTP_FT_VISIT_FUNCTIONAL_STATUS')}}
            WHERE TO_NUMBER(batch_id) > (SELECT COALESCE(MAX(TO_NUMBER(batch_id)), 0) FROM {{ this }})
            GROUP BY batch_id, ID, ROW_NUMBER
            HAVING COUNT(*) > 1
        {% endset %}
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
    SELECT * FROM {{source('EHR_SYSTEM', 'RTP_FT_VISIT_FUNCTIONAL_STATUS')}}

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
    {% endif %}
),

latest_records AS (
    SELECT 
        sd.*, 
        ROW_NUMBER() OVER (
            PARTITION BY ID, ROW_NUMBER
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
        {% for columnI in adapter.get_columns_in_relation(source('EHR_SYSTEM', 'RTP_FT_VISIT_FUNCTIONAL_STATUS')) %}
            {% if columnI.name == "CURRENT" %}
                {% if columnI.data_type in ['VARCHAR', 'STRING'] %}
                    NULLIF({{ adapter.quote(columnI.name) }}, 'null') AS CURRENT_VALUE
                {% else %}
                    {{ adapter.quote(columnI.name) }} AS CURRENT_VALUE
                {% endif %}
            {% elif columnI.data_type in ['VARCHAR', 'STRING'] %}
                NULLIF({{ columnI.name }}, 'null') AS {{ columnI.name }}
            {% else %}
                {{ columnI.name }} AS {{ columnI.name }}
            {% endif %}
            {% if not loop.last %},{% endif %}
        {% endfor %}
FROM final_data