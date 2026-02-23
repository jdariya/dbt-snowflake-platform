{{ config(alias='NICE_TELEPHONY_SYSTEM_CXONE') }}

with agent_performance as (
    select
        total_avg_talk_time,
        inbound_time,
        occupancy,
        percent_refused,
        available_time,
        inbound_avg_talk_time,
        outbound_avg_talk_time,
        total_avg_handle_time,
        unavailable_time,
        total_talk_time,
        working_rate,
        end_date,
        login_time,
        agent_id,
        start_date,
        ROW_NUMBER() over (partition by agent_id, start_date order by end_date desc) as agent_row_num
    from
        {{ ref('nice_agent_performance') }}
),
filtered_agent_performance as (
    select
        total_avg_talk_time,
        inbound_time,
        occupancy,
        percent_refused,
        available_time,
        inbound_avg_talk_time,
        outbound_avg_talk_time,
        total_avg_handle_time,
        unavailable_time,
        total_talk_time,
        working_rate,
        end_date,
        login_time,
        agent_id,
        start_date
    from
        agent_performance
    where
        agent_row_num = 1
),

contact_tag as (
    select
        *,
        ROW_NUMBER() over (partition by contact_id order by id asc) as ct_row_num
    from
        {{ ref('nice_contact_tag') }}
),
filtered_contact_tag as (
    select
        *
    from
        contact_tag
    where
        ct_row_num = 1
)


select
    ih.agent_id,
    ih.contact_id,
    ih.campaign_id,
    ih.skill_id,
    ih.team_id,
    ih.start_date,
    ncam.is_active as campaign_is_active,
    ncam.name as campaign_name,
    nt.name as team_name,
    nt.is_active as team_is_active,
    ns.name as skill_name,
    ns.state_name_acw,
    ns.is_active as skill_is_active,
    ns.max_seconds_acw,
    ns.service_level_goal,
    ns.service_level_threshold,
    na.profile_id,
    na.user_name,
    na.is_active as agent_is_active,
    na.first_name as agent_first_name,
    na.last_name as agent_last_name,
    nap.total_avg_talk_time,
    nap.inbound_time,
    nap.occupancy,
    nap.percent_refused,
    nap.available_time,
    nap.inbound_avg_talk_time,
    nap.outbound_avg_talk_time,
    nap.total_avg_handle_time,
    nap.unavailable_time,
    nap.total_talk_time,
    nap.working_rate,
    nap.end_date as agent_performance_end_date,
    nap.login_time,
    nc.abandoned,
    nc.abandon_seconds,
    nc.acw_seconds,
    nc.agent_seconds,
    nc.callback_time,
    nc.conference_seconds,
    nc.date_a_c_w_warehoused,
    nc.date_contact_warehoused,
    nc.disposition_notes,
    nc.end_reason,
    nc.first_name as contact_first_name,
    nc.from_address,
    nc.high_proficiency,
    nc.hold_count,
    nc.hold_seconds,
    nc.in_queue_seconds,
    nc.is_active as contact_is_active,
    nc.is_analytics_processed,
    nc.is_logged,
    nc.is_outbound,
    nc.is_refused,
    nc.is_short_abandon,
    nc.is_takeover,
    nc.is_warehoused,
    nc.last_name as contact_last_name,
    nc.last_update_time,
    nc.low_proficiency,
    nc.master_contact_id,
    nc.media_type_id,
    nc.media_type_name,
    nc.point_of_contact_id,
    nc.point_of_contact_name,
    nc.post_queue_seconds,
    nc.pre_queue_seconds,
    nc.primary_disposition_id,
    nc.refuse_reason,
    nc.refuse_time,
    nc.release_seconds,
    nc.routing_attribute,
    nc.routing_time,
    nc.secondary_disposition_id,
    nc.service_level_flag,
    nc.start_date as contact_start_date,
    nc.state_id,
    nc.state_name,
    nc.total_duration_seconds,
    nc.to_address,
    nc.transfer_indicator_id,
    nc.transfer_indicator_name,
    nct.id as contact_tag_id,
    nct.name as contact_tag_name,
    nsd.disposition_id,
    nd.name as disposition_name
from
    {{ ref('nice_interaction_history') }} ih
left join
    {{ ref('nice_campaign') }} ncam
    on
        ih.campaign_id = ncam.id
left join
    {{ ref('nice_skill') }} ns
    on
        ih.skill_id = ns.id
left join
    {{ ref('nice_team') }} nt
    on
        ih.team_id = nt.id
left join
    {{ ref('nice_agent') }} na
    on
        ih.agent_id = na.id
left join
    filtered_agent_performance nap
    on
        ih.agent_id = nap.agent_id
    and
        ih.start_date = nap.start_date
left join
    {{ ref('nice_agent_skill') }} nas
    on
        ih.agent_id = nas.agent_id
    and
        ih.campaign_id = nas.campaign_id
    and
        ih.skill_id = nas.skill_id
    and
        ih.team_id = nas.team_id
left join
    {{ ref('nice_contact') }} nc
    on
    ih.contact_id = nc.id
left join
    filtered_contact_tag nct
    on
        ih.contact_id = nct.contact_id
left join
    {{ ref('nice_skill_disposition') }} nsd
    on
        ih.skill_id = nsd.skill_id
    and
        nc.primary_disposition_id = nsd.disposition_id
left join
    {{ ref('nice_disposition') }} nd
    on
        nsd.disposition_id = nd.id
    and
        nc.primary_disposition_id = nd.id
where
    nt.name in ('PEC', 'PEC Admin', 'PEC Training')
and
    nct.name like 'PEC%'
and
    nd.name like 'PEC%'
and
    ncam.name not in ('SMS Campaign', 'Pediatrics', 'Spanish', 'Virtual Front Desk', 'Centralized Scheduling', 'Billing', 'Patient Experience', 'PEC Training')