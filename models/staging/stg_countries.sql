with main as (
  select * from {{ source("s3", "countries") }}
)

select 
  code::text as country,
  country::text as region
from main