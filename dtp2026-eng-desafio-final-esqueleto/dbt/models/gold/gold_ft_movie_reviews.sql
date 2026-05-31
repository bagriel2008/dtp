{{ config(materialized='table') }}

-- Tabela de fatos para avaliações de filmes. Cada linha representa uma avaliação feita por um usuário para um filme específico.

select
    cast(review_id_tmdb as string) as review_key,
    cast(movie_id_tmdb as int64) as movie_key,
    author,
    author_name,
    author_rating,
    author_username,
    author_avatar_path,
    content,
    created_at,
    updated_at,
    review_url,
    cast(ceil(row_number() over(partition by movie_id_tmdb order by created_at asc) / 20.0) as int64) as page,
    cast(ceil(count(1) over(partition by movie_id_tmdb) / 20.0) as int64) as total_pages,
    cast(count(1) over(partition by movie_id_tmdb) as int64) as total_results
from {{ ref('silver_movie_reviews') }}
order by movie_key asc, created_at desc