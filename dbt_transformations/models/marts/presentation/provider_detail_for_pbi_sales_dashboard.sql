with missing_member as (
    select 
        NPI,
        dh_last_name,
        dh_first_name,
        dh_provider_name,
        dh_credential,
        dh_specialty_group,
        dh_specialty,
        dh_role_name,
        dh_age,
        dh_gender,
        dh_primary_practice_location_name,
        dh_primary_practice_group_name,
        provider_group_name,
        dh_address,
        dh_city,
        dh_state,
        dh_zip_code,
        dh_phone,
        dh_latitude,
        dh_longitude,
        provider_group_source
    from values
        (9999999999, 'Access',  'Direct', 'Direct Access',  null,  null,  null,  null,  null,  null,  null,  null,  null,  null,  null,  null,  null,  null, null,  null, 'hard coded default'),
        (-1, 'unknown',  null, 'unknown',  null,  null,  null,  null,  null,  null,  null,  null,  null,  null,  null,  null,  null,  null, null,  null, 'hard coded default')
    as v(
        NPI,
        dh_last_name,
        dh_first_name,
        dh_provider_name,
        dh_credential,
        dh_specialty_group,
        dh_specialty,
        dh_role_name,
        dh_age,
        dh_gender,
        dh_primary_practice_location_name,
        dh_primary_practice_group_name,
        provider_group_name,
        dh_address,
        dh_city,
        dh_state,
        dh_zip_code,
        dh_phone,
        dh_latitude,
        dh_longitude,
        provider_group_source
    )
),

rt_provider as (
    select distinct
        r.code as rt_code,
        r.organization as provider_group,
        try_to_number(r.npi) as rt_npi
    from {{ ref('rtp_dm_referral') }} as r
    qualify row_number() over (partition by rt_npi order by provider_group) = 1
),

sf_provider as (
    select 
        -- sfc.group_practice_name_c as sf_provider_group,
        sfa.name  as sf_provider_group,
        try_to_number(sfc.npi_c) as sf_npi
    from {{ ref('salesforce_contact') }} as sfc
    left join {{ ref('salesforce_account') }} as sfa
        on sfc.account_id = sfa.id
    where sfc.npi_c is not null
        and sfc.group_practice_name_c is not null
),

dh_provider as (
    select distinct
        dh_po.npi as dh_npi,
        dh_po.last_name as dh_last_name,
        dh_po.first_name as dh_first_name,
        dh_po.last_name || ', ' || dh_po.first_name as dh_provider_name,
        dh_po.credential as dh_credential,
        dh_po.role_name as dh_role_name,
        dh_po.age as dh_age,
        dh_po.gender as dh_gender,
        dh_po.specialty_primary_group as dh_specialty_group,
        dh_po.specialty_primary as dh_specialty,
        dh_ppl.location_name as dh_primary_practice_location_name,
        dh_pgo.hospital_name as dh_primary_practice_group_name,
        dh_po.hq_address as dh_address,
        dh_po.hq_city as dh_city,
        dh_po.hq_state as dh_state,
        dh_po.hq_zip_code as dh_zip_code,
        dh_po.hq_phone as dh_phone,
        dh_po.hq_latitude as dh_latitude,
        dh_po.hq_longitude as dh_longitude
    from {{ ref('physicians_overview') }} as dh_po
    left join {{ ref('physician_groups_practice_locations') }} as dh_ppl
        on dh_po.primary_practice_location_id = dh_ppl.location_id
    left join {{ ref('physician_groups_overview') }} as dh_pgo
        on dh_ppl.hospital_id = dh_pgo.hospital_id
),

provider as (
    select
        dh_provider.dh_npi,
        dh_provider.dh_last_name,
        dh_provider.dh_first_name,
        dh_provider.dh_provider_name,
        dh_provider.dh_credential,
        dh_provider.dh_role_name,
        dh_provider.dh_age,
        dh_provider.dh_gender,
        dh_provider.dh_specialty_group,
        dh_provider.dh_specialty,
        dh_provider.dh_primary_practice_location_name,
        dh_provider.dh_primary_practice_group_name,
        dh_provider.dh_address,
        dh_provider.dh_city,
        dh_provider.dh_state,
        dh_provider.dh_zip_code,
        dh_provider.dh_phone,
        dh_provider.dh_latitude,
        dh_provider.dh_longitude,
        sf_provider.sf_provider_group,
        sf_provider.sf_npi,
        rt_provider.provider_group as rt_provider_group,
        rt_provider.rt_npi
    from dh_provider
    left join sf_provider
        on dh_provider.dh_npi = sf_provider.sf_npi
    left join rt_provider
        on dh_provider.dh_npi = rt_provider.rt_npi
    group by dh_provider.dh_npi,
        dh_provider.dh_last_name,
        dh_provider.dh_first_name,
        dh_provider.dh_provider_name,
        dh_provider.dh_credential,
        dh_provider.dh_role_name,
        dh_provider.dh_age,
        dh_provider.dh_gender,
        dh_provider.dh_specialty_group,
        dh_provider.dh_specialty,
        dh_provider.dh_primary_practice_location_name,
        dh_provider.dh_primary_practice_group_name,
        dh_provider.dh_address,
        dh_provider.dh_city,
        dh_provider.dh_state,
        dh_provider.dh_zip_code,
        dh_provider.dh_phone,
        dh_provider.dh_latitude,
        dh_provider.dh_longitude,
        sf_provider.sf_provider_group,
        sf_provider.sf_npi,
        rt_provider.provider_group,
        rt_provider.rt_npi
),

cascade_groups as (
select distinct
    dh_npi AS NPI,
    dh_last_name,
    dh_first_name,
    dh_provider_name,
    dh_credential,
    dh_specialty_group,
    dh_specialty,
    dh_role_name,
    dh_age,
    dh_gender,
    dh_primary_practice_location_name,
    dh_primary_practice_group_name,
    dh_address,
    dh_city,
    dh_state,
    dh_zip_code,
    dh_phone,
    dh_latitude,
    dh_longitude,
    coalesce(dh_primary_practice_group_name, sf_provider_group, rt_provider_group, dh_provider_name) as provider_group_name,
    case
        when dh_primary_practice_group_name is not null
        THEN 'Definitive Health'
        when sf_provider_group is not null
        THEN 'Salesforce'
        when rt_provider_group is not null
        THEN 'Raintree'
        when dh_provider_name is not null 
        THEN 'Definitive Health (provider name)'
    END as provider_group_source
from provider
),

final as (
    select distinct 
        NPI,
        dh_last_name,
        dh_first_name,
        dh_provider_name,
        dh_credential,
        dh_specialty_group,
        dh_specialty,
        dh_role_name,
        dh_age,
        dh_gender,
        dh_primary_practice_location_name,
        dh_primary_practice_group_name,
        provider_group_name,
        dh_address,
        dh_city,
        dh_state,
        dh_zip_code,
        dh_phone,
        dh_latitude,
        dh_longitude,
        provider_group_source
    from cascade_groups
    
    union
    
    select 
        NPI,
        dh_last_name,
        dh_first_name,
        dh_provider_name,
        dh_credential,
        dh_specialty_group,
        dh_specialty,
        dh_role_name,
        dh_age,
        dh_gender,
        dh_primary_practice_location_name,
        dh_primary_practice_group_name,
        provider_group_name,
        dh_address,
        dh_city,
        dh_state,
        dh_zip_code,
        dh_phone,
        dh_latitude,
        dh_longitude,
        provider_group_source
    from missing_member
)

select
    *
from final