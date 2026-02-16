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
cast(payment_type as integer) as payment_type,


from {{ source('raw_data', 'green_tripdata') }}
where vendorid is not null

-- inside stg_green_tripdata.sql AND stg_yellow_tripdata.sql
with source as (
    select * from {{ source('raw_data', 'green_tripdata') }} -- or yellow
),

final as (
    select * from source
    -- ADD THIS LINE:
    limit 100000 
)

select * from final