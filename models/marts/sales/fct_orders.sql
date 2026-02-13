with orders as (
    select * from {{ ref('stg_tpch__orders') }}
),

lineitems as (
    select * from {{ ref('stg_tpch__lineitems') }}
),

customers as (
    select * from {{ ref('stg_tpch__customers') }}
),

nations as (
    select * from {{ ref('stg_tpch__nations') }}
),

regions as (
    select * from {{ ref('stg_tpch__regions') }}
),

-- Aggregate line items to order level
order_lineitems as (
    select
        order_key,
        count(*)                        as line_item_count,
        sum(quantity)                   as total_quantity,
        sum(extended_price)             as gross_revenue,
        sum(discount_amount)            as total_discount,
        sum(discounted_price)           as net_revenue,
        sum(net_price)                  as revenue_after_tax,
        avg(discount_percentage)        as avg_discount_pct,
        sum(case when is_on_time then 1 else 0 end) as on_time_items,
        sum(case when return_flag = 'Returned' then 1 else 0 end) as returned_items,
        min(ship_date)                  as first_ship_date,
        max(ship_date)                  as last_ship_date,
        min(receipt_date)               as first_receipt_date,
        max(receipt_date)               as last_receipt_date
    from lineitems
    group by order_key
),

final as (
    select
        -- Keys
        o.order_key,
        o.customer_key,
        n.nation_key,
        r.region_key,

        -- Order attributes
        o.status_code,
        o.status_description,
        o.priority_code,
        o.clerk_name,
        o.ship_priority,

        -- Customer attributes
        c.customer_name,
        c.market_segment,
        c.account_balance_tier,
        n.nation_name,
        r.region_name,

        -- Dates
        o.order_date,
        o.order_year,
        o.order_month,
        ol.first_ship_date,
        ol.last_ship_date,
        ol.first_receipt_date,
        ol.last_receipt_date,

        -- Financial metrics
        o.total_price                   as order_total_price,
        ol.gross_revenue,
        ol.total_discount,
        ol.net_revenue,
        ol.revenue_after_tax,
        ol.avg_discount_pct,

        -- Order metrics
        ol.line_item_count,
        ol.total_quantity,
        ol.on_time_items,
        ol.returned_items,

        -- Calculated
        round(ol.on_time_items / nullif(ol.line_item_count, 0) * 100, 2) as on_time_pct,
        round(ol.returned_items / nullif(ol.line_item_count, 0) * 100, 2) as return_rate_pct

    from orders o
    left join order_lineitems ol on o.order_key = ol.order_key
    left join customers c on o.customer_key = c.customer_key
    left join nations n on c.nation_key = n.nation_key
    left join regions r on n.region_key = r.region_key
)

select * from final
