{{ config(materialized = "ephemeral" )}}

with bookings
as (
    select * FROM {{ ref('silver_bookings') }}
),
listings  as (
    select * FROM {{ ref('silver_listings') }}
),
hosts  as (
    select * FROM {{ ref('silver_hosts') }}
)
select 
b.BOOKING_ID,
b.BOOKING_DATE,
b.NIGHTS_BOOKED,
b.BOOKING_AMOUNT,
b.CLEANING_FEE,
b.SERVICE_FEE,
b.BOOKING_STATUS,
b.CREATED_AT as bookings_created_at,

l.LISTING_ID,
l.PROPERTY_TYPE,
l.ROOM_TYPE,
l.CITY,
l.COUNTRY,
l.ACCOMMODATES,
l.BEDROOMS,
l.BATHROOMS,
l.PRICE_PER_NIGHT,
l.CREATED_AT as listings_created_at,

h.HOST_ID,
h.HOST_NAME,
h.HOST_SINCE,
h.IS_SUPERHOST,
h.RESPONSE_RATE,
h.CREATED_AT as hosts_created_at

from bookings b
LEFT JOIN listings l
ON (b.LISTING_ID = l.LISTING_ID)
LEFT JOIN hosts h
ON (
l.host_id = h.HOST_ID )
ORDER BY BOOKING_DATE desc