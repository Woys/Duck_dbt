{{ config(
    materialized='incremental',
    unique_key=['date', 'rank', 'region']
) }}

with main as (
  select * from {{ source("s3", "top_podcasts") }}
)

select 
  date::date as date,
  rank::int as rank,
  lower(region::text) as region,
  chartRankMove::text as chart_rank_move,
  episodeUri::text as episode_uri,
  episodeName::text as episode_name,
  description::text as episode_description,
  showUri::text as show_uri,
  duration_ms::bigint as duration_ms,
  (duration_ms::double/1000.0)::int as duration_seconds,
  explicit::boolean as episode_explicit,
  is_externally_hosted::boolean as episode_is_externally_hosted,
  is_playable::boolean as is_playable,
  case
    when languages is null then null
    else str_split(regexp_replace(languages::varchar,'[\{\}'' ]',''),',')
  end as languages,
  release_date::date as release_date,
  release_date_precision::text as release_date_precision,
  "show.name"::text as show_name,
  "show.description"::text as show_description,
  "show.html_description"::text as show_html_description,
  "show.publisher"::text as show_publisher,
  "show.href"::text as show_href,
  "show.media_type"::text as show_media_type,
  "show.type"::text as show_type,
  "show.total_episodes"::int as show_total_episodes,
  "show.explicit"::boolean as show_explicit,
  "show.is_externally_hosted"::boolean as show_is_externally_hosted,
  case
    when "show.languages" is null then null
    else str_split(regexp_replace("show.languages"::varchar,'[\{\}'' ]',''),',')
  end as show_languages,
  "show.copyrights"::text as show_copyrights
from main

{% if var('start_date', False) and var('end_date', False) %}
where date::date >= '{{ var("start_date") }}' 
  and date::date < '{{ var("end_date") }}'
{% elif is_incremental() %}
where date::date > (select coalesce(max(date), '1900-01-01') from {{ this }})
{% endif %}