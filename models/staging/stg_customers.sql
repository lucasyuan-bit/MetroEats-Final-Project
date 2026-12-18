select
    cast(customer_id as int64) as customer_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    lower(nullif(trim(email), '')) as email,
    nullif(trim(phone), '') as phone,
    cast(zip as string) as zip_code,
    trim(city) as city,
    upper(trim(state)) as state,
    initcap(lower(trim(loyalty_tier))) as loyalty_tier,
    safe_cast(signup_date as date) as signup_date
from {{ source('raw', 'customer') }}
