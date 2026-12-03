
WITH listing_booking_metrics AS (

    SELECT
        LISTING_ID,

        COUNT(DISTINCT BOOKING_ID) AS TOTAL_BOOKINGS,

        COUNT(DISTINCT IFF(
            LOWER(TRIM(BOOKING_STATUS)) = 'confirmed',
            BOOKING_ID,
            NULL
        )) AS CONFIRMED_BOOKINGS,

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
    l.CITY,
    l.COUNTRY,

    COUNT(DISTINCT l.LISTING_ID) AS TOTAL_LISTINGS,

    COUNT(DISTINCT l.HOST_ID) AS TOTAL_HOSTS,

    SUM(COALESCE(b.TOTAL_BOOKINGS, 0)) AS TOTAL_BOOKINGS,

    SUM(COALESCE(b.CONFIRMED_BOOKINGS, 0))
        AS CONFIRMED_BOOKINGS,

    ROUND(
        SUM(COALESCE(b.CONFIRMED_BOOKING_AMOUNT, 0)),
        2
    ) AS CONFIRMED_BOOKING_AMOUNT,

    ROUND(AVG(l.PRICE_PER_NIGHT), 2)
        AS AVG_PRICE_PER_NIGHT,

    ROUND(
        DIV0NULL(
            SUM(COALESCE(b.AVG_NIGHTS_BOOKED, 0)
                * COALESCE(b.CONFIRMED_BOOKINGS, 0)),
            SUM(COALESCE(b.CONFIRMED_BOOKINGS, 0))
        ),
        2
    ) AS AVG_NIGHTS_BOOKED

FROM {{ ref('silver_listings') }} l

LEFT JOIN listing_booking_metrics b
    ON l.LISTING_ID = b.LISTING_ID

GROUP BY
    l.CITY,
    l.COUNTRY
