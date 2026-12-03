
with de_duplicated_bookings as(
select 
*
from {{ source('core_db_raw', 'bookings') }}
QUALIFY ROW_NUMBER() OVER (PARTITION BY BOOKING_ID, BOOKING_DATE ORDER BY BOOKING_DATE DESC) = 1
)
SELECT 
* 
FROM de_duplicated_bookings 
ORDER BY BOOKING_DATE desc
