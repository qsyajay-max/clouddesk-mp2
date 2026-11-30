select
    ticket_id,
    account_id,
    opened_date,
    opened_at,
    closed_at,
    ticket_priority,
    ticket_category,
    ticket_status,
    is_open,
    resolution_hours
from {{ ref('int_ticket_lifecycle') }}
