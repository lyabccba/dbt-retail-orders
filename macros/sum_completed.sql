{% macro sum_completed(column) %}
    sum(case when status = 'completed' then {{ column }} else 0 end)
{% endmacro %}