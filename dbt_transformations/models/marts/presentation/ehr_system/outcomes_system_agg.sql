WITH RankedStatuses AS (
    SELECT 
        outcomes_systems.*,
        ROW_NUMBER() OVER (
            PARTITION BY outcomes_systems.patient_code, outcomes_systems.episode_id, outcomes_systems.context 
            ORDER BY outcomes_systems.end_time DESC
        ) AS rn
    FROM 
        {{ref('outcomes_system_latestbackup')}} outcomes_systems
),
main AS (
    SELECT 
        cas.patient_code,
        cas.number AS case_code,
        cas.episode_id,
        outcomes_system.name AS survey_question_category,
        CASE
            WHEN outcomes_system.context = 'Initial' THEN 'Initial'
            WHEN outcomes_system.context = 'Status' AND outcomes_system.rn = 1 THEN 'Status'
            ELSE NULL
        END AS context,
        outcomes_system.question_text,
        outcomes_system.choice_text,
        outcomes_system.score
    FROM 
        RankedStatuses outcomes_system
    JOIN 
        {{ref('case_data')}} cas 
        ON cas.patient_code = outcomes_system.patient_code 
        AND cas.episode_id = outcomes_system.episode_id
)

SELECT * FROM main
WHERE context IS NOT null
