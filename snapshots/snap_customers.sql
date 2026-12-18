{% snapshot snap_customers %}

{{
    config(
        target_schema=target.schema,
        unique_key='customer_id',
        strategy='check',
        check_cols=['city', 'state', 'zip_code', 'loyalty_tier']
    )
}}

select *
from {{ ref('stg_customers') }}

{% endsnapshot %}
