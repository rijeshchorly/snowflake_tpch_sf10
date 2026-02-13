with suppliers as (
    select * from {{ ref('stg_tpch__suppliers') }}
),

nations as (
    select * from {{ ref('stg_tpch__nations') }}
),

regions as (
    select * from {{ ref('stg_tpch__regions') }}
),

partsupp as (
    select * from {{ ref('stg_tpch__partsupp') }}
),

-- Aggregate supplier performance from order items
supplier_performance as (
    select
        supplier_key,
        count(distinct order_key)               as total_orders,
        count(*)                                as total_line_items,
        sum(quantity)                           as total_quantity_supplied,
        sum(extended_price)                     as total_revenue,
        sum(gross_margin)                       as total_gross_margin,
        avg(gross_margin_pct)                   as avg_margin_pct,
        sum(case when is_on_time then 1 else 0 end) as on_time_deliveries,
        sum(case when return_status = 'Returned' then 1 else 0 end) as total_returns,
        avg(days_to_receive)                    as avg_days_to_receive,
        avg(days_late)                          as avg_days_late
    from {{ ref('fct_order_items') }}
    group by supplier_key
),

-- Inventory summary per supplier
supplier_inventory as (
    select
        supplier_key,
        count(distinct part_key)                as unique_parts_supplied,
        sum(available_quantity)                 as total_inventory_units,
        sum(total_inventory_value)              as total_inventory_value,
        avg(supply_cost)                        as avg_supply_cost
    from partsupp
    group by supplier_key
),

final as (
    select
        -- Supplier identity
        s.supplier_key,
        s.supplier_name,
        s.supplier_address,
        s.phone_number,
        s.account_balance,
        s.account_balance_tier,

        -- Geography
        n.nation_name,
        r.region_name,

        -- Performance metrics
        sp.total_orders,
        sp.total_line_items,
        sp.total_quantity_supplied,
        sp.total_revenue,
        sp.total_gross_margin,
        round(sp.avg_margin_pct, 2)             as avg_margin_pct,
        sp.on_time_deliveries,
        round(
            sp.on_time_deliveries / nullif(sp.total_line_items, 0) * 100, 2
        )                                       as on_time_delivery_pct,
        sp.total_returns,
        round(
            sp.total_returns / nullif(sp.total_line_items, 0) * 100, 2
        )                                       as return_rate_pct,
        round(sp.avg_days_to_receive, 1)        as avg_days_to_receive,
        round(sp.avg_days_late, 1)              as avg_days_late,

        -- Inventory
        si.unique_parts_supplied,
        si.total_inventory_units,
        si.total_inventory_value,
        round(si.avg_supply_cost, 2)            as avg_supply_cost,

        -- Supplier tier
        case
            when sp.total_revenue >= 5000000    then 'Strategic'
            when sp.total_revenue >= 1000000    then 'Preferred'
            when sp.total_revenue >= 100000     then 'Approved'
            else 'Standard'
        end                                     as supplier_tier

    from suppliers s
    left join nations n         on s.nation_key = n.nation_key
    left join regions r         on n.region_key = r.region_key
    left join supplier_performance sp on s.supplier_key = sp.supplier_key
    left join supplier_inventory si on s.supplier_key = si.supplier_key
)

select * from final
