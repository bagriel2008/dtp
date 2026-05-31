{{ config(materialized='table') }}

-- Tabela de relação entre filmes e gêneros.

select
    cast(m.movie_id_tmdb as int64) as movie_key,
    cast(g.genre_id_tmdb as int64) as genre_key,
    g.name as genre_name
from {{ ref('silver_movies') }} m
cross join unnest(m.genre_ids) as gid
join {{ ref('silver_genres') }} g 
    on gid = g.genre_id_tmdb
order by movie_key asc, genre_name asc
