{{ config(
    materialized = 'table',
    database = 'ecom',
    schema = 'marts'
) 
}}

select  product_id,
        product_name,
        category,
        base_price,
        total_units_sold,
        total_revenue,
        total_orders,
        avg_order_value,
        contribution_to_revenue,
        segment_top_customer
from {{ref('dim_products_enriched')}}