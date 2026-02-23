SELECT prov.code AS ProviderCode, prov.first_name AS ProviderFirst, prov.last_name AS ProviderLast,
    prov.middle_name AS ProviderMiddleInitial, prov.name AS ProviderName, prov.npi AS ProviderIndividualNPI,
    usr.email AS ProviderEmail, usr.is_disabled AS ProviderDisabled, prov.effective_to_date AS ProviderEffectiveTo,
    loc.code AS LocationCode, loc.name AS LocationName, loca.region AS LocationRegion,
    loca.territory AS LocationTerritory, loca.area AS LocationArea
FROM {{ref('rtp_dm_provider')}} AS prov
JOIN {{ref('rtp_dm_user')}} AS usr ON usr.code = prov.code
LEFT JOIN (
    SELECT DISTINCT provByLoc.provider_code,
        NVL(FIRST_VALUE(IFF(provByLoc.SchedVisitsIn30 = 0,NULL,provByLoc.location_code)) OVER (PARTITION BY provByLoc.provider_code ORDER BY provByLoc.SchedVisitsIn30 DESC),
        FIRST_VALUE(IFF(provByLoc.SchedVisits = 0,NULL,provByLoc.location_code)) OVER (PARTITION BY provByLoc.provider_code ORDER BY provByLoc.SchedVisits DESC)) AS LocCode
    FROM (
    SELECT sched.provider_code, sched.location_code, COUNT(sched.guid) AS SchedVisits,
        COUNT(DISTINCT CASE WHEN sched.datetime::date >= DATEADD(DAY,-30,CURRENT_DATE()) THEN sched.guid END) AS SchedVisitsIn30
    FROM {{ref('rtp_ft_appointment')}} AS sched
    WHERE NVL(sched.status_code,'') IN ('I','O','') AND sched.is_history_record = FALSE
    GROUP BY sched.provider_code, sched.location_code
    ) AS provByLoc
) AS provPrimaryLoc ON provPrimaryLoc.provider_code = prov.code
LEFT JOIN {{ref('rtp_dm_location')}} AS loc ON provPrimaryLoc.LocCode = loc.code
LEFT JOIN {{ref('rtp_dm_location_i00255')}} AS loca ON loca.code = loc.code
WHERE LEFT(prov.code,1) != '-'
ORDER BY prov.name, prov.code