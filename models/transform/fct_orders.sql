{{config(
    materialized='table',
    database='ecom',
    schema='core'
)}}

select  o.order_id,
        o.customer_id,
        o.order_date,
        o.payment_id,
        o.total_amount as order_value,
        sum(i.quantity) as items_per_order,
        case p.status
            when 'paid' then 'Success'
            else 'Failed'
        end as Order_status
from {{ref('stg_orders_incremental')}} o
join {{ref('stg_order_items_incremental')}} i 
        on o.order_id = i.order_id
join {{ref('stg_payments_incremental')}} p
        on p.payment_id = o.payment_id
group by o.order_id, o.customer_id,o.order_date, o.payment_id,o.total_amount, p.status