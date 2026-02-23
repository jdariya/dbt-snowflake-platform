-- models/marts/warehouse/source_system_reference.sql
{{ config(
    materialized='table',
    schema='warehouse',
    alias='SOURCE_SYSTEM_REFERENCE',
    tags=['reference_data', 'static'],
    post_hook="ALTER TABLE {{ this }} ADD CONSTRAINT pk_source_system_reference PRIMARY KEY (source_system_code)"
) }}

with source_systems as (
    select * from (
        values 
            ('RainTree', '001', 1, '2000-01-01'::date, null::date, 'Legacy EMR system'),
            ('Prompt', '002', 1, '2025-09-05'::date, null::date, 'New EMR system introduced under Project Nexus')
    ) as t (
        source_system_name,
        source_system_code,
        version,
        source_system_start_date,
        source_system_end_date,
        description
    )
)

select 
    source_system_code,
    source_system_name,
    version,
    source_system_start_date,
    source_system_end_date,
    description,
    iff(source_system_end_date is null, true, false) as is_active,
    current_timestamp() as _dbt_loaded_at
from source_systems
order by source_system_code
