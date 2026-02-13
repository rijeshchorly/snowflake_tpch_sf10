with source as (
    select * from {{ source('tpch', 'SUPPLIER') }}
),

renamed as (
    select
        s_suppkey           as supplier_key,
        s_name              as supplier_name,
        s_address           as supplier_address,
        s_nationkey         as nation_key,
        s_phone             as phone_number,
        s_acctbal           as account_balance,
        s_comment           as supplier_comment,

        case
            when s_acctbal < 0      then 'Negative'
            when s_acctbal < 2500   then 'Low'
            when s_acctbal < 7500   then 'Medium'
            else 'High'
        end                 as account_balance_tier

    from source
)

select * from renamed
