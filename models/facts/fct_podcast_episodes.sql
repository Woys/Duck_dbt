{{ config(
    materialized='incremental',
    unique_key=['date', 'rank', 'region']
) }}

with main as (
    select * from {{ref('int_stg_top_podcasts')}}
)

select 
  date,
  rank,
  region,
  chart_rank_move,
  episode_uri,
  show_uri,
  episode_name,
  episode_description,
  show_name,
  show_description,
  show_publisher,
  duration_ms,
  episode_explicit,
  languages,
  release_date,
  release_date_precision,
  show_media_type,
  show_total_episodes
from main

{% if var('start_date', False) and var('end_date', False) %}
where date::date >= '{{ var("start_date") }}' 
  and date::date < '{{ var("end_date") }}'
{% elif is_incremental() %}
where date::date > (select coalesce(max(date), '1900-01-01') from {{ this }})
{% endif %}
