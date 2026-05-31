{{ config(materialized='table') }}

--Dimensão de gênero.

select distinct
    genre_id_tmdb as genre_key,
    genre_id_tmdb,
    name as genre_name
from {{ ref('silver_genres') }}
where genre_id_tmdb is not null
order by genre_key asc