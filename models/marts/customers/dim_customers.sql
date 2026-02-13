with customers as (
    select * from {{ ref('stg_tpch__customers') }}
),

nations as (
    select * from {{ ref('stg_tpch__nations') }}
),

regions as (
    select * from {{ ref('stg_tpch__regions') }}
),

-- Get order stats per customer
customer_orders as (
    select
        customer_key,
        count(distinct order_key)           as total_orders,
        min(order_date)                     as first_order_date,
        max(order_date)                     as last_order_date,
        sum(gross_revenue)                  as lifetime_gross_revenue,
        sum(net_revenue)                    as lifetime_net_revenue,
        avg(gross_revenue)                  as avg_order_value,
        sum(total_quantity)                 as lifetime_quantity,
        sum(returned_items)                 as total_returned_items,
        sum(line_item_count)                as total_line_items,
        round(avg(on_time_pct), 2)          as avg_on_time_pct
    from {{ ref('fct_orders') }}
    group by customer_key
),

final as (
    select
        -- Customer identity
        c.customer_key,
        c.customer_name,
        c.customer_address,
        c.phone_number,
        c.market_segment,
        c.account_balance,
        c.account_balance_tier,

        -- Geography
        n.nation_name,
        r.region_name,

        -- Order history
        co.total_orders,
        co.first_order_date,
        co.last_order_date,
        datediff('day', co.first_order_date, co.last_order_date) as customer_tenure_days,
        co.lifetime_gross_revenue,
        co.lifetime_net_revenue,
        co.avg_order_value,
        co.lifetime_quantity,
        co.total_returned_items,
        co.total_line_items,
        co.avg_on_time_pct,

        -- Return rate
        round(
            co.total_returned_items / nullif(co.total_line_items, 0) * 100, 2
        )                                   as return_rate_pct,

        -- Customer value tier
        case
            when co.lifetime_net_revenue >= 1000000  then 'Platinum'
            when co.lifetime_net_revenue >= 500000   then 'Gold'
            when co.lifetime_net_revenue >= 100000   then 'Silver'
            else 'Bronze'
        end                                 as customer_value_tier,

        -- Activity status
        case
            when co.last_order_date >= dateadd('year', -1, current_date) then 'Active'
            when co.last_order_date >= dateadd('year', -3, current_date) then 'Lapsed'
            else 'Inactive'
        end                                 as activity_status

    from customers c
    left join nations n on c.nation_key = n.nation_key
    left join regions r on n.region_key = r.region_key
    left join customer_orders co on c.customer_key = co.customer_key
)

select * from final
