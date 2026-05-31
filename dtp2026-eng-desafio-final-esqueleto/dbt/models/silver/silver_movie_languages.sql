{{ config(materialized='table') }}

-- Ponte entre filmes e idiomas (Chaves Naturais)

select
    cast(movie_id_tmdb as int64) as movie_id_tmdb,
    trim(cast(lang.iso_639_1 as string)) as language_code,
    cast(etl_extraction_datetime as timestamp) as etl_extraction_datetime
from {{ ref('silver_movie_details') }},
unnest(spoken_languages) as lang
qualify row_number() over(partition by movie_id_tmdb, language_code order by etl_extraction_datetime desc) = 1