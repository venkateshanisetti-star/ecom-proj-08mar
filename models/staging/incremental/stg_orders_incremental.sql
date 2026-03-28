{{ config(
    materialized = 'incremental',
    database = 'ecommerce',
    schema = 'int',
    unique_key = 'order_id'
) }}

SELECT  
    order_id,
    customer_id, 
    order_date,
    total_amount,
    payment_id
FROM {{ ref('stg_orders') }}

{% if is_incremental() %}
  WHERE order_id > (SELECT MAX(order_id) FROM {{ this }})
{% endif %}