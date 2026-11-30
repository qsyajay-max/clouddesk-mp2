select
    cast(trim(user_id) as bigint) as user_id,
    cast(trim(account_id) as bigint) as account_id,
    lower(nullif(trim(email), '')) as email,
    lower(nullif(trim(role), '')) as user_role,
    cast(nullif(trim(created_at), '') as date) as created_date,
    cast(nullif(trim(last_login), '') as date) as last_login_date,
    cast(nullif(trim(updated_at), '') as timestamp) as updated_at
from {{ source('clouddesk_raw', 'users') }}
