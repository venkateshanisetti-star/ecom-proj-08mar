{{config(
    materialized = 'table',
    database = 'ecommerce',
    schema = 'int'
)}}
--Standardize data types and create a staging table for order items
with int_order_items as(
    select  coalesce(cast(order_item_id as integer), 0) as order_item_id,
            coalesce(cast(order_id as integer), 0) as order_id,
            coalesce(cast(product_id as integer), 0) as product_id,
            coalesce(cast(quantity as integer), 0) as quantity,
            coalesce(cast(unit_price as number(10, 2)), 0) as unit_price,
            coalesce(cast(total_price as number(10, 2)), 0) as total_price
    from {{source('ecom', 'raw_order_items')}}
),
--Deduplicate order items based on order_id, keeping the most recent record based on order_date
deduped_order_items as (
    select order_item_id,
            order_id,
            product_id,
            quantity,
            unit_price,
            total_price,
        row_number() over (partition by order_item_id order by order_id desc) as rn
    from int_order_items
)

select  order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        total_price
from deduped_order_items
where rn = 1