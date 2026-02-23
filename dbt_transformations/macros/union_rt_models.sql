{% macro union_models(schema, prefix) %}
  {%- set model_names = dbt_utils.get_relations_by_prefix(schema, prefix) -%}

  {%- if model_names is not none and model_names | length > 0 -%}
    {%- set result = [] -%}
    {%- set problem_history_models = ['RTP_FT_AUTHORIZATION_HISTORY', 'RTP_FT_CLAIM_HISTORY', 'RTP_FT_FOLLOW_HISTORY', 'RTP_FT_JOURNEY_HISTORY', 'RTP_FT_PAST_MEDICAL_HISTORY'] -%}
  {%- for model in model_names -%}
     {%- set model_name = model.identifier -%}
     {%- if schema == "staging" and model_name not in problem_history_models and (model_name.endswith('_CONDENSED') or model_name.endswith('_HISTORY')) -%}
       {%- set model_sql = "(SELECT id FROM " ~ model ~ " LIMIT 1)" -%}
       {%- do result.append(model_sql) -%}
     {%- elif schema != "staging" -%}
       {%- set model_sql = "(SELECT id FROM " ~ model ~ " LIMIT 1)" -%}
       {%- do result.append(model_sql) -%}
     {%- endif -%}
  {%- endfor -%}


    {{ log(result | join(" UNION ALL "), info=True) }}

    {{ return(result | join(" UNION ALL ")) }}
  {%- endif -%}
{% endmacro %}