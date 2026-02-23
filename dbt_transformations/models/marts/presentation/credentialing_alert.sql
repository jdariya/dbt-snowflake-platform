SELECT
    TO_DATE(_fivetran_synced) as fivetran_date,
    Candidate_Stage,
    Current_Licensure_Status,
    Date_Background_Initiated,
    Job_Profile,
    JOB_REQUISITION,
    Legal_First_Name,
    Legal_Last_Name,
    LISTED_STATES_IF_APPLICABLE_,
    Manager,
    Multi_State_Credentialing_Y_N_,
    Preferred_Name,
    Primary_Location,
    Primary_Location_State,
    Proposed_Licensure_Status_At_Hire,
    Proposed_Start_Date_From_Offer,
    IS_LICENSURE_STATUS_CHANGED,
    IS_PROPOSED_DATE_CHANGED,
    CASE
        WHEN Current_Licensure_Status = 'Pending' OR 
                (Current_Licensure_Status != 'Active' AND Proposed_Start_Date_From_Offer <= DATEADD(DAY, 7, CURRENT_DATE))
        THEN 'Investigate'
        ELSE 'Good'
    END AS licensure_status_check
FROM {{ ref('wd_offer_accepted') }}
WHERE (IS_PROPOSED_DATE_CHANGED = TRUE OR IS_LICENSURE_STATUS_CHANGED = TRUE or Licensure_status_check = 'Investigate')