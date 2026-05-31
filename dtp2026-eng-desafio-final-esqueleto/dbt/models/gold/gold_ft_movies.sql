{{ config(materialized='table') }}

-- Tabela de fato para filmes.

select
    cast(movie_id_tmdb as int64) as movie_key,
    cast(format_date('%Y%m%d', cast(release_date as date)) as int64) as release_date_key,
    cast(budget as int64) as budget,
    cast(revenue as int64) as revenue,
    cast(revenue - budget as int64) as profit,
    cast(runtime as int64) as runtime,
    cast(popularity as float64) as popularity,
    cast(vote_average as float64) as vote_average,
    cast(vote_count as int64) as vote_count,
    1 as movie_count
from {{ ref('silver_movie_details') }}
order by movie_key asc
