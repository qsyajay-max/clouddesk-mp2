# CloudDesk Mini Project 2

CloudDesk is a B2B SaaS company. This dbt project turns its account,
subscription, user and support ticket extracts into analytics tables for
support and customer reporting. It runs locally with dbt Core and DuckDB.

## Run from the project root

Use Python 3.12. The DuckDB file is created in the current directory. The
checked-in `profiles.yml` uses a local connection with no credentials.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python scripts/load_raw.py
dbt debug --profiles-dir .
dbt run --profiles-dir .
dbt test --profiles-dir .
dbt snapshot --profiles-dir .
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .
```

On Windows, create the environment with `py -3.12 -m venv .venv`.
Once the environment is active, the remaining commands are the same. You can
also call `.\.venv\Scripts\python.exe` and `.\.venv\Scripts\dbt.exe` directly
in PowerShell. To use a different local database, set `CLOUDDESK_DB_PATH`
before loading the data or running dbt.

The loader replaces the four current raw tables in one transaction. dbt
staging models use `source()` to read those relations. All downstream dbt
models, data tests and the snapshot use `ref()` for their dependencies.

## Models and grain

| Layer | Model | Grain and purpose |
| --- | --- | --- |
| Staging | `stg_accounts` | One row per account. Standardizes region codes and types account dates. |
| Staging | `stg_subscriptions` | One row per subscription in the extract. Standardizes status and plan, stores MRR as a decimal, and types the update timestamp. |
| Staging | `stg_users` | One row per user. Normalizes role and email. Blank last-login dates stay NULL. |
| Staging | `stg_tickets` | One row per ticket. Cleans priority and status and parses timestamps. Open tickets retain a NULL close time. |
| Intermediate | `int_account_activity` | One row per account. Aggregates users and active subscriptions separately before joining to accounts. |
| Intermediate | `int_ticket_lifecycle` | One row per ticket. Derives the opening date, open flag and elapsed hours between opening and closing. |
| Mart table | `dim_account` | One row per account. Supplies company, industry and region, plus registered users, admins, active subscriptions and active MRR. |
| Mart table | `fct_tickets` | One row per ticket. Supplies ticket counts, backlog and resolution time. `account_id` joins it to the account dimension. |
| Snapshot | `subscription_history` | One row per observed version of a subscription. |

The account dimension reports missing industry as `Unknown`. The facts preserve
missing resolution time for open tickets, so an average of `resolution_hours`
uses tickets with a close time. Active MRR uses the source's unspecified
monetary units. Aggregate active MRR at account grain to avoid repeating it
across multiple tickets.

## Data quality

The 28 data tests cover keys, required fields, allowed values, referential
integrity and ticket lifecycle. Each generic test has a comment explaining the
specific downstream impact in `models/staging/_staging.yml` or
`models/marts/_marts.yml`. The singular test in `tests/assert_ticket_lifecycle.sql`
returns any open ticket with a close time, any closed or resolved ticket without
a close time, or any ticket closed before it opened. Each returned row represents
a failure that can corrupt backlog counts or resolution-time reporting.

## Subscription history

The snapshot uses the timestamp strategy with `subscription_id` as its unique
key and `updated_at` as its change signal. The source must advance
`updated_at` when a subscription changes. A new version starts at the new
source timestamp, and the old version ends at that same timestamp. The
current version has `dbt_valid_to` set to NULL. Run the snapshot after each
source refresh to capture the versions the pipeline observes. The initial
extract supplies a baseline of 70 current versions. The source provides no
prior extracts, and source deletions are not captured by this configuration.

## Checks on the supplied extracts

| Check | Result |
| --- | ---: |
| Models created | 8 |
| Data tests passed | 28 |
| Ticket facts | 600 |
| Open tickets | 170 |
| Tickets with a resolution time | 430 |
| Average resolution time among tickets with a close time | 117.20 hours |
| Account dimension rows | 60 |
| Registered users across accounts | 301 |
| Active subscriptions across accounts | 58 |
| Active MRR across accounts | 1,362,542.00 |
| Initial subscription history rows | 70 |

A separate verification copy changed subscription 1's MRR from 299.00 to
399.00 and advanced its update timestamp. The snapshot stored both versions,
closed the original version at the new timestamp, and kept one current
version. Running the snapshot again without changes added no extra version.
