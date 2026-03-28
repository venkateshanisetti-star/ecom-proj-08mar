{{
    config(
        materialized='incremental',
        database='ecommerce',
        scehma='int',
        unique_key='customer_id'
    )
}}

select customer_id,
        first_name,
        last_name,
        email,
        country,
        signup_date
from {{ref('stg_customers')}}
{%if is_incremental()%}
where customer_id > (select max(customer_id) from {{this}})
{%endif%}