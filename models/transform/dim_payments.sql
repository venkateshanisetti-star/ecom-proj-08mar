{{config(
        materialized='table',
        database='ecom',
        schema='core'
        )
}}

select  p.payment_id,
        p.payment_type,
        p.status,
        p.payment_date,
        o.total_amount
from {{ref('stg_payments_incremental')}} p
join {{ref('stg_orders_incremental')}} o
    on o.payment_id = p.payment_id