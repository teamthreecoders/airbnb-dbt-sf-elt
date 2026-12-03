{% macro logger(message, log_level='INFO') %}

    {{ log(
        '[' ~ log_level ~ '] ' ~
        '[airbnb_dbt] ' ~ message,
        info=True
    ) }}

{% endmacro %}