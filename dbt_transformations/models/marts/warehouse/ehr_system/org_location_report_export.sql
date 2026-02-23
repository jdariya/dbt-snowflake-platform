WITH transform_data AS (
    SELECT
        loc.code AS location_code,
        loc.name AS location_name,
        ioo.accounting_code AS accounting_code,
        ioo.accounting_name AS accounting_name,
        ioo.department_code AS department_code,
        loc.address AS location_address,
        loc.city AS location_city,
        loc.state_code AS location_state,
        loc.zip AS location_zip,
        ioo.territory AS location_territory,
        ioo.region AS location_region,
        ioo.area AS location_area,
        loc.tax_id AS location_tax_id,
        loc.npi AS location_npi,
        ioo.golive_date AS go_live_date,
        loc.effective_to_date AS effective_to,
        setup.billing_name AS location_billing_name,
        setup.statement_name AS location_statement_name,
        CASE 
            WHEN IFNULL(ioo.accounting_code,'') = '' THEN '' 
            ELSE CONCAT(ioo.accounting_code,'-',ioo.department_code ) 
        END AS great_plains_id
    FROM
        {{ ref('rtp_dm_location') }} loc 
    LEFT JOIN 
        {{ ref('rtp_dm_location_setup') }} setup ON loc.CODE = setup.CODE 
    LEFT JOIN 
        {{ ref('rtp_dm_location_i00255') }} ioo ON loc.CODE = ioo.code
)

SELECT
    *
FROM
    transform_data