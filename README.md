# TPCH dbt Project

A full dbt Core project built on Snowflake's TPCH_SF10 sample dataset covering Sales & Revenue, Customer Analysis, and Supply Chain analytics.

## Project Structure

```
tpch_dbt/
├── models/
│   ├── staging/
│   │   └── tpch/                    # Raw source cleaning and renaming
│   │       ├── _tpch__sources.yml   # Source definitions and tests
│   │       ├── stg_tpch__orders.sql
│   │       ├── stg_tpch__lineitems.sql
│   │       ├── stg_tpch__customers.sql
│   │       ├── stg_tpch__parts.sql
│   │       ├── stg_tpch__suppliers.sql
│   │       ├── stg_tpch__partsupp.sql
│   │       ├── stg_tpch__nations.sql
│   │       └── stg_tpch__regions.sql
│   ├── marts/
│   │   ├── sales/                   # Sales & Revenue models
│   │   │   ├── fct_orders.sql
│   │   │   └── fct_order_items.sql
│   │   ├── customers/               # Customer analytics
│   │   │   └── dim_customers.sql
│   │   └── supply_chain/            # Supply chain models
│   │       └── dim_suppliers.sql
│   └── metrics/                     # Aggregated metric tables
│       ├── monthly_sales_metrics.sql
│       ├── customer_segment_metrics.sql
│       └── supply_chain_metrics.sql
├── macros/
│   └── custom_macros.sql
├── tests/
├── dbt_project.yml
└── profiles.yml
```

## Setup

### 1. Configure your profile
Edit `profiles.yml` with your Snowflake credentials:
```yaml
account: YOUR_ACCOUNT_IDENTIFIER   # e.g. xy12345.us-east-1
user: YOUR_USERNAME
password: YOUR_PASSWORD
role: YOUR_ROLE
warehouse: YOUR_WAREHOUSE
```

Copy profiles.yml to ~/.dbt/profiles.yml:
```bash
cp profiles.yml ~/.dbt/profiles.yml
```

### 2. Install dependencies
```bash
pip install dbt-snowflake
```

### 3. Test connection
```bash
dbt debug
```

### 4. Run the project
```bash
# Run all models
dbt run

# Run only staging
dbt run --select staging

# Run only marts
dbt run --select marts

# Run a specific model and its dependencies
dbt run --select +fct_orders
```

### 5. Run tests
```bash
dbt test
```

### 6. Generate and serve documentation
```bash
dbt docs generate
dbt docs serve
```

## Data Sources

All data sourced from `SNOWFLAKE_SAMPLE_DATA.TPCH_SF10`:

| Table     | Description                        | Rows (approx) |
|-----------|------------------------------------|---------------|
| ORDERS    | Customer orders                    | 15M           |
| LINEITEM  | Order line items                   | 60M           |
| CUSTOMER  | Customer master data               | 1.5M          |
| PART      | Parts catalog                      | 2M            |
| SUPPLIER  | Supplier master data               | 100K          |
| PARTSUPP  | Part-supplier relationships        | 800K          |
| NATION    | Nation reference                   | 25            |
| REGION    | Region reference                   | 5             |

## Model Materializations

| Layer    | Materialization | Schema          |
|----------|----------------|-----------------|
| Staging  | View           | `<target>_staging`  |
| Marts    | Table          | `<target>_marts`    |
| Metrics  | Table          | `<target>_metrics`  |

## Key Metrics Available

**Sales:**
- Gross/Net Revenue, Discounts, Revenue after Tax
- Month-over-month growth
- On-time delivery rates, Return rates

**Customers:**
- Lifetime Value, Customer tiers (Platinum/Gold/Silver/Bronze)
- Activity status (Active/Lapsed/Inactive)
- Segment analysis by region and market

**Supply Chain:**
- Supplier performance tiers (Strategic/Preferred/Approved/Standard)
- Inventory value and availability
- Delivery performance and return rates
