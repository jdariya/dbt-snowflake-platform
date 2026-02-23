-- macros/generate_cpt_union.sql
{% macro generate_cpt_union(cpt_count=15) %}
  {% for i in range(1, cpt_count + 1) %}
    SELECT
      orig.patient_code AS pat_num,
      orig.start_date AS auth_start,
      orig.end_date AS auth_end,
      orig.case_number AS auth_case_num,
      orig.guid AS auth_guid,
      emr.guid AS util_guid,
      {{ i }} AS row_num,
      util.cpt_{{ i }}_code AS cpt,
      util.from_{{ i }}_date AS from_date,
      util.to_{{ i }}_date AS to_date,
      util.primary_hours_{{ i }} AS primary_hours,
      util.primary_hours_frequency_type_{{ i }} AS primary_hrs_type,
      util.units_{{ i }} AS units,
      util.units_frequency_type_{{ i }} AS unit_freq_type,
      (SELECT COUNT(DISTINCT dt.date_at) FROM {{ ref('dm_date') }} dt 
       WHERE dt.date_at BETWEEN util.from_{{ i }}_date AND util.to_{{ i }}_date AND dt.isweekend = 0) AS bus_days,
      (SELECT COUNT(DISTINCT dt.date_at) FROM {{ ref('dm_date') }} dt 
       WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date dt dt.isweekend = 0) AS auth_bus_days
    FROM {{ ref('rtp_ft_aba_utilization_i00255') }} util
    JOIN {{ ref('rtp_ft_emr_i00255') }} emr ON emr.guid = util.guid
    JOIN {{ ref('rtp_ft_authorization') }} orig ON orig.guid = emr.originator_guid
    WHERE util.cpt_{{ i }}_code IS NOT NULL
    {% if not loop.last %}UNION ALL{% endif %}
  {% endfor %}
{% endmacro %}
