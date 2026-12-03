
WITH listing_booking_metrics AS (

    SELECT
        LISTING_ID,

        COUNT(DISTINCT BOOKING_ID) AS TOTAL_BOOKINGS,

        COUNT(DISTINCT IFF(
            LOWER(TRIM(BOOKING_STATUS)) = 'confirmed',
            BOOKING_ID,
            NULL
        )) AS CONFIRMED_BOOKINGS,

        COUNT(DISTINCT IFF(
            LOWER(TRIM(BOOKING_STATUS)) = 'cancelled',
            BOOKING_ID,
            NULL
        )) AS CANCELLED_BOOKINGS,

        COUNT(DISTINCT IFF(
            LOWER(TRIM(BOOKING_STATUS)) = 'pending',
            BOOKING_ID,
            NULL
        )) AS PENDING_BOOKINGS,

        SUM(IFF(
            LOWER(TRIM(BOOKING_STATUS)) = 'confirmed',
            BOOKING_AMOUNT,
            0
        )) AS CONFIRMED_BOOKING_AMOUNT,

        AVG(IFF(
            LOWER(TRIM(BOOKING_STATUS)) = 'confirmed',
            NIGHTS_BOOKED,
            NULL
        )) AS AVG_NIGHTS_BOOKED

    FROM {{ ref('silver_bookings') }}

    GROUP BY LISTING_ID

)

SELECT
    l.LISTING_ID,
    l.HOST_ID,

    l.PROPERTY_TYPE,
    l.ROOM_TYPE,

    l.CITY,
    l.COUNTRY,

    l.ACCOMMODATES,
    l.BEDROOMS,
    l.BATHROOMS,
    l.PRICE_PER_NIGHT,

    COALESCE(b.TOTAL_BOOKINGS, 0) AS TOTAL_BOOKINGS,
    COALESCE(b.CONFIRMED_BOOKINGS, 0) AS CONFIRMED_BOOKINGS,
    COALESCE(b.CANCELLED_BOOKINGS, 0) AS CANCELLED_BOOKINGS,
    COALESCE(b.PENDING_BOOKINGS, 0) AS PENDING_BOOKINGS,

    COALESCE(b.CONFIRMED_BOOKING_AMOUNT, 0)
        AS CONFIRMED_BOOKING_AMOUNT,

    ROUND(b.AVG_NIGHTS_BOOKED, 2) AS AVG_NIGHTS_BOOKED,

    ROUND(
        DIV0NULL(
            COALESCE(b.CANCELLED_BOOKINGS, 0),
            COALESCE(b.TOTAL_BOOKINGS, 0)
        ) * 100,
        2
    ) AS CANCELLATION_RATE_PCT

FROM {{ ref('silver_listings') }} l

LEFT JOIN listing_booking_metrics b
    ON l.LISTING_ID = b.LISTING_ID
