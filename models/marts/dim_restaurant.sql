select
    abs(farm_fingerprint(cast(restaurant_id as string))) as restaurant_key,
    restaurant_id,
    restaurant_name,
    cuisine,
    zip_code,
    city,
    state,
    commission_rate,
    is_active
from {{ ref('stg_restaurants') }}
