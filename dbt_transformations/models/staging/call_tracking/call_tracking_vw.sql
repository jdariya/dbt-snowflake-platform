{{ config(alias='CALL_TRACKINGMETRICS') }}

with stage_data as (
    SELECT * FROM {{source('CALL_TRACKING', "CALL_TRACKINGMETRICS")}}
)

SELECT * FROM stage_data