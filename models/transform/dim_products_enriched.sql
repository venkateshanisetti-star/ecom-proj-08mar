{{config(materialized = 'table',
         database = 'ecom',
         schema = 'core')}}

with total_revenue_gen as
(
    select sum(total_amount) as total_revenue_gen
    from {{ref('stg_orders_incremental')}}
),
product_performance as
(
    select  p.product_id,
            p.product_name,
            p.category,
            p.price as base_price,
            coalesce(sum(i.quantity),0) as total_units_sold,
            coalesce(sum(i.total_price),0) as total_revenue,
            coalesce(count(i.order_id),0) as total_orders,
            coalesce(avg(i.total_price),0) as avg_order_value
    from {{ref('stg_products_incremental')}} p
    left join {{ref('stg_order_items_incremental')}} i
            on p.product_id = i.product_id
    group by p.product_id, p.product_name, p.category, p.price
),
top_customer_segment as
(
    select  p.product_id,
            c.first_name || ' ' ||c.last_name as full_name,
            c.customer_id,
            coalesce(sum(total_price),0) as spent_on_product,
            row_number() over(partition by p.product_id order by sum(total_price) desc) rn
    from {{ref('stg_products_incremental')}} p
    left join {{ref('stg_order_items_incremental')}} i
        on p.product_id = i.product_id
    join {{ref('stg_orders_incremental')}} o
        on o.order_id = i.order_id
    join {{ref('stg_customers_incremental')}} c 
        on o.customer_id = c.customer_id
    group by c.first_name, c.last_name, c.customer_id, p.product_id
)
select  p.product_id,
        p.product_name,
        p.category,
        p.base_price,
        p.total_units_sold,
        p.total_revenue,
        p.total_orders,
        p.avg_order_value,
        round((p.total_revenue/r.total_revenue_gen)*100,1) as contribution_to_revenue,
        coalesce(t.full_name, 'No sales yet') as segment_top_customer
from product_performance p
left join top_customer_segment t
    on t.product_id = p.product_id and t.rn = 1
cross join total_revenue_gen r