-- Open tickets must lack a close time, and closed or resolved tickets must end
-- at or after the opening time. Inconsistent rows distort both backlog totals
-- and average resolution time by priority.
select
    ticket_id,
    ticket_status,
    opened_at,
    closed_at
from {{ ref('fct_tickets') }}
where
    (ticket_status = 'open' and closed_at is not null)
    or (ticket_status in ('closed', 'resolved') and closed_at is null)
    or closed_at < opened_at
