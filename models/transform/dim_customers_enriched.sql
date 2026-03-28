{{config(materialized = 'table',
         database = 'ecom',
         schema = 'core'
         )
}}

select  c.customer_id,
        concat(c.first_name,c.last_name) as full_name,
        c.email,
        c.country,
        c.signup_date,
        min(o.order_date) as first_order_date,
        max(o.order_date) as last_order_date,
        count(o.order_id) as total_orders,
        sum(o.total_amount) as total_spent,
        avg(o.total_amount) as avg_order_value
from {{ref('stg_customers_incremental')}} c
join {{ref('stg_orders_incremental')}} o
    on o.customer_id = c.customer_id
group by   c.customer_id, c.email, c.country, c.signup_date,c.first_name, c.last_name