with source as (
    select * from {{ source('tpch', 'LINEITEM') }}
),

renamed as (
    select
        l_orderkey          as order_key,
        l_partkey           as part_key,
        l_suppkey           as supplier_key,
        l_linenumber        as line_number,
        l_quantity          as quantity,
        l_extendedprice     as extended_price,
        l_discount          as discount_percentage,
        l_tax               as tax_rate,
        l_returnflag        as return_flag,
        l_linestatus        as line_status,
        l_shipdate          as ship_date,
        l_commitdate        as commit_date,
        l_receiptdate       as receipt_date,
        l_shipinstruct      as ship_instructions,
        l_shipmode          as ship_mode,
        l_comment           as line_comment,

        -- Derived financial columns
        round(l_extendedprice * (1 - l_discount), 2)            as discounted_price,
        round(l_extendedprice * (1 - l_discount) * (1 + l_tax), 2) as net_price,
        round(l_extendedprice * l_discount, 2)                  as discount_amount,

        -- Delivery performance
        datediff('day', l_shipdate, l_receiptdate)              as days_to_receive,
        datediff('day', l_commitdate, l_receiptdate)            as days_late,

        case
            when l_receiptdate <= l_commitdate then true
            else false
        end                                                      as is_on_time,

        case l_returnflag
            when 'R' then 'Returned'
            when 'A' then 'Accepted'
            when 'N' then 'None'
            else 'Unknown'
        end                                                      as return_status

    from source
)

select * from renamed
