{{config(
        materialized='table',
        database='ecom',
        schema='core'
        )
}}

select  date_id,
        full_date,
        dayname(full_date) as day_name,
        week(full_date) as week_num,
        month(full_date) as month_num,
        monthname(full_date) as month_name,
        quarter(full_date) as quarter_num,
        year(full_date) as year,
        case dayofweek(full_date)
            when 6 then 'Y'
            when 0 then 'Y'
            else    'N'
        end as is_weekend
from {{source('ecom','raw_dates')}}