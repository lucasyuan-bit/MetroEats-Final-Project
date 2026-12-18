with versioned as (
    select
        *,
        row_number() over (
            partition by customer_id
            order by dbt_valid_from
        ) as version_number
    from {{ ref('snap_customers') }}
)
select
    abs(farm_fingerprint(concat(cast(customer_id as string), '|', cast(dbt_valid_from as string)))) as customer_key,
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    zip_code,
    city,
    state,
    loyalty_tier,
    signup_date,
    case
        when version_number = 1 then date '1900-01-01'
        else date(dbt_valid_from)
    end as effective_date,
    coalesce(date(dbt_valid_to), date '9999-12-31') as expiration_date,
    dbt_valid_to is null as is_current
from versioned
