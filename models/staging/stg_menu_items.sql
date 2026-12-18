select
    cast(item_id as int64) as item_id,
    cast(restaurant_id as int64) as source_restaurant_id,
    trim(item_name) as item_name,
    initcap(lower(trim(item_category))) as item_category,
    cast(base_price as numeric) as base_price
from {{ source('raw', 'menu_items') }}
