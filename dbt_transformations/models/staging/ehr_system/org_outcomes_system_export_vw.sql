WITH latest_outcomes_system_record AS (
    SELECT
        patient_code,
        case_number,
        episode_id,
        MAX(survey_complete_datetime) as latest
    FROM
        {{ref("rtp_ft_outcomes_system")}}
    WHERE
        report_type!='Discharge'
    GROUP BY 
        patient_code,
        case_number,
        episode_id
),

goal_outcomes_system_score AS (
    SELECT 
        guid,
        MAX(ROW_NUMBER) AS last_row_number
    FROM
        {{ref("rtp_ft_outcomes_system_score_summaries")}}
    GROUP BY
        guid
),

goal_scores AS (
    SELECT
        f.guid,
        f.patient_code,
        f.location_code,
        f.case_number,
        f.episode_id,
        f.report_type,
        intake_scoring.status AS outcomes_system_initial,
        goal_scoring.status AS goal,
        latest_scoring.status AS latest,
        f.minimally_clinically_important_improvement
    FROM
        {{ref("rtp_ft_outcomes_system")}} f
    INNER JOIN latest_outcomes_system_record l ON (f.survey_complete_datetime=l.latest AND f.patient_code=l.patient_code AND f.case_number=l.case_number AND f.episode_id=l.episode_id)
    LEFT OUTER JOIN {{ref("rtp_ft_outcomes_system_score_summaries")}} intake_scoring ON f.score_summaries_1_guid=intake_scoring.guid AND intake_scoring.row_number=0
    LEFT OUTER JOIN goal_outcomes_system_score goal_scoring_order ON f.score_summaries_1_guid=goal_scoring_order.guid
    LEFT OUTER JOIN {{ref("rtp_ft_outcomes_system_score_summaries")}} goal_scoring ON f.score_summaries_1_guid=goal_scoring.guid AND goal_scoring.row_number=goal_scoring_order.last_row_number
    LEFT OUTER JOIN {{ref("rtp_ft_outcomes_system_score_summaries")}} latest_scoring ON f.score_summaries_1_guid=latest_scoring.guid AND latest_scoring.row_number=goal_scoring_order.last_row_number-1 AND latest_scoring.title != 'Intake Score'
),

latest_score AS (
    SELECT
        *
    FROM
        goal_scores
),

summaries_unfiltered AS (
    SELECT
        guid AS tab,
        MAX(row_number) AS selected_row
    FROM
        {{ref("rtp_ft_outcomes_system_score_summaries")}}
    WHERE
        title NOT IN ('Goal')
    GROUP BY
        guid
),

summaries AS (
    SELECT
        summ.row_number,
        CAST(summ.status AS INTEGER) AS score,
        CAST(summ.guid AS STRING) AS tab
    FROM
        {{ref("rtp_ft_outcomes_system_score_summaries")}} summ
    INNER JOIN
        summaries_unfiltered su ON summ.guid = su.tab AND summ.row_number = su.selected_row
),

casefile AS (
    SELECT
        guid AS case_index,
        patient_code,
        number
    FROM
        {{ref("rtp_ft_case")}}
),

outcomes_system AS (
    SELECT
        case_number,
        CAST(id AS INTEGER) AS id,
        CAST(assessment_1_caption AS STRING) AS assessment_section,
        CAST(patient_code AS STRING) AS patient,
        CAST(score_summaries_1_guid AS STRING) AS tab,
        CAST(guid AS STRING) AS outcomes_system_index,
        CAST(episode_id AS STRING) AS episode_id,
        CAST(report_id AS INTEGER) AS report_id,
        CAST(survey_start_datetime AS TIMESTAMP) AS survey_started,
        CAST(survey_complete_datetime AS TIMESTAMP) AS survey_completed,
        CAST(report_type AS STRING) AS report_type,
        CAST(minimally_clinically_important_improvement AS INTEGER) AS mcii,
        CAST(minimal_detectable_change AS INTEGER) AS mdc,
        CAST(episode_duration AS INTEGER) AS episode_duration,
        CAST(physical_score_change AS INTEGER) AS physicalfschange,
        CAST(risk_adjusted_statistical_score AS INTEGER) AS riskadjoutcomes_system,
        CAST(visits_per_episode AS INTEGER) AS visits_per_episode,
        CAST(discharge_score AS INTEGER) AS dischargefsscore,
        CAST(average_satisfaction_score AS DECIMAL(10,2)) AS avg_satisfaction
    FROM
        {{ref("rtp_ft_outcomes_system")}}
),

stage_data AS (
    SELECT
        CAST(outcomes_system.id AS INTEGER) AS id,
        CAST(summaries.score AS INTEGER) AS score,
        CAST(goal_scores.goal AS INTEGER) AS goal,
        CAST(latest_score.latest AS INTEGER) AS latest,
        CAST(outcomes_system.assessment_section AS STRING) AS assessment_section,
        CAST(outcomes_system.patient AS STRING) AS patient,
        CAST(casefile.case_index AS STRING) AS case_index,
        CAST(outcomes_system.tab AS STRING) AS tab,
        CAST(outcomes_system.outcomes_system_index AS STRING) AS outcomes_system_index,
        CAST(outcomes_system.episode_id AS STRING) AS episode_id,
        CAST(outcomes_system.report_id AS INTEGER) AS report_id,
        survey_started,
        survey_completed,
        CAST(outcomes_system.report_type AS STRING) AS report_type,
        CAST(outcomes_system.mcii AS INTEGER) AS mcii,
        CAST(outcomes_system.mdc AS INTEGER) AS mdc,
        CAST(outcomes_system.episode_duration AS INTEGER) AS episode_duration,
        CAST(outcomes_system.physicalfschange AS INTEGER) AS physicalfschange,
        CAST(outcomes_system.riskadjoutcomes_system AS INTEGER) AS riskadjoutcomes_system,
        CAST(outcomes_system.visits_per_episode AS INTEGER) AS visits_per_episode,
        CAST(outcomes_system.dischargefsscore AS INTEGER) AS dischargefsscore,
        CAST(outcomes_system.avg_satisfaction AS DECIMAL(10,2)) AS avg_satisfaction
    FROM
        outcomes_system
    LEFT JOIN summaries ON outcomes_system.tab = summaries.tab
    LEFT JOIN goal_scores ON outcomes_system.episode_id = goal_scores.episode_id
    LEFT JOIN latest_score ON outcomes_system.outcomes_system_index = latest_score.guid
    LEFT JOIN casefile ON outcomes_system.patient = casefile.patient_code AND outcomes_system.case_number = casefile.number
)

SELECT * FROM stage_data
