{{ config(materialized='table') }}

select
    cast(id as int64) as movie_id_tmdb,
    trim(cast(title as string)) as title,
    cast(release_date as date) as release_date,
    cast(popularity as float64) as popularity,
    cast(vote_count as int64) as vote_count,
    cast(vote_average as float64) as vote_average,
    trim(cast(original_language as string)) as original_language,
    trim(cast(original_title as string)) as original_title,
    trim(cast(overview as string)) as overview,
    trim(cast(poster_path as string)) as poster_path,
    trim(cast(backdrop_path as string)) as backdrop_path,
    cast(adult as bool) as adult,
    cast(video as bool) as video,
    array(select element from unnest(genre_ids.list)) as genre_ids,
    cast(etl_extraction_datetime as timestamp) as etl_extraction_datetime
from {{ source('moviedb_bronze', 'movies') }}
qualify row_number() over(partition by movie_id_tmdb order by etl_extraction_datetime desc) = 1