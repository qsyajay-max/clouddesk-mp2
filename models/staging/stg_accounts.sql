select
    cast(trim(account_id) as bigint) as account_id,
    nullif(trim(company_name), '') as company_name,
    nullif(trim(industry), '') as industry,
    upper(nullif(trim(region), '')) as region_code,
    cast(nullif(trim(signup_date), '') as date) as signup_date,
    cast(nullif(trim(updated_at), '') as timestamp) as updated_at
from {{ source('clouddesk_raw', 'accounts') }}
