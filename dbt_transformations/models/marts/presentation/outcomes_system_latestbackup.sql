WITH nComorbs_p1 AS (
SELECT 
ep.id,
-- IFF(CASE WHEN TO_NUMBER(rh.Answer) = 0 OR TO_NUMBER(rW.Answer) = 0 THEN 0 ELSE (TO_NUMBER(rW.Answer)*.4536)/(square(.0254*TO_NUMBER(rH.Answer))) end>30,1,0)
IFF(
            CASE 
                WHEN 
                    TO_DECIMAL(NULLIF(rh.Answer, ''), 38, 10) = 0 
                    OR TO_DECIMAL(NULLIF(rW.Answer, ''), 38, 10) = 0 
                THEN 0 
                ELSE 
                    CASE 
                        WHEN 
                            TO_DECIMAL(NULLIF(rH.Answer, ''), 38, 10) = 0 
                            OR (TO_DECIMAL(NULLIF(rW.Answer, ''), 38, 10) * 0.4536) < 0 
                            OR (square(0.0254 * TO_DECIMAL(NULLIF(rH.Answer, ''), 38, 10))) = 0
                        THEN 0
                        ELSE 
                            (TO_DECIMAL(NULLIF(rW.Answer, ''), 38, 10) * 0.4536) / 
                            (square(0.0254 * TO_DECIMAL(NULLIF(rH.Answer, ''), 38, 10)))
                    END
            END > 30, 
            1, 
            0
        ) AS calculation
From
{{ ref('episode') }} ep 
JOIN {{ ref('episode_update') }} eu  ON ep.id = eu.episodeid AND eu.context = 'I'
LEFT OUTER JOIN {{ ref('survey') }} suHP  ON eu.Id = suHP.EpisodeUpdateId AND suHP.ballotid = 9

LEFT OUTER JOIN {{ ref('response') }} rH  ON suhp.id = rH.surveyid AND rH.questionid = 638 AND rH.answer NOT LIKE '%,%'

LEFT OUTER JOIN {{ ref('response') }} rW  ON suhp.id = rW.surveyid AND rW.questionid = 639 AND rW.answer NOT LIKE '%,%'
),

nComorbs_p2 AS (
SELECT count(*) AS nCounter, SurveyId, suHP.episodeid
FROM {{ ref('response_choice') }} 
LEFT OUTER JOIN {{ ref('survey') }} suHP  ON surveyid = suHP.id AND suHP.ballotid = 9
WHERE (QuestionId = 635 AND ChoiceId<13 OR QuestionId = 636 AND ChoiceId<11 OR QuestionId = 637 AND ChoiceId<10)
GROUP BY SurveyId, suhp.episodeid
),

sec_survey_info as (
SELECT 
    ba.Name, 
    CASE
        WHEN eu.Context = 'I' THEN 'Initial'
        WHEN eu.Context = 'S' THEN 'Status'
        ELSE NULL
    END AS Context, 
    su.StartTime, 
    su.EndTime, 
    su.Measure, 
    eu.EpisodeId,
    pa.Alias, 
    ep.CreationTime, 
    rc.QuestionId,
    rc.ChoiceId, 
    qu.Txt as QuesText, 
    ch.Txt AS ChoiceTxt, 
    ch.Score
FROM {{ ref('survey') }} su
      JOIN {{ ref('ballot') }} ba ON ba.Id = su.BallotId
      JOIN {{ ref('episode_update') }} eu ON eu.Id = su.EpisodeUpdateId
      JOIN {{ ref('episode') }} ep ON ep.Id = eu.EpisodeId
      JOIN {{ ref('patient') }} pa ON pa.Id = ep.PatientId
      JOIN {{ ref('response') }} re ON re.SurveyId = su.Id
      JOIN {{ ref('response_choice') }} rc ON rc.SurveyId = re.SurveyId AND rc.QuestionId = re.QuestionId
      JOIN {{ ref('question') }} qu ON qu.Id = re.QuestionId
      JOIN {{ ref('choice') }} ch ON ch.Id = rc.ChoiceId AND ch.QId = rc.QuestionId
WHERE ba.Id IN (242,243,244,149)
      AND eu.EndTime IS NOT NULL
ORDER BY eu.EpisodeId, su.BallotId, su.StartTime, re.TimeAnswered
)





SELECT ep.Id AS Episode_Id

, s.PracId as Practice_ID

, COALESCE(s.PracticeType,-999) AS Practice_Type_ID

-- , o.Id AS OrgId
, eu.organizationid as Organization_Id

, p.alias AS patient_code

, COALESCE(npr.id,-999) AS non_participation_Reason

, t.Alias AS Therapist_Alias

, t.Credentials

-- Need a description for credentials DONE
, dropdown_credentials.txt as credentials_description

, LTRIM(RTRIM(UPPER(s.State))) AS State_of_site

, IFF(ep.CareType=-1,-999,COALESCE(ep.CareType,-999)) AS care_type_code

, COALESCE(dropdown.Txt,'') AS care_type_description
--COALESCE((SELECT Txt FROM DropDown  WHERE DropDown.id = ep.CareType),'') AS cPECareDsc DONE

, COALESCE(ep.bodypartid,-999) AS body_part_code

, condition_body_part.name as body_part_description
-- , COALESCE((SELECT Name FROM BodyPImp  WHERE BodyPImp.id = ep.bodypartid),'') AS cPEBodyDsc DONE

, COALESCE(ep.Impairmentid,-999) AS impairment_category_code

, condition_impairment_cat.name as impairment_category_description
-- , COALESCE((SELECT Name FROM BodyPImp  WHERE BodyPImp.id = ep.Impairmentid),'') AS cPEImpDsc DONE

, ep.PrimaryBallotId AS Primary_Ballot_Id

, b.name AS Primary_Ballot_Name
-- , (SELECT b.Name FROM Ballot b  WHERE id = ep.PrimaryBallotId) AS PrimaryBallotName DONE

, COALESCE(YEAR(ep.creationtime),-999) AS Year_of_patient_setup

, COALESCE(YEAR(eu.endtime),-999) AS Year_of_initial_survey

, COALESCE(YEAR(eus.endtime),-999) AS Year_of_last_survey

, COALESCE(YEAR(ep.dischargetime),-999) AS Year_of_staff_discharge

, COALESCE(YEAR(TO_DATE(cdrLVis.value)),-999) AS Year_of_last_day_of_visit

, COALESCE(DATEDIFF(day,TO_DATE(ep.creationtime),TO_DATE(eu.endtime)),-999) AS Init_Sur_Days_From_Setup

, COALESCE(DATEDIFF(day,TO_DATE(ep.creationtime),TO_DATE(eus.endtime)),-999) AS Last_Sur_Days_From_Setup

, COALESCE(DATEDIFF(day,TO_DATE(ep.creationtime),TO_DATE(ep.dischargetime)),-999) AS Staff_DC_Days_From_Setup

, COALESCE(DATEDIFF(day,TO_DATE(ep.creationtime),TO_DATE(cdrLVis.value)),-999) AS Last_Vis_Days_From_Setup

, COALESCE(su.measure,-999) AS initial_survey_physical_functional_status_score

, COALESCE(DATEDIFF(second,eu.starttime,eu.endtime),999) AS time_in_secs_to_complete_full_intake_survey

, COALESCE(DATEDIFF(second,su.starttime,su.endtime),-999) AS time_in_secs_to_complete_CAT_intake_survey

, COALESCE(sp.ipfAverageTotal,-999) AS Predicted_Intake

, COALESCE(sus.measure,-999) AS last_survey_physical_functional_status_score

, COALESCE(DATEDIFF(second,eus.starttime,eus.endtime),-999) AS time_in_secs_to_complete_full_discharge_survey

, COALESCE(DATEDIFF(second,sus.starttime,sus.endtime),-999) AS time_in_secs_to_complete_CAT_discharge_survey

, COALESCE(sus.measure - su.measure,-999) AS physical_functional_status_change_score

, COALESCE(sp.averagechange,-999) AS functional_score_change_predicted

, (COALESCE(sp.ipfAverageTotal,-999)) + (COALESCE(sp.averagechange,-999)) AS outcomes_system_predicted_goal_score -- Predicted_Intake + functional_score_change_predicted

, COALESCE(IFF(TO_NUMBER((TO_DECIMAL(DATEDIFF(day,eu.CreationTime,p.DateOfBirth))/365.25))<90,TO_NUMBER((TO_DECIMAL(DATEDIFF(day,eu.CreationTime, p.DateOfBirth))/365.25)),999),-999) AS age_less_than_90

, IFF(TO_NUMBER((TO_DECIMAL(DATEDIFF(day,eu.CreationTime,p.DateOfBirth))/365.25))>89,1,0) AS age_over_89

, UPPER(p.Gender) AS patient_gender

, COALESCE(UPPER(LTRIM(RTRIM(p.Language))),'') AS language_of_patient

, COALESCE(eu.Acuity,-999) AS onset_id

, COALESCE(ep.PayerSource,-999) AS payer_source_id

,dropdown_payersourceid.txt as payer_source_description

, COALESCE(eu.Treatment,-999) AS previous_treatment_id

, COALESCE(eu.Surgery,-999) AS number_of_surgical_history_id

, COALESCE(eu.Exercise,-999) AS exercise_history_prior_to_receiving_therapy

, COALESCE(eu.Prescription,-999) AS nINMedicin

-- , COALESCE(CASE WHEN TO_NUMBER(rh.Answer) = 0 OR TO_NUMBER(REPLACE(LTRIM(rW.Answer),CHAR(9),'')) = 0 THEN -999 ELSE (TO_NUMBER(REPLACE(LTRIM(rW.Answer),CHAR(9),''))*.4536)/(square(.0254*TO_NUMBER(rH.Answer))) end,-999) AS BMI
,COALESCE(
    CASE
        WHEN
            TO_NUMBER(NULLIF(LTRIM(REPLACE(rh.Answer, CHAR(9), '')), '')) = 0
            OR TO_NUMBER(NULLIF(LTRIM(REPLACE(rW.Answer, CHAR(9), '')), '')) = 0
        THEN -999
        ELSE
            CASE
                WHEN
                    TO_NUMBER(NULLIF(LTRIM(REPLACE(rh.Answer, CHAR(9), '')), '')) = 0
                    OR (TO_NUMBER(NULLIF(LTRIM(REPLACE(rW.Answer, CHAR(9), '')), '')) * 0.4536) < 0
                    OR (square(0.0254 * TO_NUMBER(NULLIF(LTRIM(REPLACE(rh.Answer, CHAR(9), '')), '')))) = 0
                THEN -999
                ELSE
                    (TO_NUMBER(NULLIF(LTRIM(REPLACE(rW.Answer, CHAR(9), '')), '')) * 0.4536) /
                    (square(0.0254 * TO_NUMBER(NULLIF(LTRIM(REPLACE(rh.Answer, CHAR(9), '')), ''))))
            END
    END,
    -999
) AS BMI


-- , COALESCE((SELECT IFF(CASE WHEN TO_NUMBER(rh.Answer) = 0 OR TO_NUMBER(rW.Answer) = 0 THEN 0 ELSE (TO_NUMBER(rW.Answer)*.4536)/(square(.0254*TO_NUMBER(rH.Answer))) end>30,1,0) + (SELECT results.nCounter FROM (SELECT count(*) AS nCounter, SurveyId
-- FROM {{ ref('response_choice') }} WHERE SurveyId = suhp.id AND (QuestionId = 635 AND ChoiceId<13 OR QuestionId = 636 AND ChoiceId<11 OR QuestionId = 637 AND ChoiceId<10)
-- GROUP BY SurveyId) results)),-999) AS nComorbs
,COALESCE(nComorbs_p1.calculation + nComorbs_p2.nCounter,-999) as number_of_total_comorbidities

, IFF (rcHP1.choiceid IS NULL, 0, 1) AS Arthritis

, IFF(rcHP2.choiceid IS NULL, 0, 1) AS Osteoporosis

, IFF(rcHP3.choiceid IS NULL, 0, 1) AS Asthma

, IFF(rcHP4.choiceid IS NULL, 0, 1) AS Chronic_Obstructive_Pulmonary_Disease

, IFF(rcHP5.choiceid IS NULL, 0, 1) AS Angina

, IFF(rcHP6.choiceid IS NULL, 0, 1) AS Congestive_heart_failure

, IFF(rcHP7.choiceid IS NULL, 0, 1) AS Heart_Attack

, IFF(rcHP8.choiceid IS NULL, 0, 1) AS High_Blood_pressure

, IFF(rcHP9.choiceid IS NULL, 0, 1) AS Neurological_Disease

, IFF(rcHP10.choiceid IS NULL, 0, 1) AS Stroke

, IFF(rcHP11.choiceid IS NULL, 0, 1) AS Pace_Maker

, IFF(rcHP12.choiceid IS NULL, 0, 1) AS Seizure

, IFF(rcHP13.choiceid IS NULL, 0, 1) AS Peripheral_Vascular_Disease

, IFF(rcHP14.choiceid IS NULL, 0, 1) AS Headaches

, IFF(rcHP15.choiceid IS NULL, 0, 1) AS Diabetes_type_I_or_II

, IFF(rcHP16.choiceid IS NULL, 0, 1) AS Gastrointestinal_Disease

, IFF(rcHP17.choiceid IS NULL, 0, 1) AS Visual_impairment

, IFF(rcHP18.choiceid IS NULL, 0, 1) AS Hearing_impairment

, IFF(rcHP19.choiceid IS NULL, 0, 1) AS Back_pain

, IFF(rcHP20.choiceid IS NULL, 0, 1) AS Kidney_Bladder_Prostate_or_Urination

, IFF(rcHP21.choiceid IS NULL, 0, 1) AS Previous_Accidents

, IFF(rcHP22.choiceid IS NULL, 0, 1) AS Allergies

, IFF(rcHP23.choiceid IS NULL, 0, 1) AS Incontinence

, IFF(rcHP24.choiceid IS NULL, 0, 1) AS Anxiety_or_panic_disorders

, IFF(rcHP25.choiceid IS NULL, 0, 1) AS Depression

, IFF(rcHP26.choiceid IS NULL, 0, 1) AS Other_disorders

, IFF(rcHP27.choiceid IS NULL, 0, 1) AS Hepatitis_AIDS

, IFF(rcHP28.choiceid IS NULL, 0, 1) AS Prior_Surgery

, IFF(rcHP29.choiceid IS NULL, 0, 1) AS Prosthesis_or_implants

, IFF(rcHP30.choiceid IS NULL, 0, 1) AS Sleep_dysfunction

, IFF(rcHP31.choiceid IS NULL, 0, 1) AS Cancer

--, IFF(CASE WHEN TO_NUMBER(rh.Answer) = 0 OR TO_NUMBER(rW.Answer) = 0 THEN -999 ELSE (TO_NUMBER(rW.Answer)*.4536)/(square(.0254*TO_NUMBER(rH.Answer))) END>30,1,0) AS Obesity
, IFF(
    CASE
        WHEN
            TO_NUMBER(NULLIF(LTRIM(REPLACE(rh.Answer, CHAR(9), '')), '')) = 0
            OR TO_NUMBER(NULLIF(LTRIM(REPLACE(rW.Answer, CHAR(9), '')), '')) = 0
        THEN -999
        ELSE
            CASE
                WHEN
                    TO_NUMBER(NULLIF(LTRIM(REPLACE(rH.Answer, CHAR(9), '')), '')) = 0
                    OR (TO_NUMBER(NULLIF(LTRIM(REPLACE(rW.Answer, CHAR(9), '')), '')) * 0.4536) < 0
                    OR (square(0.0254 * TO_NUMBER(NULLIF(LTRIM(REPLACE(rH.Answer, CHAR(9), '')), '')))) = 0
                THEN -999
                ELSE
                    (TO_NUMBER(NULLIF(LTRIM(REPLACE(rW.Answer, CHAR(9), '')), '')) * 0.4536) /
                    (square(0.0254 * TO_NUMBER(NULLIF(LTRIM(REPLACE(rH.Answer, CHAR(9), '')), ''))))
            END
    END > 30,
    1,
    0
) AS Obesity

, COALESCE(DATEDIFF(day,eu.endtime,TO_DATE(cdrLVis.value)),-999) AS nDuration 

, COALESCE(sp.Duration,-999) AS Predicted_Duration

, COALESCE(TO_NUMBER(cdrVis.value),-999) AS number_of_visits_for_episode

, COALESCE(sp.Visits,-999) AS number_of_visits_predicted

, IFF(Ep.SurgicalCodeId=-1,-999,COALESCE(Ep.SurgicalCodeId,-999)) AS surgical_code_id

, COALESCE(sc.description,'') AS Surgical_Code_text

, COALESCE(DATEDIFF(day,TO_DATE(ep.creationtime),TO_DATE(ep.SurgeryDate)),-999) AS Surgery_Days_From_Setup

, COALESCE(su.ispaper,-999) AS nInPaper

, IFF(su.Ispaper=1, 'T', 'F') AS liPaper

, COALESCE(sus.IsPaper,-999) AS nStPaper

, IFF(sus.Ispaper=1, 'T', 'F') AS lsPaper

, sec.Name
, sec.Context
, sec.StartTime AS start_time
, sec.EndTime AS end_time
, sec.Measure
--, sec.EpisodeId
, sec.Alias
, sec.CreationTime AS creation_time
, sec.QuestionId AS question_id
, sec.ChoiceId AS choice_id
, sec.QuesText AS question_text
, sec.ChoiceTxt AS choice_text
, sec.Score

FROM {{ ref('episode') }} ep 

JOIN {{ ref('drop_down') }} dropdown on DropDown.id = ep.CareType

JOIN {{ ref('site') }} s  ON ep.siteid = s.id

JOIN {{ ref('ballot') }} b  on b.id = ep.PrimaryBallotId

-- JOIN organization o  ON s.organizationid = o.id

JOIN {{ ref('patient') }} p  ON ep.patientid = p.id

JOIN {{ ref('therapist') }} t  ON ep.therapistid = t.id

left JOIN {{ ref('drop_down') }} dropdown_credentials on dropdown_credentials.id = t.Credentials

left JOIN {{ ref('drop_down') }} dropdown_payersourceid on dropdown_payersourceid.id = ep.PayerSource

left join {{ ref('condition') }} condition_body_part on condition_body_part.id = ep.bodypartid

left join {{ ref('condition') }} condition_impairment_cat on condition_impairment_cat.id = ep.Impairmentid

JOIN {{ ref('episode_update') }} eu  ON ep.id = eu.episodeid AND eu.context = 'I'

JOIN {{ ref('survey') }} su  ON ep.id = su.EpisodeId and eu.Id = su.EpisodeUpdateId and su.ballotid = ep.primaryballotid and ep.PrimaryBallotId = su.BallotId

JOIN {{ ref('survey_prediction') }} sp  ON sp.SurveyId = su.Id

JOIN nComorbs_p1 on nComorbs_p1.id = ep.id

JOIN nComorbs_p2 on nComorbs_p2.episodeId = ep.id

JOIN sec_survey_info sec on sec.episodeid = ep.id

LEFT OUTER JOIN {{ ref('surgical_code') }} sc  ON ep.SurgicalCodeId = sc.id

LEFT OUTER JOIN (SELECT eu.*

FROM {{ ref('episode_update') }} eu  

JOIN (SELECT eu.EpisodeId, MAX(eu.StartTime) AS StartTime, MAX(eu.Id) AS LastId

FROM {{ ref('episode_update') }} eu 

WHERE eu.Context = 'S' AND eu.EndTime IS NOT NULL

GROUP BY eu.EpisodeId) meu ON meu.EpisodeId = eu.EpisodeId AND eu.StartTime = meu.StartTime AND eu.id = meu.lastid

WHERE eu.Context = 'S' AND eu.EndTime IS NOT NULL) eus ON eus.EpisodeId = ep.Id 

LEFT OUTER JOIN (SELECT Survey.EpisodeId, Survey.EpisodeUpdateId, Survey.BallotId, max(survey.starttime) as StartTime

FROM {{ ref('survey') }} survey

WHERE Survey.EndTime is Not Null

GROUP BY Survey.EpisodeId, Survey.EpisodeUpdateId, Survey.BallotId) msus ON msus.EpisodeUpdateId = eus.Id and msus.ballotid = su.BallotId --Gets the CAT by using Intake CAT BallotId

LEFT OUTER JOIN {{ ref('survey') }} sus  ON msus.EpisodeId = sus.EpisodeId and msus.EpisodeUpdateId = sus.EpisodeUpdateId and msus.BallotId = sus.ballotid and msus.starttime = sus.starttime --Gets the CAT by using Intake CAT BallotId

LEFT OUTER JOIN {{ ref('survey') }} susSat  ON susSat.EpisodeUpdateId = eus.Id and susSat.Ballotid in (28,201)

LEFT OUTER JOIN (SELECT NonParticipationEpisode.episodeid, max(NonParticipationEpisode.LastModified) as endtime 

FROM {{ ref('non_participation_episode') }} NonParticipationEpisode

WHERE NonParticipationEpisode.LastModified is not null

AND NonParticipationEpisode.Active = 1

GROUP BY NonParticipationEpisode.episodeid) NPE1 ON NPE1.EpisodeId = EP.Id

LEFT OUTER JOIN {{ ref('non_participation_episode') }} NPE  ON NPE.Episodeid = NPE1.EpisodeId and NPE.LastModified = NPE1.EndTime

LEFT OUTER JOIN {{ ref('non_participation_reason') }} NPR  ON NPE.NonParticipationId = NPR.Id

LEFT OUTER JOIN {{ ref('survey') }} suHP  ON eu.Id = suHP.EpisodeUpdateId AND suHP.ballotid = 9

LEFT OUTER JOIN {{ ref('response') }} rH  ON suhp.id = rH.surveyid AND rH.questionid = 638 AND rH.answer NOT LIKE '%,%'

LEFT OUTER JOIN {{ ref('response') }} rW  ON suhp.id = rW.surveyid AND rW.questionid = 639 AND rW.answer NOT LIKE '%,%'

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP1  ON suhp.id = rcHP1.surveyid AND rcHP1.questionid = 635 AND rcHP1.choiceid = 1

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP2  ON suhp.id = rcHP2.surveyid AND rcHP2.questionid = 635 AND rcHP2.choiceid = 2

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP3  ON suhp.id = rcHP3.surveyid AND rcHP3.questionid = 635 AND rcHP3.choiceid = 3

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP4  ON suhp.id = rcHP4.surveyid AND rcHP4.questionid = 635 AND rcHP4.choiceid = 4

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP5  ON suhp.id = rcHP5.surveyid AND rcHP5.questionid = 635 AND rcHP5.choiceid = 5

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP6  ON suhp.id = rcHP6.surveyid AND rcHP6.questionid = 635 AND rcHP6.choiceid = 6

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP7  ON suhp.id = rcHP7.surveyid AND rcHP7.questionid = 635 AND rcHP7.choiceid = 7

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP8  ON suhp.id = rcHP8.surveyid AND rcHP8.questionid = 635 AND rcHP8.choiceid = 8

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP9  ON suhp.id = rcHP9.surveyid AND rcHP9.questionid = 635 AND rcHP9.choiceid = 9

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP10  ON suhp.id = rcHP10.surveyid AND rcHP10.questionid = 635 AND rcHP10.choiceid = 10

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP11  ON suhp.id = rcHP11.surveyid AND rcHP11.questionid = 635 AND rcHP11.choiceid = 11

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP12  ON suhp.id = rcHP12.surveyid AND rcHP12.questionid = 635 AND rcHP12.choiceid = 12

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP13  ON suhp.id = rcHP13.surveyid AND rcHP13.questionid = 636 AND rcHP13.choiceid = 1

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP14  ON suhp.id = rcHP14.surveyid AND rcHP14.questionid = 636 AND rcHP14.choiceid = 2

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP15  ON suhp.id = rcHP15.surveyid AND rcHP15.questionid = 636 AND rcHP15.choiceid = 3

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP16  ON suhp.id = rcHP16.surveyid AND rcHP16.questionid = 636 AND rcHP16.choiceid = 4

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP17  ON suhp.id = rcHP17.surveyid AND rcHP17.questionid = 636 AND rcHP17.choiceid = 5

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP18  ON suhp.id = rcHP18.surveyid AND rcHP18.questionid = 636 AND rcHP18.choiceid = 6

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP19  ON suhp.id = rcHP19.surveyid AND rcHP19.questionid = 636 AND rcHP19.choiceid = 7

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP20  ON suhp.id = rcHP20.surveyid AND rcHP20.questionid = 636 AND rcHP20.choiceid = 8

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP21  ON suhp.id = rcHP21.surveyid AND rcHP21.questionid = 636 AND rcHP21.choiceid = 9

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP22  ON suhp.id = rcHP22.surveyid AND rcHP22.questionid = 636 AND rcHP22.choiceid = 10

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP23  ON suhp.id = rcHP23.surveyid AND rcHP23.questionid = 637 AND rcHP23.choiceid = 1

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP24  ON suhp.id = rcHP24.surveyid AND rcHP24.questionid = 637 AND rcHP24.choiceid = 2

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP25  ON suhp.id = rcHP25.surveyid AND rcHP25.questionid = 637 AND rcHP25.choiceid = 3

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP26  ON suhp.id = rcHP26.surveyid AND rcHP26.questionid = 637 AND rcHP26.choiceid = 4

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP27  ON suhp.id = rcHP27.surveyid AND rcHP27.questionid = 637 AND rcHP27.choiceid = 5

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP28  ON suhp.id = rcHP28.surveyid AND rcHP28.questionid = 637 AND rcHP28.choiceid = 6

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP29  ON suhp.id = rcHP29.surveyid AND rcHP29.questionid = 637 AND rcHP29.choiceid = 7

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP30  ON suhp.id = rcHP30.surveyid AND rcHP30.questionid = 637 AND rcHP30.choiceid = 8

LEFT OUTER JOIN {{ ref('response_choice') }} rcHP31  ON suhp.id = rcHP31.surveyid AND rcHP31.questionid = 637 AND rcHP31.choiceid = 9

LEFT OUTER JOIN {{ ref('config_discharge_response') }} cdrLVis  ON ep.id = cdrLVis.episodeid AND cdrLVis.controlid = 25 AND TRY_TO_DATE(cdrLVis.value, 'YYYY-MM-DD') IS NOT NULL -- changed the filter here so if incorrect look here
AND cdrLVis.value NOT LIKE '00%' AND cdrLVis.value NOT LIKE '%/010'

LEFT OUTER JOIN {{ ref('config_discharge_response') }} cdrVis  ON ep.id = cdrVis.episodeid AND cdrVis.controlid = 14

WHERE eu.Context = 'I'

-- AND (ep.DischargeTime BETWEEN '03/01/2024' AND '04/01/2024' OR ep.DischargeTime IS NULL)

-- AND (eu.EndTime BETWEEN '03/01/2024' AND '04/01/2024' OR eu.EndTime IS NULL)

-- AND (eus.EndTime BETWEEN '03/01/2024' AND '04/01/2024' OR eus.EndTime IS NULL)

-- AND YEAR(ep.CreationTime) >= YEAR(TO_DATE('03/01/2024'))