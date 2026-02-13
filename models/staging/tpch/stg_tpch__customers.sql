with source as (
    select * from {{ source('tpch', 'CUSTOMER') }}
),

renamed as (
    select
        c_custkey           as customer_key,
        c_name              as customer_name,
        c_address           as customer_address,
        c_nationkey         as nation_key,
        c_phone             as phone_number,
        c_acctbal           as account_balance,
        c_mktsegment        as market_segment,
        c_comment           as customer_comment,

        -- Derived columns
        case
            when c_acctbal < 0      then 'Negative'
            when c_acctbal = 0      then 'Zero'
            when c_acctbal < 1000   then 'Low'
            when c_acctbal < 5000   then 'Medium'
            else 'High'
        end                 as account_balance_tier

    from source
)

select * from renamed
