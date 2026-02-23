{% test unique_composite_key_two_columns(model, column1, column2) %}

with source as (
    select
        {{ column1 }},
        {{ column2 }},
        count(*) as records
    from
        {{ model }} -- Replace with your model name
    group by
        {{ column1 }},
        {{ column2 }}
    having
        count(*) > 1
)

select * from source

{% endtest %}