with accounts as (

    select account_id, company_name, industry, region_code, signup_date
    from {{ ref('stg_accounts') }}

), user_counts as (

    select
        account_id,
        count(*) as registered_user_count,
        count(*) filter (where user_role = 'admin') as admin_user_count
    from {{ ref('stg_users') }}
    group by account_id

), active_subscriptions as (

    select
        account_id,
        count(*) as active_subscription_count,
        sum(monthly_recurring_revenue) as active_mrr
    from {{ ref('stg_subscriptions') }}
    where subscription_status = 'active'
    group by account_id

)

select
    accounts.account_id,
    accounts.company_name,
    accounts.industry,
    accounts.region_code,
    accounts.signup_date,
    coalesce(user_counts.registered_user_count, 0) as registered_user_count,
    coalesce(user_counts.admin_user_count, 0) as admin_user_count,
    coalesce(active_subscriptions.active_subscription_count, 0) as active_subscription_count,
    cast(coalesce(active_subscriptions.active_mrr, 0) as decimal(18, 2)) as active_mrr
from accounts
left join user_counts using (account_id)
left join active_subscriptions using (account_id)
