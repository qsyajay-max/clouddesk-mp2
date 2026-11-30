select
    user_id,
    created_date,
    last_login_date
from {{ ref('stg_users') }}
where last_login_date < created_date
