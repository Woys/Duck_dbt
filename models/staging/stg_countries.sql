with main as (
  select * from {{ source("s3", "countries") }}
)

select 
  Code::text as region,
  Country::text as country
from main