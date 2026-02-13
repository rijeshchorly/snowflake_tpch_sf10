with source as (
    select * from {{ source('tpch', 'ORDERS') }}
),

renamed as (
    select
        o_orderkey          as order_key,
        o_custkey           as customer_key,
        o_orderstatus       as status_code,
        o_totalprice        as total_price,
        o_orderdate         as order_date,
        o_orderpriority     as priority_code,
        o_clerk             as clerk_name,
        o_shippriority      as ship_priority,
        o_comment           as order_comment,

        -- Derived columns
        case o_orderstatus
            when 'O' then 'Open'
            when 'F' then 'Fulfilled'
            when 'P' then 'Pending'
            else 'Unknown'
        end                 as status_description,

        year(o_orderdate)   as order_year,
        month(o_orderdate)  as order_month,
        day(o_orderdate)    as order_day

    from source
)

select * from renamed
