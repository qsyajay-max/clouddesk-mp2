select
    account_id,
    company_name,
    coalesce(industry, 'Unknown') as industry,
    region_code,
    signup_date,
    registered_user_count,
    admin_user_count,
    active_subscription_count,
    active_mrr
from {{ ref('int_account_activity') }}
