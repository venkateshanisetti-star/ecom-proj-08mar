{{
    config(
        materialized='incremental',
        database='ecommerce',
        schema='int',
        unique_key='product_id'
    )
}}

select product_id,
        product_name,
        category,
        price
from {{ref('stg_products')}}
{%if is_incremental()%}
where product_id > (select max(product_id) from {{this}})
{%endif%}