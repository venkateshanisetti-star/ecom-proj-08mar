{{config(
    materialized = 'table',
    database = 'ecommerce',
    schema = 'int'
)}}
--Standardize data types and create a staging table for payments
with int_payments as(
    select  coalesce(cast(payment_id as integer), 0) as payment_id,
            coalesce(cast(payment_type as string), '') as payment_type,
            coalesce(cast(status as string), '') as status,
            coalesce(cast(payment_date as date), '1900-01-01') as payment_date
    from {{source('ecom', 'raw_payments')}}
),
--Deduplicate payments based on order_id, keeping the most recent record based on payment_date
deduped_payments as (
    select  payment_id,
            payment_type,
            status,
            payment_date,
            row_number() over (partition by payment_id order by payment_date desc) as rn
    from int_payments
)
select  payment_id,
        payment_type,
        status,
        payment_date
from deduped_payments
where rn = 1

