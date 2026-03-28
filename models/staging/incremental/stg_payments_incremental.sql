{{
    config(
        materialized = 'incremental',
        database = 'ecommerce',
        schema = 'int',
        unique_key = 'payment_id'
    )
}}

select  payment_id,
        payment_type,
        status,
        payment_date
from {{ref('stg_payments')}}
{%if is_incremental()%}
where payment_id > (select max(payment_id) from {{this}})
{%endif%}