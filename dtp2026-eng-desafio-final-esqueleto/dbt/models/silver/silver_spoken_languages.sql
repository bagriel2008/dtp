{{ config(materialized='table') }}

-- Dimensão Candidata de Idiomas

select
    trim(cast(lang.iso_639_1 as string)) as language_code,
    trim(cast(lang.english_name as string)) as english_name,
    trim(cast(lang.name as string)) as language_name,
    cast(etl_extraction_datetime as timestamp) as etl_extraction_datetime
from {{ ref('silver_movie_details') }},
unnest(spoken_languages) as lang
qualify row_number() over(partition by language_code order by etl_extraction_datetime desc) = 1