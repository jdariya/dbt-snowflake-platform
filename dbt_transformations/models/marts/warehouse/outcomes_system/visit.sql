{{ config(alias='OUTCOMES_SYSTEM_VISIT') }}

WITH transform_data AS (
    SELECT  
        ID,
        EPISODEID,
        CLINICIANTYPEID,
        VISITDATE,
        MINUTESSPENT,
        CREATIONTIME,
        REVENUE,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('visit_vw') }}
)

SELECT * FROM transform_data
