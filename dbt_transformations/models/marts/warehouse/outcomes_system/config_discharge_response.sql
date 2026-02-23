{{ config(alias='OUTCOMES_SYSTEM_CONFIG_DISCHARGE_RESPONSE') }}

WITH transform_data AS (
    SELECT  
        EPISODEID,
        CONTROLID,
        VALUE,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('config_discharge_response_vw') }}
)

SELECT * FROM transform_data
