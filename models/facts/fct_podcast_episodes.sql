with main as (
    select * from {{ref('int_stg_top_podcasts')}}
)

select 
  date,
  rank,
  country,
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
