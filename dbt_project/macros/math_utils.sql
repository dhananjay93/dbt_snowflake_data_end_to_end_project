{% macro safe_div(numer, denom) -%}
    case when {{ denom }} = 0 or {{ denom }} is null then 0
         else {{ numer }}::float / {{ denom }}
    end
{%- endmacro %}