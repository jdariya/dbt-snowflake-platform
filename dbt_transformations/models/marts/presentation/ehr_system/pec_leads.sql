SELECT 
	j.id, 
	j.guid, 
	MAX(j.patient_code) AS Patient_Code, 
	MAX(j.converted_patient_code) AS Converted_Patient_Code, 
	MAX(j.create_user_code) AS Create_User,     
	MAX(j.create_datetime) AS Create_Datetime, 
	MAX(j.case_number) AS Case_Number, 
	MAX(j.code) AS Lead_Code, 
	MAX(j.type_code) AS Type_Code,     
	MAX(j.active_stage_code) AS Active_Stage_Code, 
	MAX(j.marketing_referral_code) AS Marketing_Ref_Code, 
	MAX(j.referral_code) AS RefCode,     
	MAX(ja.referral_notification_code) AS Referral_Notification_Code,    
	MAX(j.provider_code) AS Provider_Code, 
	MAX(j.location_code) AS Location_Code, 
	MAX(j.financial_class_code) AS FC,     
	MAX(j.patient_converted_datetime) AS Pat_Convert_Datetime, 
	MAX(j.close_datetime) AS Close_Datetime, 
	MAX(j.document_guid) AS Document_Index,     
	MAX(j.current_active_date) AS Current_Active_Date, 
	MAX(j.source) AS LeadSource, MAX(j.assignee_user_code) AS Assignee_Code,     
	MAX(j.intake_guid) AS Intake_GUID,     
	MIN(CASE 
			WHEN h.stage_code = '0130' 
			THEN h.complete_datetime END) 
		AS PEC_Stage_Start,    
	MAX(CASE 
			WHEN h.stage_code NOT IN ('0101','0102','0103','0104','0105','0126','0130') AND j.current_active_date > j.create_datetime 
			THEN TRUE ELSE FALSE END) 
		AS Lead_Followed_Up
FROM 
	{{ ref('rtp_ft_journey') }} j 
JOIN 
	{{ ref('rtp_ft_journey_i00255') }} ja ON ja.guid = j.guid 
JOIN 
	{{ ref('rtp_ft_journey_history') }} h ON h.guid = j.guid
WHERE j.is_lead_profile = TRUE    
GROUP BY 
	j.id, 
	j.guid 
	HAVING MAX(CASE WHEN h.complete_user_code LIKE 'PEC%' THEN 1 ELSE 0 END) > 0