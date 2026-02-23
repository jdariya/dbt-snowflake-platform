--{{ source(source_env, table_name) }}
-- Incremental models are a dbt feature that allows transformation to only be applied to 'new' data
{% macro create_incremental_old(source_env, table_name, unique_key_param) %} 

{{
    config(
        materialized='incremental',
        unique_key= unique_key_param
    )
}}


WITH source_data AS (
select * from {{source(source_env, table_name)}}

 
{% if is_incremental() %} -- dbt specific logic that tells it how to determine which records are new, and therefore must be actioned on
where TO_NUMBER(batch_id) > (SELECT COALESCE(MAX(TO_NUMBER(batch_id)), 0) FROM {{ this }})
{% endif %}
),

base AS (
select a.* from source_data a
inner join 
(select {{unique_key_param}}, max(TO_NUMBER(batch_id)) as max_batch_id from source_data -- this logic grabs only the most updated (max batch_id) record for each unique key.
group by {{unique_key_param}}) as b on a.{{unique_key_param}} = b.{{unique_key_param}} and a.batch_id = b.max_batch_id 
)

Select -- this logic turns all text 'nulls' into snowflake-readable nulls
        {% for columnI in adapter.get_columns_in_relation(source(source_env, table_name)) %}
            {% if columnI.data_type in ['VARCHAR', 'STRING'] %}
                NULLIF({{columnI.name}},'null') AS {{columnI.name}}
            {% else %}
                {{ columnI.name }} AS {{columnI.name}}
            {% endif %}
            {% if not loop.last %},{% endif %}
        {% endfor %}
FROM base

{% endmacro %}