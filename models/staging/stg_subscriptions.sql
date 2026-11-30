select
    cast(trim(subscription_id) as bigint) as subscription_id,
    cast(trim(account_id) as bigint) as account_id,
    lower(nullif(trim(plan), '')) as subscription_plan,
    cast(nullif(trim(seats), '') as integer) as seat_count,
    cast(nullif(trim(mrr), '') as decimal(18, 2)) as monthly_recurring_revenue,
    lower(nullif(trim(status), '')) as subscription_status,
    cast(nullif(trim(started_at), '') as date) as started_date,
    cast(nullif(trim(updated_at), '') as timestamp) as updated_at
from {{ source('clouddesk_raw', 'subscriptions') }}
