select
    abs(farm_fingerprint(cast(item_id as string))) as item_key,
    item_id,
    item_name,
    item_category,
    base_price,
    case
        when base_price < 10 then 'Low'
        when base_price < 18 then 'Medium'
        else 'High'
    end as price_band,
    source_restaurant_id
from {{ ref('stg_menu_items') }}
