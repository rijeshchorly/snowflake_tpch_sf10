-- Customer Segment Metrics
with customer_metrics as (
    select
        region_name,
        nation_name,
        market_segment,
        customer_value_tier,
        activity_status,

        count(distinct customer_key)            as total_customers,
        avg(lifetime_net_revenue)               as avg_lifetime_value,
        sum(lifetime_net_revenue)               as total_lifetime_value,
        avg(total_orders)                       as avg_orders_per_customer,
        avg(avg_order_value)                    as avg_order_value,
        avg(customer_tenure_days)               as avg_tenure_days,
        avg(return_rate_pct)                    as avg_return_rate,
        avg(avg_on_time_pct)                    as avg_on_time_pct,
        sum(case when activity_status = 'Active' then 1 else 0 end)     as active_customers,
        sum(case when activity_status = 'Lapsed' then 1 else 0 end)     as lapsed_customers,
        sum(case when activity_status = 'Inactive' then 1 else 0 end)   as inactive_customers

    from {{ ref('dim_customers') }}
    group by
        region_name,
        nation_name,
        market_segment,
        customer_value_tier,
        activity_status
)

select * from customer_metrics
