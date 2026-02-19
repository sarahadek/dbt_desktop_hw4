{{ config(materialized='view') }}

with source as (
    -- 1. Grab raw data and apply the limit EARLY to save your memory
    select * from {{ source('raw_data', 'green_tripdata') }}
    where vendorid is not null
    limit 100000
),

final as (
    -- 2. Clean and transform the data inside this block
    select 
        -- identifiers
        cast(vendorid as integer) as vendorid,
        ratecodeid,
        pulocationid,
        dolocationid,

        -- timestamps
        cast(lpep_pickup_datetime as timestamp) as pickup_datetime,
        cast(lpep_dropoff_datetime as timestamp) as dropoff_datetime,

        -- trip details
        store_and_fwd_flag,
        cast(passenger_count as integer) as passenger_count,
        cast(trip_distance as float) as trip_distance,
        cast(trip_type as integer) as trip_type,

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

-- 3. One final select to output the result
select * from final