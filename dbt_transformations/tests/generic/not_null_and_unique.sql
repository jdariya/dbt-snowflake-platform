{% test not_null_and_unique(model, column_name) %}
 
WITH NonNullCheck AS (
  SELECT COUNT(*) AS null_count
  FROM {{ model }}
  WHERE {{ column_name }} IS NULL
)

SELECT * FROM
(SELECT 
  CASE 
    WHEN (SELECT null_count FROM NonNullCheck) > 0 THEN 'Contains NULL values'
    WHEN COUNT(*) <> COUNT(DISTINCT {{ column_name }}) THEN 'Contains duplicate values'
  END AS result
FROM {{ model }}) WHERE result is not null
 
{% endtest %}

-- Think about adding a date here