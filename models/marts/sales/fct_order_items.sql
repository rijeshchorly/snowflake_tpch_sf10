with lineitems as (
    select * from {{ ref('stg_tpch__lineitems') }}
),

orders as (
    select * from {{ ref('stg_tpch__orders') }}
),

parts as (
    select * from {{ ref('stg_tpch__parts') }}
),

suppliers as (
    select * from {{ ref('stg_tpch__suppliers') }}
),

partsupp as (
    select * from {{ ref('stg_tpch__partsupp') }}
),

nations as (
    select * from {{ ref('stg_tpch__nations') }}
),

final as (
    select
        -- Keys
        l.order_key,
        l.part_key,
        l.supplier_key,
        l.line_number,
        o.customer_key,

        -- Order attributes
        o.order_date,
        o.order_year,
        o.order_month,
        o.priority_code,
        o.status_description        as order_status,

        -- Part attributes
        p.part_name,
        p.brand,
        p.part_type,
        p.part_category,
        p.part_subcategory,
        p.container_type,
        p.retail_price,

        -- Supplier attributes
        s.supplier_name,
        n.nation_name               as supplier_nation,

        -- Line item attributes
        l.quantity,
        l.extended_price,
        l.discount_percentage,
        l.discount_amount,
        l.discounted_price,
        l.net_price,
        l.tax_rate,
        l.ship_mode,
        l.ship_date,
        l.commit_date,
        l.receipt_date,
        l.return_flag,
        l.return_status,
        l.is_on_time,
        l.days_to_receive,
        l.days_late,

        -- Supply chain
        ps.supply_cost,
        ps.available_quantity,
        round(l.discounted_price - (ps.supply_cost * l.quantity), 2) as gross_margin,
        round(
            (l.discounted_price - (ps.supply_cost * l.quantity))
            / nullif(l.discounted_price, 0) * 100, 2
        )                           as gross_margin_pct

    from lineitems l
    left join orders o          on l.order_key = o.order_key
    left join parts p           on l.part_key = p.part_key
    left join suppliers s       on l.supplier_key = s.supplier_key
    left join nations n         on s.nation_key = n.nation_key
    left join partsupp ps       on l.part_key = ps.part_key
                                and l.supplier_key = ps.supplier_key
)

select * from final
