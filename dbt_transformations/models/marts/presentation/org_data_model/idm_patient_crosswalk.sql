{{ config(alias='IDM_PATIENT_CROSSWALK') }}

-- =========
-- 1) Base union from your query + normalization
-- =========
WITH base_union AS (
    SELECT 
        a.Patient_Account_Number       AS Patient_ID,
        SPLIT_PART(a.EXTERNAL_PATIENT_ID, '~', 2)::VARCHAR AS External_Patient_ID,
        a.PATIENT_FIRST_NAME  AS First_Name,
        a.PATIENT_LAST_NAME   AS Last_Name,
        a.patient_last_name||', '||a.patient_first_name   AS Full_Name,
        a.GENDER              AS Gender,
        a.DATE_OF_BIRTH       AS Date_of_Birth,
        a.CITY                AS City,
        a.STATE_OR_PROVINCE   AS State,
        a.POSTAL_CODE         AS Postal_Code,
        a.ADDRESS_STREET_1    AS Address_Line1,
        a.ADDRESS_STREET_2    AS Address_Line2,
        a.EMAIL               AS Email,
        a.MOBILE_PHONE        AS Mobile_Phone,
        a.HOME_PHONE          AS Home_Phone,
        a.PATIENT_CREATED_TIMESTAMP AS Created_Timestamp,
        'PROMPT'              AS Source_System_Id
    FROM {{ ref('dim_patients') }} a
        WHERE a.patient_id <> 'None'

    UNION ALL

    SELECT
        b.CODE                 AS Patient_ID,
        b.LEGACY_SYSTEM_NUMBER AS External_Patient_ID,
        b.FIRST_NAME           AS First_Name,
        b.LAST_NAME            AS Last_Name,
        b.NAME                 AS Full_Name,
        b.SEX_CODE             AS Gender,
        b.BIRTH_DATE           AS Date_of_Birth,
        b.CITY                 AS City,
        b.STATE_CODE           AS State,
        b.ZIP                  AS Postal_Code,
        b.ADDRESS              AS Address_Line1,
        NULL                   AS Address_Line2,
        b.EMAIL                AS Email,
        b.PHONE_CELL_PRIMARY   AS Mobile_Phone,
        b.PHONE_HOME           AS Home_Phone,
        b.CREATE_DATE          AS Created_Timestamp,
        'EHR_SYSTEM'             AS Source_System_Id
    FROM {{ref('rtp_dm_patient')}} b
),
norm AS (
    SELECT
        *,
        LOWER(REGEXP_REPLACE(Last_Name,  '[^a-z]', ''))  AS last_name_n,
        LOWER(REGEXP_REPLACE(First_Name, '[^a-z]', ''))  AS first_name_n,
        TO_DATE(Date_of_Birth)                            AS dob,
        SUBSTR(REGEXP_REPLACE(Postal_Code, '[^0-9]', ''),1,5) AS zip5,
        REGEXP_REPLACE(COALESCE(Mobile_Phone,''), '[^0-9]', '') AS phone_digits
    FROM base_union
),

-- =========
-- 2) TIER 1: exact match on External_Patient_ID (present in both systems)
-- =========
tier1_pairs AS (
    SELECT
        p.Source_System_Id AS p_src, p.Patient_ID AS p_id, p.External_Patient_ID AS xid,
        r.Source_System_Id AS r_src, r.Patient_ID AS r_id
    FROM norm p
    JOIN norm r
      ON p.External_Patient_ID IS NOT NULL
     AND r.Patient_ID IS NOT NULL
     AND p.External_Patient_ID = r.Patient_ID
     AND p.Source_System_Id <> r.Source_System_Id
),
tier1_epid AS (
    -- Assign EPID by external id
    SELECT DISTINCT
        xid
        ,SHA2_HEX(xid) AS enterprise_patient_id,
        'TIER1_EXTERNAL_ID' AS match_method
    FROM tier1_pairs
),
tier1_links AS (
    SELECT
        'PROMPT' AS source_system, p_id AS source_patient_id,
        e.enterprise_patient_id, 'TIER1_EXTERNAL_ID' AS match_method, 1.00 AS confidence
    FROM tier1_pairs t
    JOIN tier1_epid e ON e.xid = t.xid
    WHERE p_src = 'PROMPT'

    UNION ALL
    SELECT
        'EHR_SYSTEM', r_id, e.enterprise_patient_id, 'TIER1_EXTERNAL_ID', 1.00
    FROM tier1_pairs t
    JOIN tier1_epid e ON e.xid = t.xid
    WHERE r_src = 'EHR_SYSTEM'
)
--select * from tier1_links
,
-- =========
-- 3) TIER 2: composite deterministic matches for records not covered by Tier 1
--    Keys: (dob + last + first + zip5) OR (dob + last + phone_digits)
-- =========
unmatched AS (
    SELECT *
    FROM norm n
    LEFT JOIN tier1_links l
      ON l.source_system = n.Source_System_Id
     AND l.source_patient_id = n.Patient_ID
    WHERE l.enterprise_patient_id IS NULL
),
u_prompt AS (
    SELECT * FROM unmatched WHERE Source_System_Id = 'PROMPT'
),
u_rt AS (
    SELECT * FROM unmatched WHERE Source_System_Id = 'EHR_SYSTEM'
),

-- 3a) strict composite: DOB + last + first + ZIP5
pairs_zip AS (
    SELECT
        p.Patient_ID AS p_id,
        r.Patient_ID AS r_id,
        SHA2_HEX('Z|'||TO_VARCHAR(p.dob)||'|'||p.last_name_n||'|'||p.first_name_n||'|'||COALESCE(p.zip5,'')) AS grp_key
    FROM u_prompt p
    JOIN u_rt r
      ON r.dob = p.dob
     AND r.last_name_n = p.last_name_n
     AND r.first_name_n = p.first_name_n
     AND COALESCE(r.zip5,'') = COALESCE(p.zip5,'')
),

-- 3b) alternate composite: DOB + last + phone_digits (handles ZIP gaps)
pairs_phone AS (
    SELECT
        p.Patient_ID AS p_id,
        r.Patient_ID AS r_id,
        SHA2_HEX('P|'||TO_VARCHAR(p.dob)||'|'||p.last_name_n||'|'||COALESCE(p.phone_digits,'')) AS grp_key
    FROM u_prompt p
    JOIN u_rt r
      ON r.dob = p.dob
     AND r.last_name_n = p.last_name_n
     AND COALESCE(r.phone_digits,'') = COALESCE(p.phone_digits,'')
),

tier2_pairs AS (
    SELECT * FROM pairs_zip
    UNION ALL
    SELECT * FROM pairs_phone
),
tier2_links AS (
    SELECT 'PROMPT' AS source_system, p_id AS source_patient_id,
           grp_key AS enterprise_patient_id, 'TIER2_COMPOSITE' AS match_method, 0.98 AS confidence
    FROM tier2_pairs
    UNION ALL
    SELECT 'EHR_SYSTEM', r_id, grp_key, 'TIER2_COMPOSITE', 0.98
    FROM tier2_pairs
),

-- =========
-- 4) Fallback EPIDs for anything still unmatched
-- =========
all_links AS (
    SELECT * FROM tier1_links
    UNION ALL
    SELECT * FROM tier2_links
),
still_unlinked AS (
    SELECT n.*
    FROM norm n
    LEFT JOIN all_links l
      ON l.source_system = n.Source_System_Id
     AND l.source_patient_id = n.Patient_ID
    WHERE l.enterprise_patient_id IS NULL
),
fallback_links AS (
    SELECT
        Source_System_Id AS source_system,
        Patient_ID       AS source_patient_id,
        -- create a unique EPID per remaining record
        SHA2_HEX('F|'||Source_System_Id||'|'||Patient_ID) AS enterprise_patient_id,
        'FALLBACK_SINGLETON' AS match_method,
        0.50 AS confidence
    FROM still_unlinked
),

links AS (
    SELECT * FROM all_links
    UNION ALL
    SELECT * FROM fallback_links
),

-- =========
-- 5) Golden record survivorship
--    Rule: Prefer PROMPT non-null; otherwise take most recent non-null.
-- =========
ranked AS (
    SELECT
        l.enterprise_patient_id,
        n.*,
        -- one rank per attribute pattern (example for Email & Mobile; repeat as needed)
        ROW_NUMBER() OVER (
            PARTITION BY l.enterprise_patient_id
            ORDER BY CASE WHEN n.Source_System_Id='PROMPT' AND n.Email IS NOT NULL THEN 0 ELSE 1 END,
                     n.Created_Timestamp DESC
        ) AS rn_email_sel,

        ROW_NUMBER() OVER (
            PARTITION BY l.enterprise_patient_id
            ORDER BY CASE WHEN n.Source_System_Id='PROMPT' AND n.Mobile_Phone IS NOT NULL THEN 0 ELSE 1 END,
                     n.Created_Timestamp DESC
        ) AS rn_mobile_sel
    FROM links l
    JOIN norm n
      ON n.Source_System_Id = l.source_system
     AND n.Patient_ID       = l.source_patient_id
)

-- =========
-- 6) Final GOLDEN view (one row per EPID)
-- =========
SELECT
    enterprise_patient_id                                       AS EPID,

    /* Identity / core */
    MIN(dob)                                                    AS Date_of_Birth,   -- assuming consistent across matches

    /* Survivorship examples: prefer PROMPT non-null else most recent */
    COALESCE(
        MAX(CASE WHEN rn_email_sel  = 1 THEN Email        END),
        MAX(Email)
    ) AS Email,

    COALESCE(
        MAX(CASE WHEN rn_mobile_sel = 1 THEN Mobile_Phone END),
        MAX(Mobile_Phone)
    ) AS Mobile_Phone,

    /* Simple coalesce for other attributes; you can repeat rank technique if you want per-field priority */
    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN First_Name END),
        MAX(First_Name)
    ) AS First_Name,

    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN Last_Name END),
        MAX(Last_Name)
    ) AS Last_Name,

    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN Full_Name END),
        MAX(Full_Name)
    ) AS Full_Name,

    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN Gender END),
        MAX(Gender)
    ) AS Gender,

    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN City END),
        MAX(City)
    ) AS City,

    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN State END),
        MAX(State)
    ) AS State,

    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN Postal_Code END),
        MAX(Postal_Code)
    ) AS Postal_Code,

    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN Address_Line1 END),
        MAX(Address_Line1)
    ) AS Address_Line1,

    COALESCE(
        MAX(CASE WHEN Source_System_Id='PROMPT' THEN Address_Line2 END),
        MAX(Address_Line2)
    ) AS Address_Line2,

    /* lineage / audit */
    MAX(Created_Timestamp)                                      AS Last_Seen_Timestamp,
    ARRAY_AGG(DISTINCT Source_System_Id)                        AS Source_Systems,
FROM ranked
GROUP BY enterprise_patient_id