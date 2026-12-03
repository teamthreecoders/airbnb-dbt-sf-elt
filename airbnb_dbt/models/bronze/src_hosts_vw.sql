with de_duplicated_hosts as(
select 
*
from {{ source('core_db_raw', 'hosts') }}
QUALIFY ROW_NUMBER() OVER (PARTITION BY HOST_ID ORDER BY CREATED_AT DESC) = 1
)
SELECT 
* 
FROM de_duplicated_hosts 