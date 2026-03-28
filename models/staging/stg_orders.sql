{{config(
    materialized = 'table',
    database = 'ecommerce',
    schema = 'int'
)}}
--Standardize data types and create a staging table for orders
with int_orders as(
    select  coalesce(cast(order_id as integer), 0) as order_id,
            coalesce(cast(customer_id as integer), 0) as customer_id,
            coalesce(cast(order_date as date), '1900-01-01') as order_date,
            coalesce(cast(total_amount as number(10, 2)), 0) as total_amount,
            coalesce(cast(payment_id as integer), 0) as payment_id
    from {{source('ecom', 'raw_orders')}}
),
--Deduplicate orders based on order_id, keeping the most recent record based on order_date
deduped_orders as (
    select order_id,
            customer_id,
            order_date,
            total_amount,
            payment_id,
        row_number() over (partition by order_id order by order_date desc) as rn
    from int_orders
)

select  order_id,
        customer_id,
        order_date,
        total_amount,
        payment_id
from deduped_orders
where rn = 1


