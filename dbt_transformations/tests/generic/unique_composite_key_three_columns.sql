{% test unique_composite_key_three_columns(model, column1, column2, column3) %}

with source as (
    select
        {{ column1 }},
        {{ column2 }},
        {{ column3 }},
        count(*) as records
    from
        {{ model }} -- Replace with your model name
    group by
        {{ column1 }},
        {{ column2 }},
        {{ column3 }}
    having
        count(*) > 1
)

select * from source

{% endtest %}