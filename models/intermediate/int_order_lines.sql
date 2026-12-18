with ordered as (
    select
        *,
        row_number() over (
            partition by order_id
            order by
                item_id,
                unit_price,
                quantity,
                line_total,
                coalesce(discount_amount, -1),
                coalesce(tip_amount, -1)
        ) as order_line_number
    from {{ ref('stg_orders') }}
)
select * from ordered
