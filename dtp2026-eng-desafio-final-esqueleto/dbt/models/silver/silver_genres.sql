{{ config(materialized='table') }}

select
    cast(id as int64) as genre_id_tmdb,
    name,
    cast(etl_extraction_datetime as timestamp) as etl_extraction_datetime
from {{ source('moviedb_bronze', 'genres') }}
qualify row_number() over(partition by cast(id as int64) order by cast(etl_extraction_datetime as timestamp) desc) = 1
