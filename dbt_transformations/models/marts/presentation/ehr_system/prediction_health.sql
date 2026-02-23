{{ config(alias ='prediction_health') }}

WITH activities as (
    SELECT
        id || '; ' || guid || '; ' || row_number as activity_id,
        REGEXP_SUBSTR(charge_description, '\\((\\d+)\\)', 1, 1, 'e', 1) as cptCode,
        charge_description as cptDescription,
        minutes,
        activity as activity_name,
        'N/A' as texts,
        row_number as activity_order
    FROM
        {{ ref('rtp_ft_timebased_activity') }}
        where charge_description IS NOT NULL
),

all_visits as (
    SELECT
        vis.note_type || '; ' || vis.template_code as typesSecondary,
        CASE
            WHEN vis.sign_datetime IS NULL THEN FALSE
            ELSE TRUE
        END as signed,
        lk.appointment_guid,
        vis.guid,
        vis.create_datetime,
        ROW_NUMBER() OVER (PARTITION BY vis.guid ORDER BY vis.create_datetime DESC) as rn,
        vis.sign_datetime as signoff_time,
        vis.sign_user_code as signoff_providerID,
        CASE
            WHEN vis.sign_datetime IS NOT NULL THEN 'Signed Off'
            ELSE NULL
        END as signoff_type
    FROM
        {{ ref('rtp_ft_visit') }} vis
    LEFT JOIN 
        {{ ref('rtp_lk_appointment_visit') }} lk
    ON vis.guid = lk.visit_guid
),
visit as (
    SELECT
        typesSecondary,
        signed,
        signoff_time,
        signoff_providerID,
        signoff_type,
        appointment_guid,
        guid
    FROM
        all_visits
    WHERE
        rn = 1
),

appointment_type AS (
    SELECT
        name,
        code
    FROM 
        {{ ref('rtp_dm_appointment_type') }}
),

encounter AS (
    SELECT
        guid as encounter_id,
        datetime as scheduledTime,
        length as scheduledDuration,
        CASE
            WHEN status_code IN ('I', 'O') THEN TRUE
            ELSE FALSE
        END as attended,
        check_in_datetime as checkInTime,
        check_out_datetime as checkOutTime,
        type_code,
        status_code,
        patient_code,
        case_number,
        location_code,
        provider_code,
        referral_code
    FROM 
        {{ ref('rtp_ft_appointment') }}
    WHERE
        is_history_record = FALSE
),

patient as (
    SELECT
        code as patient_id,
        code as mrn,
        first_name as firstName,
        middle_name as middleName,
        last_name as lastName,
        name as fullName,
        sex_code as sex,
        sex_code as genderIdentity,
        birth_date as dateOfBirth
    FROM
        {{ ref('rtp_dm_patient') }}
),

episode_of_care as (
    SELECT
        guid as episodeOfCare_id,
        description,
        patient_code,
        number
    FROM
        {{ ref('rtp_ft_case') }}
),

clinic as (
    SELECT
        loc1.code as clinic_id,
        loc1.name as clinic_name,
        loc2.territory as groupName,
        loc1.address as streetAddress,
        loc1.city,
        loc1.state_code as state,
        loc1.zip
    FROM
        {{ ref('rtp_dm_location') }} loc1
    LEFT JOIN
        {{ ref('rtp_dm_location_i00255') }} loc2
    ON loc1.code = loc2.code
),

provider as (
    SELECT
        pro.code as provider_id,
        us.description as role,
        pro.first_name as provider_firstName,
        pro.middle_name as provider_middleName,
        pro.last_name as provider_lastName,
        pro.name as provider_fullName,
        pro.credentials as certification,
        CASE
            WHEN us.is_disabled THEN 'Inactive'
            ELSE 'Active'
        END as provider_status,
        pro.npi as provider_nationalIDNumber,
        pro.license_3 as provider_stateLicenseNumber,
        us.email as provider_email
    FROM
        {{ ref('rtp_dm_provider') }} pro
    LEFT JOIN
        {{ ref('rtp_dm_user') }} us
    ON pro.code = us.code
),

referring_provider as (
    SELECT
        code as ref_id,
        first_name as ref_firstName,
        middle_name as ref_middleName,
        last_name as ref_lastName,
        name as ref_fullName,
        credentials as ref_certification,
        npi as ref_nationalIDNumber,
        license_1 as ref_stateLicenseNumber
    FROM
        {{ ref('rtp_dm_referral') }}
),

payors as (
    SELECT
        ins1.guid as payors_id,
        ins1.subscriber_id as memberID,
        ins2.name as payerName,
        ins2.financial_class_code as type,
        DENSE_RANK() OVER(PARTITION BY patient_code ORDER BY bill_code ASC) as payor_order,
        ins1.patient_code
    FROM
        {{ ref('rtp_ft_patient_insurance') }} ins1
    LEFT JOIN
        {{ ref('rtp_dm_insurance') }} ins2
    ON ins1.insurance_code = ins2.code
),

new_ledger as (
    SELECT
        ledger_item_guid as charges_id,
        visit_guid
    FROM
        {{ ref('rtp_ft_ledger_new') }}
    WHERE
        entry_code = 'C' AND is_virtual_charge = FALSE
),
charges as (
    SELECT
        new.charges_id,
        charge1.cpt_code as cptCode,
        charge2.name as cptDescription,
        charge1.charge_modifier_1_code || ';' || charge1.charge_modifier_2_code || ';' || charge1.charge_modifier_3_code || ';' || charge1.charge_modifier_4_code || ';' || charge1.charge_modifier_5_code || ';' || charge1.charge_modifier_6_code as modifiers,
        charge1.units,
        new.visit_guid
    FROM
        new_ledger new
    INNER JOIN
        {{ ref('rtp_ft_ledger_charge') }} charge1
    ON charge1.guid = new.charges_id
    LEFT JOIN
        {{ ref('rtp_dm_charge') }} charge2
    ON charge1.code = charge2.code
),

results as (
    SELECT
        app.encounter_id,
        app.scheduledTime,
        app.scheduledDuration,
        app.attended,
        app.checkInTime,
        app.checkOutTime,
        stat.name as appointment_status,
        type.name as appointment_type,
        vis.typesSecondary,
        vis.signed,
        pat.patient_id,
        pat.mrn,
        pat.firstName,
        pat.middleName,
        pat.lastName,
        pat.fullName,
        pat.sex,
        pat.genderIdentity,
        pat.dateOfBirth,
        ep.episodeOfCare_id,
        ep.description,
        cl.clinic_id,
        cl.clinic_name,
        cl.groupName,
        cl.streetAddress,
        cl.city,
        cl.state,
        cl.zip,
        pro.provider_id,
        pro.role,
        pro.provider_firstName,
        pro.provider_middleName,
        pro.provider_lastName,
        pro.provider_fullName,
        pro.certification,
        pro.provider_status,
        pro.provider_nationalIDNumber,
        pro.provider_stateLicenseNumber,
        pro.provider_email,
        vis.signoff_time,
        vis.signoff_providerID,
        vis.signoff_type,
        pay.payors_id,
        pay.memberID,
        pay.payerName,
        pay.type as payor_type,
        pay.payor_order,
        charge.charges_id,
        charge.cptCode,
        charge.cptDescription,
        charge.modifiers,
        charge.units
    FROM
        encounter app
    LEFT JOIN
        {{ ref('rtp_dm_appointment_status') }} stat 
    ON app.status_code = stat.code
    LEFT JOIN
        appointment_type type
    ON app.type_code = type.code
    LEFT JOIN
        visit vis
    ON app.encounter_id = vis.appointment_guid
    LEFT JOIN
        patient pat
    ON app.patient_code = pat.mrn
    LEFT JOIN
        episode_of_care ep
    ON pat.patient_id = ep.patient_code AND app.case_number = ep.number
    LEFT JOIN
        clinic cl
    ON app.location_code = cl.clinic_id
    LEFT JOIN
        provider pro
    ON app.provider_code = pro.provider_id
    LEFT JOIN
        referring_provider ref
    ON app.referral_code = ref.ref_id
    LEFT JOIN
        payors pay
    ON pay.patient_code = pat.patient_id
    LEFT JOIN
        charges charge
    ON charge.visit_guid = vis.guid
)

SELECT
    *
from
    results