{{config(
    materialized = 'table',
    database = 'ecommerce',
    schema = 'int'
)}}

with int_products as(
    select  coalesce(cast(product_id as integer), 0) as product_id,
            coalesce(cast(product_name as string), '') as product_name,
            coalesce(cast(category as string), '') as category,
            coalesce(cast(price as decimal(10,2)), 0) as price
    from {{source('ecom', 'raw_products')}}
),

deduped_products as (
    select product_id,
            product_name,
            category,
            price,
        row_number() over (partition by product_id order by product_id) as rn
    from int_products
)
select product_id,
        product_name,
        category,
        price
from deduped_products
where rn = 1

