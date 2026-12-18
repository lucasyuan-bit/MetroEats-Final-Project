with bounds as (
    select
        min(date(order_datetime)) as min_date,
        max(date(order_datetime)) as max_date
    from {{ ref('stg_orders') }}
),
calendar as (
    select full_date
    from bounds,
    unnest(generate_date_array(min_date, max_date)) as full_date
)
select
    cast(format_date('%Y%m%d', full_date) as int64) as date_key,
    full_date,
    extract(dayofweek from full_date) as day_of_week,
    format_date('%A', full_date) as day_name,
    extract(month from full_date) as month_number,
    format_date('%B', full_date) as month_name,
    extract(quarter from full_date) as quarter_number,
    extract(year from full_date) as year,
    extract(dayofweek from full_date) in (1, 7) as is_weekend
from calendar
