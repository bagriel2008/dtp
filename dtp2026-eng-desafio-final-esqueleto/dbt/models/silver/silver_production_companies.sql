{{ config(materialized='table') }}
--Dimensão candidata de empresas, derivada do array production_companies presente no grão de detalhes do filme.

select distinct
    cast(movie_id_tmdb as int64) as movie_id_tmdb,
    cast(company.id as int64) as company_id_tmdb,
    trim(cast(company.name as string)) as name,
    trim(cast(company.logo_path as string)) as logo_path,
    trim(cast(company.origin_country as string)) as origin_country,
    cast(etl_extraction_datetime as timestamp) as etl_extraction_datetime
from {{ ref('silver_movie_details') }},
unnest(production_companies) as company
qualify row_number() over(partition by company_id_tmdb order by etl_extraction_datetime desc) = 1