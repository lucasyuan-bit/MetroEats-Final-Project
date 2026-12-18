select
    cast(driver_id as int64) as driver_id,
    trim(driver_name) as driver_name,
    initcap(lower(trim(vehicle_type))) as vehicle_type,
    initcap(lower(trim(region))) as region,
    safe_cast(hire_date as date) as hire_date,
    initcap(lower(trim(status))) as status
from {{ source('raw', 'driver') }}
