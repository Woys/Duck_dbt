with stg_countries as (
    select * from {{ref('stg_countries')}}
)
, stg_top_podcasts as (
    select * from {{ref('stg_top_podcasts')}}
)

select 
    stg_countries.country,
    stg_top_podcasts.* exclude(region)
from stg_top_podcasts
left join stg_countries on stg_top_podcasts.region = stg_countries.region
