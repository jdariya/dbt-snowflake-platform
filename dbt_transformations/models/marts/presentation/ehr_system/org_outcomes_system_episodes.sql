WITH org_outcomes_system_episodes AS (
    SELECT
        CAST(COALESCE(case_index, '*UNKNOWN*') AS VARCHAR(11)) AS CaseIndex,
        CAST(episode_id AS VARCHAR(80)) AS EpisodeID,
        MAX(CAST(assessment_section AS VARCHAR(80))) AS AssessmentSection,
        MAX(CAST(patient AS VARCHAR(20))) AS PatNumber,
        MAX(goal) AS Goal,
        MAX(CASE report_type WHEN 'Intake' THEN score END) AS IntakeScore,
        MAX(CASE WHEN latest > 0 AND report_type <> 'Intake' THEN score END) AS LatestStatusScore
        , MIN(survey_started) as EarliestStartDatetime 
        , MAX (survey_completed) as LatestEndDatetime
    FROM
       {{ ref('org_outcomes_system_export') }} 
    Group by CaseIndex, EpisodeID
)


SELECT 
    *
FROM
    org_outcomes_system_episodes