{{
    config(
        materialized = 'incremental',
        database = 'ecommerce',
        schema = 'int',
        unique_key = 'order_item_id'
    )
}}

select  order_item_id, 
        order_id,
        product_id,
        quantity,
        unit_price,
        total_price
from {{ref('stg_order_items')}}
{%if is_incremental()%}
where order_item_id > (select max(order_item_id) from {{this}})
{%endif%}