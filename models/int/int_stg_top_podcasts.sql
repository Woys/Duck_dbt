{{ config(
    materialized='incremental',
    unique_key=['date', 'rank', 'country']
) }}

with stg_countries as (
    select * from {{ref('stg_countries')}}
)
, stg_top_podcasts as (
    select * from {{ref('stg_top_podcasts')}}
)

select 
    stg_countries.country,
    stg_countries.region,
    stg_top_podcasts.* exclude(region)
from stg_top_podcasts
left join stg_countries on stg_top_podcasts.region = stg_countries.country

{% if var('start_date', False) and var('end_date', False) %}
where stg_top_podcasts.date::date >= '{{ var("start_date") }}' 
  and stg_top_podcasts.date::date < '{{ var("end_date") }}'
{% elif is_incremental() %}
where stg_top_podcasts.date::date > (select max(date) from {{ this }})
{% endif %}
