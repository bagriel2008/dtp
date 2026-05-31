{{ config(materialized='table') }}

select
    cast(movie_id_tmdb as int64) as movie_id_tmdb,
    cast(imdb_id as string) as imdb_id,
    trim(cast(title as string)) as title,
    trim(cast(original_title as string)) as original_title,
    trim(cast(original_language as string)) as original_language,
    trim(cast(overview as string)) as overview,
    trim(cast(poster_path as string)) as poster_path,
    trim(cast(backdrop_path as string)) as backdrop_path,
    trim(cast(homepage as string)) as homepage,
    trim(cast(tagline as string)) as tagline,
    cast(status as string) as status,
    cast(release_date as date) as release_date,
    cast(runtime as int64) as runtime,
    cast(budget as int64) as budget,
    cast(revenue as int64) as revenue,
    cast(popularity as float64) as popularity,
    cast(vote_average as float64) as vote_average,
    cast(vote_count as int64) as vote_count,
    cast(adult as bool) as adult,
    cast(video as bool) as video,
    array(select element from unnest(production_companies.list)) as production_companies,
    array(select element from unnest(spoken_languages.list)) as spoken_languages,
    cast(etl_extraction_datetime as timestamp) as etl_extraction_datetime
from {{ source('moviedb_bronze', 'movie_details') }}
qualify row_number() over(partition by movie_id_tmdb order by etl_extraction_datetime desc) = 1