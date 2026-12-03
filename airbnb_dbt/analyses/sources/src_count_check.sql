{% set sources = ['bookings','listings','hosts'] %}

{% for src in sources %}
    select 
        '{{src}}' as table_name,count(*) 
    from {{ source('core_db_raw', src) }}
    {% if not loop.last %} UNION {% endif %}
{%endfor%}

