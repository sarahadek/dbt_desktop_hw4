{{ config(materialized='table') }}

with trips_unioned as (
    select * from {{ ref('int_trips_unioned') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'vendorid', 
            'pickup_datetime', 
            'pulocationid'
        ]) }} as trip_id,
        
        *,
        
        case payment_type
            when 1 then 'Credit card'
            when 2 then 'Cash'
            when 3 then 'No charge'
            when 4 then 'Dispute'
            when 5 then 'Unknown'
            when 6 then 'Voided trip'
            else 'Empty'
        end as payment_type_description,

        row_number() over(
            partition by vendorid, pickup_datetime, pulocationid 
            order by pickup_datetime
        ) as rn

    from trips_unioned
)

-- Use EXCLUDE instead of EXCEPT for better DuckDB compatibility
select 
    trip_id,
    vendorid,
    pickup_datetime,
    -- ... list all columns here ...
    payment_type_description
from final
where rn = 1