{{ config(materialized='view') }}

with source as (
    -- 1. Grab the raw data and apply the limit first to save memory
    select * from {{ source('raw_data', 'yellow_tripdata') }} 
    where vendorid is not null
    limit 100000 
),

final as (
    -- 2. Apply all your renaming and casting logic here
    select 
        -- identifiers
        cast(vendorid as integer) as vendorid,
        ratecodeid,
        pulocationid,
        dolocationid,

        -- timestamps
        cast(tpep_pickup_datetime as timestamp) as pickup_datetime,
        cast(tpep_dropoff_datetime as timestamp) as dropoff_datetime,

        -- trip details
        store_and_fwd_flag,
        cast(passenger_count as integer) as passenger_count,
        cast(trip_distance as float) as trip_distance,
        cast(null as integer) as trip_type, 

        -- payment details
        cast(fare_amount as numeric) as fare_amount,
        cast(extra as numeric) as extra,
        cast(mta_tax as numeric) as mta_tax,
        cast(tip_amount as numeric) as tip_amount,
        cast(tolls_amount as numeric) as tolls_amount,
        cast(improvement_surcharge as numeric) as improvement_surcharge,
        cast(total_amount as numeric) as total_amount,
        cast(payment_type as integer) as payment_type

    from source
)

-- 3. The final output that dbt will use
select * from final