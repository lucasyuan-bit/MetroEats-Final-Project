select
    cast(restaurant_id as int64) as restaurant_id,
    trim(restaurant_name) as restaurant_name,
    initcap(lower(trim(cuisine))) as cuisine,
    cast(zip as string) as zip_code,
    trim(city) as city,
    upper(trim(state)) as state,
    cast(commission_rate as numeric) as commission_rate,
    cast(is_active as int64) = 1 as is_active
from {{ source('raw', 'restaurant') }}
