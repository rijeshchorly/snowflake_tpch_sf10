-- Supply Chain Performance Metrics
with supply_chain_metrics as (
    select
        region_name,
        nation_name,
        supplier_tier,

        count(distinct supplier_key)            as total_suppliers,
        sum(total_revenue)                      as total_revenue,
        avg(avg_margin_pct)                     as avg_margin_pct,
        avg(on_time_delivery_pct)               as avg_on_time_pct,
        avg(return_rate_pct)                    as avg_return_rate,
        avg(avg_days_to_receive)                as avg_days_to_receive,
        avg(avg_days_late)                      as avg_days_late,
        sum(total_inventory_units)              as total_inventory_units,
        sum(total_inventory_value)              as total_inventory_value,
        avg(unique_parts_supplied)              as avg_parts_per_supplier

    from {{ ref('dim_suppliers') }}
    group by
        region_name,
        nation_name,
        supplier_tier
)

select * from supply_chain_metrics
