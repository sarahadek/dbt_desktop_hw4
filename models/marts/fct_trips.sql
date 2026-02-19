{{ config(materialized='table') }}

with trips_unioned as (
    select * from {{ ref('int_trips_unioned') }}
),

dim_zones as (
    select * from {{ ref('dim_location') }}
    where borough != 'Unknown'
),

-- 1. Create the surrogate key FIRST inside the CTE
trips_with_ids as (
    select 
        *,
        {{ dbt_utils.generate_surrogate_key([
            'vendorid', 
            'pickup_datetime', 
            'dropoff_datetime', 
            'pulocationid', 
            'dolocationid',
            'passenger_count'
        ]) }} as trip_id
    from trips_unioned
),

-- 2. Deduplicate based on that new trip_id
deduplicated_trips as (
    select 
        *
    from (
        select 
            *,
            row_number() over (
                partition by trip_id 
                order by pickup_datetime
            ) as rn
        from trips_with_ids
    )
    where rn = 1
),

-- 3. Final Join
final as (
    select 
        t.trip_id,
        t.vendorid,
        t.ratecodeid,
        t.pulocationid,
        t.dolocationid,
        t.pickup_datetime,
        t.dropoff_datetime,
        t.store_and_fwd_flag,
        t.passenger_count,
        t.trip_distance,
        t.trip_type,
        t.fare_amount,
        t.extra,
        t.mta_tax,
        t.tip_amount,
        t.tolls_amount,
        t.improvement_surcharge,
        t.total_amount,
        t.payment_type,
        
        pickup_zone.borough as pickup_borough,
        pickup_zone.zone as pickup_zone,
        dropoff_zone.borough as dropoff_borough,
        dropoff_zone.zone as dropoff_zone

    from deduplicated_trips t
    inner join dim_zones as pickup_zone
        on t.pulocationid = pickup_zone.locationid
    inner join dim_zones as dropoff_zone
        on t.dolocationid = dropoff_zone.locationid
)

select * from final