{{ config(materialized='table') }}

select
    -- Chave primária da dimensão (Surrogate Key)
    cast(movie_id_tmdb as int64) as movie_key,
    movie_id_tmdb,
    imdb_id,
    title,
    original_title,
    original_language,
    overview,
    poster_path,
    backdrop_path,
    concat('https://image.tmdb.org/t/p/original', poster_path) as poster_url,
    concat('https://image.tmdb.org/t/p/original', backdrop_path) as backdrop_url,
    concat('https://www.themoviedb.org/movie/', cast(movie_id_tmdb as string)) as tmdb_movie_url,
    homepage,
    tagline,
    status,
    adult,
    video,
    release_date
from {{ ref('silver_movie_details') }}
order by movie_key asc