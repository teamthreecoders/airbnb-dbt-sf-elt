
WITH listing_metrics AS (

    SELECT
        LISTING_ID,
        HOST_ID
    FROM {{ ref('silver_listings') }}

),

host_booking_metrics AS (

    SELECT
        l.HOST_ID,

        COUNT(DISTINCT b.BOOKING_ID) AS TOTAL_BOOKINGS,

        COUNT(DISTINCT IFF(
            LOWER(TRIM(b.BOOKING_STATUS)) = 'confirmed',
            b.BOOKING_ID,
            NULL
        )) AS CONFIRMED_BOOKINGS,

        COUNT(DISTINCT IFF(
            LOWER(TRIM(b.BOOKING_STATUS)) = 'cancelled',
            b.BOOKING_ID,
            NULL
        )) AS CANCELLED_BOOKINGS,

        SUM(IFF(
            LOWER(TRIM(b.BOOKING_STATUS)) = 'confirmed',
            b.BOOKING_AMOUNT,
            0
        )) AS CONFIRMED_BOOKING_AMOUNT,

        AVG(IFF(
            LOWER(TRIM(b.BOOKING_STATUS)) = 'confirmed',
            b.BOOKING_AMOUNT,
            NULL
        )) AS AVG_BOOKING_VALUE,

        AVG(IFF(
            LOWER(TRIM(b.BOOKING_STATUS)) = 'confirmed',
            b.NIGHTS_BOOKED,
            NULL
        )) AS AVG_NIGHTS_BOOKED

    FROM listing_metrics l

    LEFT JOIN {{ ref('silver_bookings') }} b
        ON l.LISTING_ID = b.LISTING_ID

    GROUP BY l.HOST_ID

),

host_listing_counts AS (

    SELECT
        HOST_ID,
        COUNT(DISTINCT LISTING_ID) AS TOTAL_LISTINGS
    FROM {{ ref('silver_listings') }}
    GROUP BY HOST_ID

)

SELECT
    h.HOST_ID,
    h.HOST_NAME,
    h.HOST_SINCE,
    h.IS_SUPERHOST,
    h.RESPONSE_RATE,

    COALESCE(l.TOTAL_LISTINGS, 0) AS TOTAL_LISTINGS,

    COALESCE(b.TOTAL_BOOKINGS, 0) AS TOTAL_BOOKINGS,
    COALESCE(b.CONFIRMED_BOOKINGS, 0) AS CONFIRMED_BOOKINGS,
    COALESCE(b.CANCELLED_BOOKINGS, 0) AS CANCELLED_BOOKINGS,

    COALESCE(b.CONFIRMED_BOOKING_AMOUNT, 0)
        AS CONFIRMED_BOOKING_AMOUNT,

    ROUND(b.AVG_BOOKING_VALUE, 2) AS AVG_BOOKING_VALUE,

    ROUND(b.AVG_NIGHTS_BOOKED, 2) AS AVG_NIGHTS_BOOKED,

    ROUND(
        DIV0NULL(
            COALESCE(b.CANCELLED_BOOKINGS, 0),
            COALESCE(b.TOTAL_BOOKINGS, 0)
        ) * 100,
        2
    ) AS CANCELLATION_RATE_PCT

FROM {{ ref('silver_hosts') }} h

LEFT JOIN host_listing_counts l
    ON h.HOST_ID = l.HOST_ID

LEFT JOIN host_booking_metrics b
    ON h.HOST_ID = b.HOST_ID
