select
    cast(trim(ticket_id) as bigint) as ticket_id,
    cast(trim(account_id) as bigint) as account_id,
    cast(nullif(trim(opened_at), '') as timestamp) as opened_at,
    cast(nullif(trim(closed_at), '') as timestamp) as closed_at,
    lower(nullif(trim(priority), '')) as ticket_priority,
    lower(nullif(trim(category), '')) as ticket_category,
    lower(nullif(trim(status), '')) as ticket_status,
    cast(nullif(trim(updated_at), '') as timestamp) as updated_at
from {{ source('clouddesk_raw', 'tickets') }}
