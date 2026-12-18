with lines as (
    select *
    from {{ ref('int_order_lines') }}
),
joined as (
    select
        abs(farm_fingerprint(concat(cast(l.order_id as string), '|', cast(l.order_line_number as string)))) as order_line_key,
        l.order_id,
        c.customer_key,
        r.restaurant_key,
        i.item_key,
        dr.driver_key,
        d.date_key,
        l.order_datetime,
        l.payment_method,
        l.order_status,
        l.unit_price,
        l.quantity,
        l.line_total,
        l.discount_amount,
        l.tip_amount,
        1 as line_count,
        l.is_quantity_outlier
    from lines l
    join {{ ref('dim_customer') }} c
        on l.customer_id = c.customer_id
       and date(l.order_datetime) >= c.effective_date
       and date(l.order_datetime) < c.expiration_date
    join {{ ref('dim_restaurant') }} r
        on l.restaurant_id = r.restaurant_id
    join {{ ref('dim_menu_item') }} i
        on l.item_id = i.item_id
    join {{ ref('dim_driver') }} dr
        on l.driver_id = dr.driver_id
    join {{ ref('dim_date') }} d
        on date(l.order_datetime) = d.full_date
)
select * from joined
