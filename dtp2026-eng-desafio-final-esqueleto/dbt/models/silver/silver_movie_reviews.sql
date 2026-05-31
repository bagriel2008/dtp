{{ config(materialized='table') }}

-- Reviews tipadas no grão de uma review por linha.

select
    cast(movie_id_tmdb as int64) as movie_id_tmdb,
    cast(id as string) as review_id_tmdb,
    cast(author_details_name as string) as author_name,
    cast(author_details_username as string) as author_username,
    cast(author_details_avatar_path as string) as author_avatar_path,
    cast(author_details_rating as float64) as author_rating,
    trim(cast(author as string)) as author,
    trim(cast(content as string)) as content,
    cast(url as string) as review_url,
    cast(created_at as timestamp) as created_at,
    cast(updated_at as timestamp) as updated_at,
    cast(etl_extraction_datetime as timestamp) as etl_extraction_datetime
from {{ source('moviedb_bronze', 'movie_reviews') }}
qualify row_number() over(partition by id order by etl_extraction_datetime desc) = 1
    