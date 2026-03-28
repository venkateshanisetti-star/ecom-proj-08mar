{{config(
    materialized = 'table',
    database = 'ecommerce',
    schema = 'int'
)}}

--Standardize data types and create a staging table for customers
with int_customers as(
    select  coalesce(cast(customer_id as integer), 0) as customer_id,
            coalesce(cast(first_name as string), '') as first_name,
            coalesce(cast(last_name as string), '') as last_name,
            coalesce(cast(email as string), '') as email,
            coalesce(cast(country as string), '') as country,
            coalesce(cast(signup_date as date), '1900-01-01') as signup_date
    from {{source('ecom', 'raw_customers')}}
),

deduped_customers as (
--Deduplicate customers based on customer_id, keeping the most recent record based on signup_date
    select customer_id,
            first_name,
            last_name,
            email,
            country,
            signup_date,
        row_number() over (partition by customer_id order by signup_date desc) as rn
    from int_customers
)
select customer_id,
        first_name,
        last_name,
        email,
        country,
        signup_date
from deduped_customers
where rn = 1
