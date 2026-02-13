-- Monthly Sales Metrics
with monthly_sales as (
    select
        order_year,
        order_month,
        region_name,
        nation_name,
        market_segment,
        priority_code,

        count(distinct order_key)           as total_orders,
        count(distinct customer_key)        as unique_customers,
        sum(gross_revenue)                  as gross_revenue,
        sum(total_discount)                 as total_discounts,
        sum(net_revenue)                    as net_revenue,
        sum(revenue_after_tax)              as revenue_after_tax,
        sum(total_quantity)                 as total_quantity,
        sum(line_item_count)                as total_line_items,
        avg(order_total_price)              as avg_order_value,
        sum(returned_items)                 as total_returns,
        avg(on_time_pct)                    as avg_on_time_pct

    from {{ ref('fct_orders') }}
    group by
        order_year,
        order_month,
        region_name,
        nation_name,
        market_segment,
        priority_code
),

-- Add month-over-month calculations
with_mom as (
    select
        *,
        lag(gross_revenue) over (
            partition by region_name, nation_name, market_segment
            order by order_year, order_month
        )                                   as prev_month_gross_revenue,

        lag(total_orders) over (
            partition by region_name, nation_name, market_segment
            order by order_year, order_month
        )                                   as prev_month_orders

    from monthly_sales
),

final as (
    select
        *,
        round(
            (gross_revenue - prev_month_gross_revenue)
            / nullif(prev_month_gross_revenue, 0) * 100, 2
        )                                   as revenue_mom_pct,

        round(
            (total_orders - prev_month_orders)
            / nullif(prev_month_orders, 0) * 100, 2
        )                                   as orders_mom_pct

    from with_mom
)

select * from final
