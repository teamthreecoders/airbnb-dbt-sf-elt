# airbnb_dbt

A dbt project on **Snowflake** that builds a medallion-style (bronze → silver → gold) analytics layer over Airbnb-like data: bookings, listings and hosts.

## Data flow

**Source:** `CORE_DB.RAW` tables `bookings`, `listings` and `hosts` (declared as `core_db_raw` in `models/sources/sources.yml`).

| Layer | Models | Materialization | Target schema | Description |
|---|---|---|---|---|
| Bronze | `src_bookings_vw`, `src_listings_vw`, `src_hosts_vw` | view | `SEMANTIC_DB.BRONZE` | Reads raw tables and de-duplicates with `QUALIFY ROW_NUMBER()` (latest `CREATED_AT` for hosts and listings; bookings are partitioned by `BOOKING_ID, BOOKING_DATE`). |
| Silver | `silver_bookings`, `silver_listings`, `silver_hosts` | table | `SEMANTIC_DB.SILVER` | Mostly passthrough of bronze. `silver_bookings` adds `TOTAL_FEE` (cleaning + service fee) and has an enforced column contract. |
| Silver | `silver_enriched` | ephemeral | none | Wide join of bookings, listings and hosts. Not yet referenced by any model. |
| Gold | `mart_*` | table | `SEMANTIC_DB.GOLD` | Business marts (below). |

### Lineage

```mermaid
flowchart LR
    subgraph RAW["CORE_DB.RAW (sources)"]
        r_b[(bookings)]
        r_l[(listings)]
        r_h[(hosts)]
    end

    subgraph BRONZE["SEMANTIC_DB.BRONZE (views)"]
        b_b[src_bookings_vw]
        b_l[src_listings_vw]
        b_h[src_hosts_vw]
    end

    subgraph SILVER["SEMANTIC_DB.SILVER (tables)"]
        s_b[silver_bookings]
        s_l[silver_listings]
        s_h[silver_hosts]
        s_e[["silver_enriched (ephemeral)"]]
    end

    subgraph GOLD["SEMANTIC_DB.GOLD (tables)"]
        m_bk[mart_booking_performance]
        m_rev[mart_revenue_performance]
        m_l[mart_listing_performance]
        m_h[mart_host_performance]
        m_g[mart_geographical_performance]
    end

    r_b --> b_b --> s_b
    r_l --> b_l --> s_l
    r_h --> b_h --> s_h

    s_b --> s_e
    s_l --> s_e
    s_h --> s_e

    s_b --> m_bk
    s_b --> m_rev
    s_b --> m_l
    s_l --> m_l
    s_b --> m_h
    s_l --> m_h
    s_h --> m_h
    s_b --> m_g
    s_l --> m_g
```

Generate the interactive version with `dbt docs generate && dbt docs serve` (Lineage Graph button).

### Gold marts
- `mart_booking_performance`: monthly booking counts, confirmation and cancellation rates.
- `mart_revenue_performance`: monthly confirmed revenue, fees and month-over-month growth.
- `mart_listing_performance`: per-listing booking metrics.
- `mart_host_performance`: per-host listing and booking metrics.
- `mart_geographical_performance`: rollup by city and country.

## Project layout
- `models/` – bronze, silver, gold and sources.
- `macros/generate_schema_name.sql` – uses the custom schema names (BRONZE/SILVER/GOLD) as-is instead of prefixing the target schema.
- `macros/logger.sql` – logging helper.
- `analyses/` – Jinja practice queries, including `sources/src_count_check.sql` (row counts across the three sources).
- `site/` – generated dbt docs output.

## Setup
Credentials come from environment variables referenced in `profiles.yml` (`dev_account`, `dev_user`, `dev_password`, `dev_role`, `dev_database`, `dev_schema`, `dev_warehouse`, `dev_threads`, `dev_type`). dbt does not read `.env` itself, so export it first:

```bash
cp .env.example .env   # fill in your values
set -a; source .env; set +a
```

Never commit `.env`.

## Usage
```bash
dbt debug                     # verify connection
dbt run                       # build all models
dbt test                      # run tests
dbt build --select gold       # build one layer
dbt docs generate && dbt docs serve
```

## Testing status
Currently only `unique` and `not_null` tests on the primary keys of the three bronze views. Silver and gold layers have no tests yet.

## Known issues / TODO
- Marts match status `'cancelled'`, while `silver.yml` mentions `canceled`. Verify the actual spelling in the data.
- Bookings de-dup partitions by `BOOKING_DATE` as well as `BOOKING_ID`, so a booking whose date changed may appear twice.
- Add tests and docs for silver and gold models, including `silver_enriched`.

## Resources
- [dbt docs](https://docs.getdbt.com/docs/introduction)
- [dbt Discourse](https://discourse.getdbt.com/)
- [dbt Slack community](https://community.getdbt.com/)
