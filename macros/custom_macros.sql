{% macro cents_to_dollars(column_name, decimal_places=2) %}
    round({{ column_name }} / 100, {{ decimal_places }})
{% endmacro %}


{% macro safe_divide(numerator, denominator, default=0) %}
    case
        when {{ denominator }} = 0 or {{ denominator }} is null
        then {{ default }}
        else {{ numerator }} / {{ denominator }}
    end
{% endmacro %}


{% macro date_trunc_to_period(date_column, period='month') %}
    date_trunc('{{ period }}', {{ date_column }})
{% endmacro %}


{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- else -%}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}


{% macro get_shipmode_label(column_name) %}
    case {{ column_name }}
        when 'AIR'     then 'Air Freight'
        when 'MAIL'    then 'Mail'
        when 'RAIL'    then 'Rail'
        when 'REG AIR' then 'Regular Air'
        when 'SHIP'    then 'Ship'
        when 'TRUCK'   then 'Truck'
        when 'FOB'     then 'Free on Board'
        else {{ column_name }}
    end
{% endmacro %}


{% macro revenue_band(revenue_column) %}
    case
        when {{ revenue_column }} < 10000    then 'Under $10K'
        when {{ revenue_column }} < 50000    then '$10K - $50K'
        when {{ revenue_column }} < 100000   then '$50K - $100K'
        when {{ revenue_column }} < 500000   then '$100K - $500K'
        else 'Over $500K'
    end
{% endmacro %}
