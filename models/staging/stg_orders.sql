with source as (
    select distinct *
    from {{ source('raw', 'order') }}
),
cleaned as (
    select
        cast(order_id as int64) as order_id,
        safe_cast(order_datetime as timestamp) as order_datetime,
        cast(customer_id as int64) as customer_id,
        cast(restaurant_id as int64) as restaurant_id,
        cast(driver_id as int64) as driver_id,
        cast(item_id as int64) as item_id,
        cast(unit_price as numeric) as unit_price,
        cast(quantity as int64) as quantity,
        cast(line_total as numeric) as line_total,
        cast(discount as numeric) as discount_amount,
        cast(tip as numeric) as tip_amount,
        case
            when lower(trim(payment_method)) in ('card') then 'card'
            when lower(trim(payment_method)) in ('paypal') then 'paypal'
            when lower(trim(payment_method)) = 'apple_pay' then 'apple_pay'
            else lower(trim(payment_method))
        end as payment_method,
        lower(trim(order_status)) as order_status,
        quantity = 99 as is_quantity_outlier
    from source
)
select * from cleaned
