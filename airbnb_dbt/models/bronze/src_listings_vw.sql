with de_duplicated_listings as(
select 
*
from {{ source('core_db_raw', 'listings') }}
QUALIFY ROW_NUMBER() OVER (PARTITION BY LISTING_ID ORDER BY CREATED_AT DESC) = 1
)
SELECT 
* 
FROM de_duplicated_listings 

