{{ config(materialized='table') }}

-- Tabela de relação entre filmes e empresas.

select
    cast(m.movie_id_tmdb as int64) as movie_key,
    cast(c.company_id_tmdb as int64) as company_key,
    c.name as company_name
from {{ ref('silver_movies') }} m
join {{ ref('silver_movie_details') }} md
    on m.movie_id_tmdb = md.movie_id_tmdb
cross join unnest(md.production_companies) as p
join {{ ref('silver_production_companies') }} c
    on cast(p.id as int64) = c.company_id_tmdb
order by movie_key asc, company_name asc