{% test unique_key_rtp_ft_authorization_history(model, column1, column2, column3) %}

with source as (
    select
        {{ column1 }},
        {{ column2 }},
        {{ column3 }},
        count(*) as records
    from
        {{ model }} -- Replace with your model name
    WHERE {{ column3 }} IS NOT NULL
    group by
        {{ column1 }},
        {{ column2 }},
        {{ column3 }}
    having
        count(*) > 1
)

select * from source

{% endtest %}