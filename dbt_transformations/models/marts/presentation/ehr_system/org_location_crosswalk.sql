{{ config(alias='ORG_LOCATION_CROSSWALK') }}

select
FIRST_VALUE(loc.Code) OVER (
    PARTITION BY loc1.DEPARTMENT_CODE 
    ORDER BY 
      CASE WHEN loc1.override_location_code IS NULL THEN 0 ELSE 1 END,
      CASE WHEN apt1.OPEN_DATE IS NULL THEN loc1.golive_date ELSE apt1.Open_Date END DESC
  ) AS ParentRTLocID,
 Count(loc.Code) over (Partition by loc1.DEPARTMENT_CODE Order by loc1.Department_Code) as COUNT_RT_CODE_IN_COST_CENTER
,wd_org.NAME as Org_Report_Name
,loc1.Accounting_Code
,loc1.Department_Code as Cost_Center
,loc.Code as RT_Loc_ID
,loc1.override_location_code
,loc.name as Raintree_Name    
,loc_setup.billing_name
,loc_setup.statement_name
,loc.NPI
,loc.TAX_ID
,loc1.territory
,loc1.region
,loc1.is_advanced_behavior_analysis
,loc1.is_early_intervention
,case when adap_lvl.PLANNING_SYSTEM_SERVICE_LINE = 'Schools' then TRUE else False end as IS_SCHOOLS
,case when loc1.department_code is not null and UPPER(loc1.territory) ilike '%PEDS' then TRUE else False end as IS_PEDIATRICS
,case when loc1.override_location_code is null and  loc.name not ilike '%Satellite%' and  loc.name not ilike '%School%' then True else False End as Is_Primary_Location 
,case when loc1.override_location_code is not null OR  loc.name ilike '%Satellite%' OR  loc.name ilike '%School%' then True else False End as Is_Child_Location 
,loc.state_code as STATE
,loc.city
,loc.zip
,loc.address

,case when apt1.OPEN_DATE is null then loc1.golive_date else apt1.Open_Date END as DETAIL_EFFECTIVE_FROM_DATE


,case 
    when loc.EFFECTIVE_TO_DATE is null and close.end_date is null then '9999-12-31' 
    when loc.EFFECTIVE_TO_DATE is null and close.end_date is not null then cast(close.end_date as date)
    else loc.effective_to_date 
end as DETAIL_EFFECTIVE_TO_DATE

,apt.OPEN_DATE as ROLLUP_EFFECTIVE_FROM_DATE
,max(DETAIL_EFFECTIVE_TO_DATE) over (Partition by loc1.department_code) ROLLUP_EFFECTIVE_TO_DATE

,Case 
    when max(DETAIL_EFFECTIVE_TO_DATE) Over (Partition by loc1.department_code ) = '9999-12-31' then 1 
    else 0
end as ACTIVE_CONCEPT_FLAG

,Case 
    when max(DETAIL_EFFECTIVE_TO_DATE) Over (Partition by loc1.department_code ) = '9999-12-31' then TRUE 
    else FALSE
end as ACTIVE_CONCEPT_STATUS

,Case 
    when loc.EFFECTIVE_TO_DATE is null and close.end_date is null then 1 
    when loc.EFFECTIVE_TO_DATE is null and close.end_date is not null then 0
    else 0
end as ACTIVE_FLAG

,Case 
    when loc.EFFECTIVE_TO_DATE is null and close.end_date is null then TRUE
    when loc.EFFECTIVE_TO_DATE is null and close.end_date is not null then FALSE
    else FALSE
end as ACTIVE_STATUS

,REPLACE(adap_lvl.PLANNING_SYSTEM_ACQUISITION_TYPE, '_', ' ') as PLANNING_SYSTEM_ACQUISITION_TYPE
,REPLACE(adap_lvl.PLANNING_SYSTEM_ACTIVE_COHORT_TYPE, '_', ' ') as PLANNING_SYSTEM_ACTIVE_COHORT_TYPE
,REPLACE(adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE, '_', ' ') as PLANNING_SYSTEM_BROAD_COHORT_TYPE
,REPLACE(adap_lvl.PLANNING_SYSTEM_NARROW_COHORT_TYPE, '_', ' ') as PLANNING_SYSTEM_NARROW_COHORT_TYPE
,adap_lvl.PLANNING_SYSTEM_SERVICE_LINE

,Case when adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE in ('De Novos','Denovos') then DETAIL_EFFECTIVE_FROM_DATE End as DETAIL_DE_NOVO_START_DATE
,Case when adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE in ('De Novos','Denovos') then DATEADD(MONTH, 12, DATEFROMPARTS(YEAR(DETAIL_EFFECTIVE_FROM_DATE), MONTH(DETAIL_EFFECTIVE_FROM_DATE), 1)) End as DETAIL_DE_NOVO_END_DATE

,Case when adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE in ('De Novos','Denovos') then min(DETAIL_EFFECTIVE_FROM_DATE) over (Partition by loc1.department_code) End as ROLLUP_DE_NOVO_START_DATE
,Case when adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE in ('De Novos','Denovos') then DATEADD(Day,-1,min(DETAIL_DE_NOVO_END_DATE) over (Partition by loc1.department_code)) End as ROLLUP_DE_NOVO_END_DATE



,Case 
    when adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE in ('De Novos','Denovos') then DATEADD(Day,1,ROLLUP_DE_NOVO_END_DATE) 
    when (adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE = 'Acquisitions' and datediff(month, apt.OPEN_DATE, getdate())>=12) then apt.OPEN_DATE
    when adap_lvl.PLANNING_SYSTEM_SERVICE_LINE = 'Schools' then null
    else ROLLUP_EFFECTIVE_FROM_DATE
End as ROLLUP_ROLLING_SS_START_DATE


,Case when (ROLLUP_ROLLING_SS_START_DATE is not null and adap_lvl.PLANNING_SYSTEM_SERVICE_LINE <> 'Schools') then ROLLUP_EFFECTIVE_TO_DATE End as ROLLUP_ROLLING_SS_END_DATE


,Case 
    when (adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE = 'Acquisitions' 
        and datediff(month, apt.OPEN_DATE, getdate())<12) then 0 
    when datediff(month, apt.OPEN_DATE, getdate())<12 then 0
    when adap_lvl.PLANNING_SYSTEM_SERVICE_LINE = 'Schools' then 0
    when getdate() between ROLLUP_ROLLING_SS_START_DATE and ROLLUP_ROLLING_SS_END_DATE then 1 
    
    else 0 end as CURRENT_ROLLING_SS_FLAG
,Case 
    when (adap_lvl.PLANNING_SYSTEM_BROAD_COHORT_TYPE = 'Acquisitions' 
        and datediff(month, apt.OPEN_DATE, getdate())<12) then FALSE 
    when datediff(month, apt.OPEN_DATE, getdate())<12 then FALSE
    when adap_lvl.PLANNING_SYSTEM_SERVICE_LINE = 'Schools' then FALSE
    when getdate() between ROLLUP_ROLLING_SS_START_DATE and ROLLUP_ROLLING_SS_END_DATE then TRUE 
    
    else FALSE end as CURRENT_ROLLING_SS_STATUS

,CASE 
  WHEN ROLLUP_EFFECTIVE_FROM_DATE < DATEADD(YEAR, -2, DATEFROMPARTS(YEAR(GETDATE()), 1, 1)) 
       AND ACTIVE_CONCEPT_FLAG = 1 THEN ROLLUP_EFFECTIVE_FROM_DATE 
  WHEN adap_lvl.PLANNING_SYSTEM_SERVICE_LINE = 'Schools' THEN NULL
END AS ROLLUP_STATIC_SS_START_DATE

,CASE 
  WHEN ROLLUP_EFFECTIVE_FROM_DATE < DATEADD(YEAR, -2, DATEFROMPARTS(YEAR(GETDATE()), 1, 1)) 
       AND ACTIVE_CONCEPT_FLAG = 1 THEN DATEADD(YEAR, 0, DATEFROMPARTS(YEAR(GETDATE()), 12, 31)) 
  WHEN adap_lvl.PLANNING_SYSTEM_SERVICE_LINE = 'Schools' THEN NULL
END AS ROLLUP_STATIC_SS_END_DATE

,CASE WHEN GETDATE() BETWEEN ROLLUP_STATIC_SS_START_DATE AND ROLLUP_STATIC_SS_END_DATE THEN 1 
  ELSE 0 
END AS CURRENT_STATIC_SS_FLAG

,CASE WHEN GETDATE() BETWEEN ROLLUP_STATIC_SS_START_DATE AND ROLLUP_STATIC_SS_END_DATE THEN TRUE 
  ELSE FALSE 
END AS CURRENT_STATIC_SS_STATUS

from {{ref('rtp_dm_location')}} loc

 /*RT joins*/
 Left join {{ref('rtp_dm_location_i00255')}} as loc1 on loc1.code = loc.code
 left join {{ref('rtp_dm_location_category')}}  as loc_cat on loc_cat.code = loc.category_code
 left join {{ref('rtp_dm_location')}} as loc2 on loc2.code = loc1.override_location_code
 left join {{ref('rtp_dm_location_setup')}} as loc_setup on loc_setup.code = loc1.code

 /*Rollup Open Date - first check in/out appointment associated with the cost center */
 left join (select 
LOC1.DEPARTMENT_CODE,
min(cast(a.datetime as date)) as OPEN_DATE
from {{ref('rtp_ft_appointment')}} a

Left join {{ref('rtp_dm_location_i00255')}} as loc1 on loc1.code = a.LOCATION_CODE

where 1=1 
and a.status_code is not null
and a.history_action in ('CHECK IN', 'CHECK OUT')

Group By

LOC1.DEPARTMENT_CODE) as apt on apt.department_code = loc1.department_code

/*Detail Open Date - first check in/outr appointment associated with the RT Location Code */
 left join (select 
a.LOCATION_CODE,
min(cast(a.datetime as date)) as OPEN_DATE
from {{ref('rtp_ft_appointment')}} a

where 1=1 
and a.status_code is not null
and a.history_action in ('CHECK IN', 'CHECK OUT')

Group By

a.LOCATION_CODE) as apt1 on apt1.location_code = loc1.code

/*Join to Integrations Excel Data for location closure dates*/
left join {{ref('office_name_all_location_data')}} close on close.rt_loc_code = loc.code

/*Workday joins*/
left join {{ref('wd_organization')}} wd_org on wd_org.organization_code = loc1.department_code

/*Adaptive joins*/
left join (SELECT
    adap_lvl.level_code AS code,
    MAX(CASE WHEN adap_lvl.Attribute_Name = 'Acquisitions' THEN adap_lvl.attribute_value_name END) AS PLANNING_SYSTEM_ACQUISITION_TYPE,
    MAX(CASE WHEN adap_lvl.Attribute_Name = 'Active Cohort' THEN adap_lvl.attribute_value_name END) AS PLANNING_SYSTEM_ACTIVE_COHORT_TYPE,
    MAX(CASE WHEN adap_lvl.Attribute_Name = 'Broad Cohort' THEN adap_lvl.attribute_value_name END) AS PLANNING_SYSTEM_BROAD_COHORT_TYPE,
    MAX(CASE WHEN adap_lvl.Attribute_Name = 'Narrow Cohort' THEN adap_lvl.attribute_value_name END) AS PLANNING_SYSTEM_NARROW_COHORT_TYPE,
    MAX(CASE WHEN adap_lvl.Attribute_Name = 'Service Line' THEN adap_lvl.attribute_value_name END) AS PLANNING_SYSTEM_SERVICE_LINE



from {{ ref('level_map_vw') }} adap_lvl 

where 1=1
and adap_lvl.attribute_name in ('Acquisitions', 'Active Cohort', 'Broad Cohort', 'Narrow Cohort', 'Service Line')


GROUP BY
    adap_lvl.level_code) adap_lvl on adap_lvl.code = loc1.department_code


 Where 1=1 
 and loc1.DEPARTMENT_CODE is not null
 
 

 Order by 
state, wd_org.name asc