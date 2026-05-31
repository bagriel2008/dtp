{{ config(materialized='table') }}

-- Tabela de relação entre filmes e idiomas.

select
    cast(m.movie_id_tmdb as int64) as movie_key,
    cast(l.language_code as string) as language_key,
    l.english_name,
    l.language_name
from {{ ref('silver_movies') }} m
join {{ ref('silver_movie_details') }} md
    on m.movie_id_tmdb = md.movie_id_tmdb
cross join unnest(md.spoken_languages) as sl
join {{ ref('silver_spoken_languages') }} l
    on cast(sl.iso_639_1 as string) = cast(l.language_code as string)
order by movie_key asc, language_key asc, english_name asc, language_name asc