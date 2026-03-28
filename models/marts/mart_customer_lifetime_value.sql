{{ config(
    materialized = 'table',
    database = 'ecom',
    schema = 'marts'
) 
}}

with marts_customer_summary as 
(
    select  c.customer_id,
            c.full_name,
            c.country,
            c.signup_date,
            c.first_order_date,
            c.last_order_date,
            c.total_spent,
            c.avg_order_value,
            ntile(5) over (order by total_spent desc) as value_segment
    from {{ref('dim_customers_enriched')}} c
),
last_date as
(
    select max(order_date) as recent_date
    from {{ref('fct_orders')}}
)
select  m.customer_id,
        m.full_name,
        m.country,
        m.signup_date,
        m.first_order_date,
        m.last_order_date,
        m.total_spent,
        m.avg_order_value,
        case 
            when m.value_segment = 1 then 'VIP'
            when m.value_segment  = 2 then 'HIGH'
            when m.value_segment in (3,4) then 'MEDIUM'
            WHEN m.value_segment  = 5 THEN 'LOW'
        end as lifetime_value_segment,
        case
            when datediff(day, m.last_order_date, l.recent_date) < 75 then 'ACTIVE'
            else 'CHURN'
        end as Churn_Flag
from marts_customer_summary m
cross join last_date as l
