select
    abs(farm_fingerprint(cast(driver_id as string))) as driver_key,
    driver_id,
    driver_name,
    vehicle_type,
    region,
    hire_date,
    status,
    case
        when date_diff(current_date(), hire_date, year) < 1 then '< 1 year'
        when date_diff(current_date(), hire_date, year) < 3 then '1-2 years'
        else '3+ years'
    end as tenure_band
from {{ ref('stg_drivers') }}
