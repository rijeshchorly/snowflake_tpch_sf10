with source as (
    select * from {{ source('tpch', 'PARTSUPP') }}
),

renamed as (
    select
        ps_partkey          as part_key,
        ps_suppkey          as supplier_key,
        ps_availqty         as available_quantity,
        ps_supplycost       as supply_cost,
        ps_comment          as partsupp_comment,

        -- Derived
        round(ps_supplycost * ps_availqty, 2) as total_inventory_value

    from source
)

select * from renamed
